import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/firestore_json_normalizer.dart';
import 'package:yamt/core/data/firestore_offline_writes.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'recipe_last_cook_repository.g.dart';

const _logName = 'RecipeLastCookRepository';

/// The last cooking repository of the active household.
@riverpod
RecipeLastCookRepository recipeLastCookRepository(Ref ref) {
  return RecipeLastCookRepository(scope: ref.watch(householdDataScopeProvider));
}

/// Stores the last cooking of every recipe of a household, one encrypted
/// document per recipe and version. The id follows from both, so a write needs
/// no read before it.
///
/// Writes never wait for the server. Each document is opened on its own; one
/// that does not open or parse is logged and left out, so its version counts
/// as never cooked.
///
/// The scope is `null` while signed out or while the household key is not
/// ready: reads then return nothing and writes throw a [StateError].
class RecipeLastCookRepository {
  /// Creates the repository for [scope].
  new({required HouseholdDataScope? scope})
    : _collection = scope == null
          ? null
          : SealedCollection(
              scope.firestore
                  .collection('households')
                  .doc(scope.householdId)
                  .collection('recipe_last_cooks'),
              cipher: scope.cipher,
            );

  final SealedCollection? _collection;

  /// Watches every last cooking of the household. A watch that Firestore
  /// rules deny emits none and ends.
  Stream<List<RecipeLastCook>> watchAll() async* {
    final collection = _collection;
    if (collection == null) {
      yield const <RecipeLastCook>[];
      return;
    }
    try {
      await for (final snapshot in collection.reference.snapshots()) {
        yield await _openAll(collection, snapshot);
      }
    } on FirebaseException catch (error, stackTrace) {
      if (error.code != 'permission-denied') rethrow;
      logFailure(
        'Last cooking watch denied by Firestore rules.',
        _logName,
        error,
        stackTrace,
      );
      yield const <RecipeLastCook>[];
    }
  }

  /// Loads the last cooking of the version [versionId] of the recipe
  /// [recipeId], `null` for the original, from the local cache first.
  Future<RecipeLastCook?> own({
    required String recipeId,
    String? versionId,
  }) async {
    final collection = _collection;
    if (collection == null) {
      return null;
    }
    final reference = collection.reference.doc(
      _documentId(recipeId, versionId),
    );
    return await _openOrSkip(
      collection,
      await readDocumentLocalFirst(reference),
    );
  }

  /// Loads the last cookings that made the meal [mealId], the cooking's own
  /// and those of the versions kept from it, asking the server first: another
  /// phone may have cooked since the local cache was filled, and a write onto a
  /// cached record would undo that. The cache answers only when that read
  /// fails, so offline an outdated record can still be returned. Empty when
  /// there is none, or nothing can be read.
  Future<List<RecipeLastCook>> loadOfMeal(String mealId) async {
    final collection = _collection;
    if (collection == null) {
      return const [];
    }
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot;
      try {
        snapshot = await collection.reference.get();
      } on FirebaseException catch (error, stackTrace) {
        if (error.code == 'permission-denied') rethrow;
        logFailure(
          'Failed to read the last cookings from the server.',
          _logName,
          error,
          stackTrace,
        );
        snapshot = await collection.reference.get(
          const GetOptions(source: Source.cache),
        );
      }
      return [
        for (final last in await _openAll(collection, snapshot))
          if (last.meals.any((meal) => meal.mealId == mealId)) last,
      ];
    } on FirebaseException catch (error, stackTrace) {
      logFailure(
        'Failed to load the last cooking of a meal.',
        _logName,
        error,
        stackTrace,
      );
      return const [];
    }
  }

  /// Writes [last] in place of the one of its recipe and version.
  Future<void> save(RecipeLastCook last) => restore([last]);

  /// Loads the last cookings of every version of the recipe [recipeId]. It
  /// asks the server for them and reads the local cache offline.
  Future<List<RecipeLastCook>> loadOfRecipe(String recipeId) async {
    final collection = _collection;
    if (collection == null) {
      return const <RecipeLastCook>[];
    }
    final lastCooks = await _openAll(
      collection,
      await collection.reference.get(),
    );
    return [
      for (final last in lastCooks)
        if (last.recipeId == recipeId) last,
    ];
  }

  /// Deletes the last cookings of every version of the recipe [recipeId] and
  /// returns them for [restore]. It reads them as [loadOfRecipe] does.
  Future<List<RecipeLastCook>> deleteOfRecipe(String recipeId) async {
    final collection = _require();
    final removed = await loadOfRecipe(recipeId);
    if (removed.isNotEmpty) {
      final batch = collection.reference.firestore.batch();
      for (final last in removed) {
        batch.delete(
          collection.reference.doc(_documentId(last.recipeId, last.versionId)),
        );
      }
      _commit(batch);
    }
    return removed;
  }

  /// Writes [lastCooks] back.
  Future<void> restore(List<RecipeLastCook> lastCooks) async {
    if (lastCooks.isEmpty) return;
    final collection = _require();
    final batch = collection.reference.firestore.batch();
    for (final last in lastCooks) {
      final id = _documentId(last.recipeId, last.versionId);
      batch.set(
        collection.reference.doc(id),
        await collection.seal(id, last.toJson()),
      );
    }
    _commit(batch);
  }

  String _documentId(String recipeId, String? versionId) =>
      '${recipeId}_${versionId ?? 'original'}';

  void _commit(WriteBatch batch) {
    commitBatchInBackground(
      batch,
      failureMessage: 'Server rejected a write of last cookings.',
      logName: _logName,
    );
  }

  SealedCollection _require() {
    final collection = _collection;
    if (collection == null) {
      throw StateError('Last cookings are not available while signed out.');
    }
    return collection;
  }

  Future<List<RecipeLastCook>> _openAll(
    SealedCollection collection,
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final lastCooks = await Future.wait(
      snapshot.docs.map((document) => _openOrSkip(collection, document)),
    );
    return List.unmodifiable(lastCooks.nonNulls);
  }

  Future<RecipeLastCook?> _openOrSkip(
    SealedCollection collection,
    DocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    try {
      final data = await collection.open(document);
      return data == null
          ? null
          : RecipeLastCook.fromJson(normalizeFirestoreJson(data));
    } on Object catch (error, stackTrace) {
      logFailure(
        'Skipping unreadable last cooking ${document.id}.',
        _logName,
        error,
        stackTrace,
      );
      return null;
    }
  }
}
