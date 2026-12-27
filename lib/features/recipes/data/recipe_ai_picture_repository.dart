import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/firestore_json_normalizer.dart';
import 'package:yamt/core/data/firestore_offline_writes.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/recipes/domain/recipe_ai_picture.dart';

part 'recipe_ai_picture_repository.g.dart';

const _logName = 'RecipeAiPictureRepository';
const _transactionTimeout = Duration(seconds: 15);

/// The AI picture repository of the active household.
@riverpod
RecipeAiPictureRepository recipeAiPictureRepository(Ref ref) {
  return RecipeAiPictureRepository(
    scope: ref.watch(householdDataScopeProvider),
  );
}

/// Stores what a household knows about the AI picture of each recipe, one
/// encrypted document per recipe id, apart from the recipe.
///
/// A document that exists but does not open or parse is never taken for a
/// missing one: that would forget the tries and pay again.
///
/// The scope is `null` while signed out or while the household key is not
/// ready: [load] then finds nothing, and every other call throws a
/// [StateError].
class RecipeAiPictureRepository {
  /// Creates the repository for [scope].
  new({required HouseholdDataScope? scope})
    : _collection = scope == null
          ? null
          : SealedCollection(
              scope.firestore
                  .collection('households')
                  .doc(scope.householdId)
                  .collection('recipe_ai_pictures'),
              cipher: scope.cipher,
            );

  final SealedCollection? _collection;

  /// Counts a try for the recipe [recipeId] at [now] on the server, so that
  /// only one phone of the household gets it. Throws when the transaction
  /// fails, as it does offline; nothing is queued then.
  Future<RecipeAiPictureClaim> claim(String recipeId, DateTime now) async {
    final collection = _require();
    final reference = collection.reference.doc(recipeId);
    return await reference.firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final RecipeAiPicture? stored;
      try {
        stored = await _parse(collection, snapshot);
      } on Object catch (error, stackTrace) {
        logFailure(
          'Unreadable AI picture document $recipeId.',
          _logName,
          error,
          stackTrace,
        );
        return const RecipeAiPictureRefused();
      }
      if (stored?.url case final url?) return RecipeAiPictureMade(url);
      if (stored != null && !stored.mayTry(now)) {
        return const RecipeAiPictureRefused();
      }
      final next = RecipeAiPicture(
        tries: (stored?.tries ?? 0) + 1,
        startedAt: now.toUtc(),
      );
      transaction.set(
        reference,
        await collection.seal(recipeId, next.toJson()),
      );
      return const RecipeAiPictureClaimed();
    }, timeout: _transactionTimeout);
  }

  /// Keeps [url] as the picture of the recipe [recipeId]. A document that is
  /// gone stays gone. Throws when the transaction fails.
  Future<void> saveUrl(String recipeId, String url) async {
    final collection = _require();
    final reference = collection.reference.doc(recipeId);
    await reference.firestore.runTransaction((transaction) async {
      final stored = await _parse(collection, await transaction.get(reference));
      if (stored == null) return;
      final next = RecipeAiPicture(
        tries: stored.tries,
        startedAt: stored.startedAt,
        url: url,
      );
      transaction.update(
        reference,
        await collection.seal(recipeId, next.toJson()),
      );
    }, timeout: _transactionTimeout);
  }

  /// Counts the try whose picture the new recipe [recipeId] brings along,
  /// started at [now]. It does not wait for the server: the write is queued
  /// when this completes.
  Future<void> startSaved(String recipeId, DateTime now) =>
      restore(recipeId, RecipeAiPicture(tries: 1, startedAt: now.toUtc()));

  /// Loads the document of the recipe [recipeId], `null` without one. It
  /// asks the server and reads the local cache offline. Throws for a document
  /// that cannot be read.
  Future<RecipeAiPicture?> load(String recipeId) async {
    final collection = _collection;
    if (collection == null) return null;
    return await _parse(
      collection,
      await collection.reference.doc(recipeId).get(),
    );
  }

  /// Deletes the document of the recipe [recipeId] without waiting for the
  /// server: the delete is queued when this returns.
  void delete(String recipeId) {
    final reference = _require().reference.doc(recipeId);
    _commit(reference.firestore.batch()..delete(reference));
  }

  /// Writes [picture] of the recipe [recipeId] without waiting for the server.
  Future<void> restore(String recipeId, RecipeAiPicture picture) async {
    final collection = _require();
    final reference = collection.reference.doc(recipeId);
    final sealed = await collection.seal(recipeId, picture.toJson());
    _commit(reference.firestore.batch()..set(reference, sealed));
  }

  void _commit(WriteBatch batch) {
    commitBatchInBackground(
      batch,
      failureMessage: 'Server rejected a write of an AI picture.',
      logName: _logName,
    );
  }

  SealedCollection _require() {
    final collection = _collection;
    if (collection == null) {
      throw StateError('AI pictures are not available while signed out.');
    }
    return collection;
  }

  Future<RecipeAiPicture?> _parse(
    SealedCollection collection,
    DocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final data = await collection.open(document);
    return data == null
        ? null
        : RecipeAiPicture.fromJson(normalizeFirestoreJson(data));
  }
}
