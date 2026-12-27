// Commit store stays class-based for provider overrides and test fakes.

import 'dart:developer' show log;
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/firestore_offline_writes.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

part 'prepared_meal_calorie_entry_commit_store.g.dart';

const _commitStoreLogName = 'PreparedMealCalorieEntryCommitStore';
const _householdsCollection = 'households';
const _preparedMealsCollection = 'prepared_meals';

/// The prepared meal calorie entry commit store provider.
@riverpod
PreparedMealCalorieEntryCommitStore? preparedMealCalorieEntryCommitStore(
  Ref ref,
) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final diary = ref.watch(calorieLogRepositoryProvider);
  if (firestore == null || diary is! FirestoreCalorieLogRepository) {
    return null;
  }

  return FirestorePreparedMealCalorieEntryCommitStore(
    firestore: firestore,
    diary: diary,
    householdCipher: ref.watch(householdCipherProvider),
    now: ref.watch(clockProvider),
  );
}

/// Defines prepared meal calorie entry commit store.
abstract interface class PreparedMealCalorieEntryCommitStore {
  /// Commit entry and prepared meal.
  Future<bool> commitEntryAndPreparedMeal({required CalorieEntry entry});

  /// Saves [entry] again after its delete gave portions back, in one write.
  /// Each of its meals that still exists gives its portions again, at most
  /// what it holds now and whatever its state; the entry is saved also when
  /// every meal is gone.
  Future<bool> saveEntryAndRetakePreparedMeals({required CalorieEntry entry});

  /// Deletes [entry] and gives its portions back to its prepared meal in one
  /// write.
  Future<CalorieEntryDeleteResult> deleteEntryAndRestorePreparedMeal({
    required CalorieEntry entry,
  });
}

