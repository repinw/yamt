import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cryptography/cryptography.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/encrypted_payload.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

import '../../../support/prepared_meal_test_data.dart';

const _usersCollection = 'users';
const _householdsCollection = 'households';
const _calorieEntriesCollection = 'calorie_entries';
const _preparedMealsCollection = 'prepared_meals';

CollectionReference<Map<String, dynamic>> _preparedMealCollection({
  required FirebaseFirestore firestore,
  String householdId = 'household-1',
}) {
  return firestore
      .collection(_householdsCollection)
      .doc(householdId)
      .collection(_preparedMealsCollection);
}

CollectionReference<Map<String, dynamic>> _entryCollection({
  required FirebaseFirestore firestore,
  String userId = 'user-1',
}) {
  return firestore
      .collection(_usersCollection)
      .doc(userId)
      .collection(_calorieEntriesCollection);
}

PreparedMeal _meal({num remainingPortions = 4}) {
  return PreparedMeal(
    id: 'meal-1',
    name: 'Lunch box',
    imageAssetId: 'asset-meal-1',
    totalPortions: 4,
    remainingPortions: remainingPortions,
    totalKcal: 400,
    totalProtein: 20,
    totalCarbs: 40,
    totalFat: 10,
    createdAt: DateTime.parse('2026-03-27T12:00:00Z'),
    updatedAt: DateTime.parse('2026-03-27T12:00:00Z'),
    components: const <PreparedMealComponent>[],
  );
}

CalorieEntry _entry({num consumedPortions = 2}) {
  return CalorieEntry.bundle(
    id: 'entry-1',
    userId: 'user-1',
    name: 'Lunch box',
    imageAssetId: 'asset-meal-1',
    mealType: MealType.lunch,
    totalKcal: 200,
    totalProtein: 10,
    totalCarbs: 20,
    totalFat: 5,
    bundleSourcePreparedMealId: 'meal-1',
    bundleConsumedPortions: consumedPortions,
    bundleTotalPortions: 4,
    bundleComponents: const <CalorieEntryBundleComponent>[],
    loggedAt: DateTime(2026, 3, 27, 13),
    createdAt: DateTime(2026, 3, 27, 13),
    updatedAt: DateTime(2026, 3, 27, 13),
  );
}

late PayloadCipher _cipher;
late PayloadCipher _householdCipher;

HouseholdCipher _household(String householdId) {
  return (
    householdId: householdId,
    key: _householdCipherKey,
    cipher: _householdCipher,
  );
}

late SecretKey _householdCipherKey;

SealedCollection _sealedMeals(
  FirebaseFirestore firestore, {
  String householdId = 'household-1',
}) {
  return SealedCollection(
    _preparedMealCollection(firestore: firestore, householdId: householdId),
    cipher: _householdCipher,
  );
}

Future<void> _putMeal(
  FirebaseFirestore firestore,
  Map<String, dynamic> json, {
  String householdId = 'household-1',
}) async {
  final meals = _sealedMeals(firestore, householdId: householdId);
  await meals.reference.doc('meal-1').set(await meals.seal('meal-1', json));
}

Future<Map<String, dynamic>> _openMeal(
  FirebaseFirestore firestore, {
  String householdId = 'household-1',
}) async {
  final meals = _sealedMeals(firestore, householdId: householdId);
  final snapshot = await meals.reference.doc('meal-1').get();
  expect(snapshot.data()!.keys, <String>[encryptedPayloadField]);
  return (await meals.open(snapshot))!;
}

/// The clock time of every write.
final DateTime _writtenAt = DateTime.parse('2026-03-27T12:30:00Z');

FirestoreCalorieLogRepository _diary(FirebaseFirestore firestore, String uid) =>
    FirestoreCalorieLogRepository(
      dataCipher: (uid: uid, cipher: _cipher),
      firestore: firestore,
      now: () => _writtenAt,
    );

Future<Map<String, dynamic>> _decrypted(
  DocumentSnapshot<Map<String, dynamic>> snapshot,
) {
  return _cipher.decryptJson(
    snapshot.data()!['payload'] as String,
    aad: snapshot.reference.path,
  );
}

void main() {
  setUpAll(() async {
    _cipher = PayloadCipher(await PayloadCipher.newDataKey());
    _householdCipherKey = await PayloadCipher.newDataKey();
    _householdCipher = PayloadCipher(_householdCipherKey);
  });
  test('a meal stored in master shape (snapshots without never_stocked) '
      'is committed, not refused', () async {
    final firestore = FakeFirebaseFirestore();
    final json = jsonDecode(
      jsonEncode(preparedMealTestData().toJson()),
    ) as Map<String, dynamic>;
    for (final component in json['components'] as List<dynamic>) {
      ((component as Map<String, dynamic>)['source_item_snapshot']
              as Map<String, dynamic>)
          .remove('never_stocked');
    }
    await _putMeal(firestore, json);
    final store = FirestorePreparedMealCalorieEntryCommitStore(
      firestore: firestore,
      diary: _diary(firestore, 'user-1'),
      householdCipher: _household('household-1'),
      now: () => _writtenAt,
    );

    final saved = await store.commitEntryAndPreparedMeal(
      entry: _entry(consumedPortions: 1),
    );

    expect(saved, isTrue);
    expect((await _openMeal(firestore))['remaining_portions'], 1);
  });

  test(
    'commitEntryAndPreparedMeal saves entry and reduces meal together',
    () async {
      final firestore = FakeFirebaseFirestore();
      await _putMeal(firestore, _meal().toJson());

      final diary = _diary(firestore, 'user-1');
      final store = FirestorePreparedMealCalorieEntryCommitStore(
        firestore: firestore,
        diary: diary,
        householdCipher: _household('household-1'),
        now: () => _writtenAt,
      );

      final saved = await store.commitEntryAndPreparedMeal(entry: _entry());
      expect(diary.cachedById('entry-1')?.updatedAt, _writtenAt);

      expect(saved, isTrue);
      await pumpEventQueue();

      final savedEntry = await _entryCollection(firestore: firestore)
          .doc('entry-1')
          .get();
      expect(savedEntry.exists, isTrue);
      expect(
        (await _decrypted(savedEntry))['bundle_source_prepared_meal_id'],
        'meal-1',
      );
      expect(
        ((await _decrypted(savedEntry))['updated_at'] as DateTime).toUtc(),
        _writtenAt,
      );
      expect(
        savedEntry.data()!.keys,
        unorderedEquals(<String>['payload', 'logged_at']),
      );

      final savedMeal = await _openMeal(firestore);
      expect(savedMeal['remaining_portions'], 2);
      expect(savedMeal['updated_at'], _writtenAt.toIso8601String());
      expect(
        savedMeal['last_eaten_at'],
        DateTime(2026, 3, 27, 13).toIso8601String(),
      );
    },
  );

  for (final (remaining, lastEatenAt) in <(num, String?)>[
    (2, null),
    (1, '2026-03-27T12:00:00.000Z'),
  ]) {
    test('deleteEntryAndRestorePreparedMeal with $remaining portions left '
        'keeps last_eaten_at as $lastEatenAt', () async {
      final firestore = FakeFirebaseFirestore();
      await _putMeal(
        firestore,
        _meal(remainingPortions: remaining)
            .copyWith(lastEatenAt: DateTime.parse('2026-03-27T12:00:00Z'))
            .toJson(),
      );
      final store = FirestorePreparedMealCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        householdCipher: _household('household-1'),
        now: () => _writtenAt,
      );

      await store.deleteEntryAndRestorePreparedMeal(entry: _entry());
      await pumpEventQueue();

      final savedMeal = await _openMeal(firestore);
      expect(savedMeal['remaining_portions'], remaining + 2);
      expect(savedMeal['last_eaten_at'], lastEatenAt);
    });
  }

  test(
    'commitEntryAndPreparedMeal persists fractional remaining portions',
    () async {
      final firestore = FakeFirebaseFirestore();
      await _putMeal(firestore, _meal(remainingPortions: 1).toJson());

      final store = FirestorePreparedMealCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        now: () => _writtenAt,
        householdCipher: _household('household-1'),
      );

      final saved = await store.commitEntryAndPreparedMeal(
        entry: _entry(consumedPortions: 0.5),
      );

      expect(saved, isTrue);
      await pumpEventQueue();

      final savedEntry = await _entryCollection(firestore: firestore)
          .doc('entry-1')
          .get();
      expect((await _decrypted(savedEntry))['bundle_consumed_portions'], 0.5);

      final savedMeal = await _openMeal(firestore);
      expect(savedMeal['remaining_portions'], 0.5);
    },
  );

  test(
    'commitEntryAndPreparedMeal updates remaining_net_weight for weighed meals',
    () async {
      final firestore = FakeFirebaseFirestore();
      await _putMeal(
        firestore,
        _meal()
            .copyWith(
              finalNetWeight: 2253,
              totalPortions: 4,
              remainingPortions: 4,
            )
            .toJson(),
      );

      final store = FirestorePreparedMealCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        now: () => _writtenAt,
        householdCipher: _household('household-1'),
      );

      final saved = await store.commitEntryAndPreparedMeal(entry: _entry());

      expect(saved, isTrue);
      await pumpEventQueue();

      final savedMeal = await _openMeal(firestore);
      expect(savedMeal['remaining_portions'], 2);
      expect(savedMeal['remaining_net_weight'], 1127);
    },
  );

  test('commitEntryAndPreparedMeal leaves meal untouched when portions '
      'exceed remaining stock', () async {
    final firestore = FakeFirebaseFirestore();
    await _putMeal(firestore, _meal(remainingPortions: 1).toJson());

    final store = FirestorePreparedMealCalorieEntryCommitStore(
      firestore: firestore,
      diary: _diary(firestore, 'user-1'),
      now: () => _writtenAt,
      householdCipher: _household('household-1'),
    );

    final saved = await store.commitEntryAndPreparedMeal(entry: _entry());

    expect(saved, isFalse);

    final savedEntry = await _entryCollection(firestore: firestore)
        .doc('entry-1')
        .get();
    expect(savedEntry.exists, isFalse);

    final savedMeal = await _openMeal(firestore);
    expect(savedMeal['remaining_portions'], 1);
  });

  test(
    'commitEntryAndPreparedMeal returns false when meal is missing',
    () async {
      final firestore = FakeFirebaseFirestore();

      final store = FirestorePreparedMealCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        now: () => _writtenAt,
        householdCipher: _household('household-1'),
      );

      final saved = await store.commitEntryAndPreparedMeal(entry: _entry());

      expect(saved, isFalse);

      final savedEntry = await _entryCollection(firestore: firestore)
          .doc('entry-1')
          .get();
      expect(savedEntry.exists, isFalse);
    },
  );

  test('commitEntryAndPreparedMeal returns false for meals with pending '
      'ingredients', () async {
    final firestore = FakeFirebaseFirestore();
    await _putMeal(
      firestore,
      _meal()
          .copyWith(pendingRecipeIngredients: const <String>['200 g Rice'])
          .toJson(),
    );

    final store = FirestorePreparedMealCalorieEntryCommitStore(
      firestore: firestore,
      diary: _diary(firestore, 'user-1'),
      now: () => _writtenAt,
      householdCipher: _household('household-1'),
    );

    final saved = await store.commitEntryAndPreparedMeal(entry: _entry());

    expect(saved, isFalse);

    final savedEntry = await _entryCollection(firestore: firestore)
        .doc('entry-1')
        .get();
    expect(savedEntry.exists, isFalse);

    final savedMeal = await _openMeal(firestore);
    expect(savedMeal['pending_recipe_ingredients'], const <String>[
      '200 g Rice',
    ]);
    expect(savedMeal['remaining_portions'], 4);
  });

  test(
    'commitEntryAndPreparedMeal returns false for meals in the pot',
    () async {
      final firestore = FakeFirebaseFirestore();
      await _putMeal(firestore, _meal().copyWith(inPot: true).toJson());

      final store = FirestorePreparedMealCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        now: () => _writtenAt,
        householdCipher: _household('household-1'),
      );

      final saved = await store.commitEntryAndPreparedMeal(entry: _entry());

      expect(saved, isFalse);
      final savedEntry = await _entryCollection(firestore: firestore)
          .doc('entry-1')
          .get();
      expect(savedEntry.exists, isFalse);
      expect((await _openMeal(firestore))['remaining_portions'], 4);
    },
  );

  test('commitEntryAndPreparedMeal writes the meal to the household and '
      'the entry to the user', () async {
    final firestore = FakeFirebaseFirestore();
    await _putMeal(
      firestore,
      _meal().toJson(),
      householdId: 'household-shared',
    );

    final store = FirestorePreparedMealCalorieEntryCommitStore(
      firestore: firestore,
      diary: _diary(firestore, 'member-1'),
      now: () => _writtenAt,
      householdCipher: _household('household-shared'),
    );

    final saved = await store.commitEntryAndPreparedMeal(
      entry: _entry().copyWith(userId: 'member-1'),
    );

    expect(saved, isTrue);
    await pumpEventQueue();

    final savedEntry = await _entryCollection(
      firestore: firestore,
      userId: 'member-1',
    ).doc('entry-1').get();
    final savedMeal = await _openMeal(
      firestore,
      householdId: 'household-shared',
    );

    expect(savedEntry.exists, isTrue);
    expect((await _decrypted(savedEntry))['user_id'], 'member-1');
    expect(savedMeal['remaining_portions'], 2);
  });
}