/// Defines firestore prepared meal calorie entry commit store.
class FirestorePreparedMealCalorieEntryCommitStore
    implements PreparedMealCalorieEntryCommitStore {
  /// The firestore prepared meal calorie entry commit store.
  const new({
    required this._firestore,
    required this._diary,
    required this._householdCipher,
    this._now = DateTime.now,
  });

  final FirebaseFirestore _firestore;
  final FirestoreCalorieLogRepository _diary;
  final HouseholdCipher? _householdCipher;
  final DateTime Function() _now;

  @override
  Future<bool> commitEntryAndPreparedMeal({required CalorieEntry entry}) =>
      _saveEntryTakingPortions(entry, (meal, portions) {
        if (meal == null) return null;
        if (meal.allowsPortions(PreparedMealAction.eat, portions)) {
          return portions;
        }
        log(
          'Prepared meal ${meal.id} cannot give $portions portions '
          '(inPot=${meal.isInPot}, '
          'openRows=${meal.pendingRecipeIngredients.length}, '
          'remaining=${meal.remainingPortions}).',
          name: _commitStoreLogName,
        );
        return null;
      });

  @override
  Future<bool> saveEntryAndRetakePreparedMeals({required CalorieEntry entry}) =>
      _saveEntryTakingPortions(
        entry,
        (meal, portions) =>
            meal == null ? 0 : math.min(portions, meal.remainingPortions),
      );

  /// Saves [entry] and takes from each of its meals what [rule] gives, in one
  /// write.
  Future<bool> _saveEntryTakingPortions(
    CalorieEntry entry,
    _PortionRule rule,
  ) async {
    final household = _householdCipher;
    final taken = entry.takenPortionsByMealId;
    if (_diary.dataCipher == null || household == null || taken.isEmpty) {
      log(
        'Cannot commit prepared meal calorie entry ${entry.id}: '
        'missing data key, household key, meal id, or portions.',
        name: _commitStoreLogName,
      );
      return false;
    }

    // A batch instead of a transaction: Firestore queues batches while
    // offline, but transactions fail. The portions are computed from the
    // local copy, so two offline consumptions of the same meal may overwrite
    // each other.
    try {
      final meals = _preparedMealCollection(household);
      // The entry and the meals share one write time.
      final writtenAt = _now();
      final batch = _firestore.batch();
      for (final MapEntry(key: mealId, value: portions) in taken.entries) {
        final mealRef = meals.reference.doc(mealId);
        final stored = await _openMeal(meals, mealRef);
        final taking = rule(stored?.meal, portions);
        if (taking == null) {
          return false;
        }
        if (stored == null || taking <= 0) {
          continue;
        }
        final nextMeal = stored.meal.withPortionsEaten(
          taking,
          at: writtenAt,
          eatenAt: entry.loggedAt,
        );
        // The meal is encrypted as a whole, so the batch writes the full
        // document instead of updating single fields.
        batch.set(
          mealRef,
          await meals.seal(mealId, {
            ...stored.storedMeal,
            ..._portionFields(nextMeal),
          }),
        );
      }
      // The entry is staged last, so the diary cache changes only when the
      // batch is committed.
      await _diary.stage(batch, entry, updatedAt: writtenAt);
      commitBatchInBackground(
        batch,
        failureMessage:
            'Server rejected prepared meal calorie entry ${entry.id}.',
        logName: _commitStoreLogName,
      );
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to commit prepared meal calorie entry ${entry.id}.',
        name: _commitStoreLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  @override
  Future<CalorieEntryDeleteResult> deleteEntryAndRestorePreparedMeal({
    required CalorieEntry entry,
  }) async {
    const failed = CalorieEntryDeleteResult.failure(
      CalorieEntryDeleteFailureReason.restoreFailed,
    );
    final household = _householdCipher;
    final taken = entry.takenPortionsByMealId;
    if (_diary.dataCipher == null || household == null || taken.isEmpty) {
      log(
        'Cannot delete entry ${entry.id} with its portions: no data key, '
        'no household key, no meal, or no portions.',
        name: _commitStoreLogName,
      );
      return failed;
    }
    try {
      final meals = _preparedMealCollection(household);
      final batch = _firestore.batch();
      var found = false;
      for (final MapEntry(key: mealId, value: portions) in taken.entries) {
        final mealRef = meals.reference.doc(mealId);
        final stored = await _openMeal(meals, mealRef);
        // A meal that is gone takes nothing back; the others still do.
        if (stored == null) {
          continue;
        }
        found = true;
        final meal = stored.meal;
        // A rounding rest above the total is the total again
        // (`withPortionsReturned`).
        if (meal.remainingPortions + portions - meal.totalPortions >=
            preparedMealPortionRest) {
          log(
            'Prepared meal $mealId cannot take back $portions portions '
            '(remaining=${meal.remainingPortions}, '
            'total=${meal.totalPortions}).',
            name: _commitStoreLogName,
          );
          return failed;
        }
        batch.set(
          mealRef,
          await meals.seal(mealId, {
            ...stored.storedMeal,
            ..._portionFields(meal.withPortionsReturned(portions, _now())),
          }),
        );
      }
      if (!found) {
        return const CalorieEntryDeleteResult.failure(
          CalorieEntryDeleteFailureReason.sourceMissing,
        );
      }
      _diary.stageDelete(batch, entry.id);
      commitBatchInBackground(
        batch,
        failureMessage: 'Server rejected deleting entry ${entry.id}.',
        logName: _commitStoreLogName,
      );
      return const CalorieEntryDeleteResult.success(restoredToInventory: true);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to delete entry ${entry.id} with its portions.',
        name: _commitStoreLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return failed;
    }
  }

  /// Reads the meal at [mealRef], or null when it no longer exists.
  Future<({Map<String, dynamic> storedMeal, PreparedMeal meal})?> _openMeal(
    SealedCollection mealCollection,
    DocumentReference<Map<String, dynamic>> mealRef,
  ) async {
    final snapshot = await readDocumentLocalFirst(mealRef);
    final storedMeal = await mealCollection.open(snapshot);
    if (storedMeal == null) {
      log('Prepared meal ${mealRef.id} is missing.', name: _commitStoreLogName);
      return null;
    }
    final meal = PreparedMeal.fromJson(
      Map<String, dynamic>.from(storedMeal)..['id'] = snapshot.id,
    );
    return (storedMeal: storedMeal, meal: meal);
  }

  SealedCollection _preparedMealCollection(HouseholdCipher household) {
    return SealedCollection(
      _firestore
          .collection(_householdsCollection)
          .doc(household.householdId)
          .collection(_preparedMealsCollection),
      cipher: household.cipher,
    );
  }
}

/// The portions that saving an entry takes from [meal], which is null when it
/// is gone, of the [portions] that the entry names: 0 leaves the meal as it
/// is, null saves nothing at all.
typedef _PortionRule = num? Function(PreparedMeal? meal, num portions);

/// The stored fields that change when portions leave or come back.
Map<String, Object?> _portionFields(PreparedMeal meal) => {
  'remaining_portions': meal.remainingPortions,
  'updated_at': meal.updatedAt.toIso8601String(),
  'remaining_net_weight': ?meal.remainingNetWeight,
  'last_eaten_at': meal.lastEatenAt?.toIso8601String(),
};
