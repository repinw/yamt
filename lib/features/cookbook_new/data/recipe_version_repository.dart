import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/encrypted_payload.dart';
import 'package:yamt/core/data/firestore_json_normalizer.dart';
import 'package:yamt/core/data/firestore_offline_writes.dart';
import 'package:yamt/core/data/own_writes.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/data/sealed_document.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';

part 'recipe_version_repository.g.dart';

const _logName = 'RecipeVersionRepository';

/// The recipe version repository of the active household.
@riverpod
RecipeVersionRepository recipeVersionRepository(Ref ref) =>
    RecipeVersionRepository(scope: ref.watch(householdDataScopeProvider));

/// Stores the own versions of the household's recipes, one encrypted document
/// per version.
///
/// A write is staged after every earlier write of this instance and does not
/// wait for the server, so it works offline; a later rejection is logged.
///
/// The scope is `null` while signed out or while the household key is not
/// ready: reads then return no versions and writes throw a [StateError].
class RecipeVersionRepository {
  /// Creates the repository for [scope].
  new({required HouseholdDataScope? scope})
    : _collection = scope == null
          ? null
          : SealedCollection(
              scope.firestore
                  .collection('households')
                  .doc(scope.householdId)
                  .collection('recipe_versions'),
              cipher: scope.cipher,
            );

  final SealedCollection? _collection;
  Future<void> _writeBarrier = Future<void>.value();

  // A commit is only posted, so a read right after a write can overtake it.
  final _ownWrites = OwnWrites<RecipeVersion>();

  /// Watches every version of the household's recipes. A version that does
  /// not open or parse is logged and left out; a watch that Firestore rules
  /// deny emits no versions and ends.
  Stream<List<RecipeVersion>> watchAll() {
    final collection = _collection;
    if (collection == null) return Stream.value(const <RecipeVersion>[]);
    // Not an `async*` generator: its cancel would wait for the next snapshot.
    return collection.reference
        .snapshots()
        .asyncMap((snapshot) => _openAll(collection, snapshot))
        .transform(StreamTransformer.fromHandlers(handleError: _onWatchError));
  }

  void _onWatchError(
    Object error,
    StackTrace stackTrace,
    EventSink<List<RecipeVersion>> sink,
  ) {
    if (error is! FirebaseException || error.code != 'permission-denied') {
      sink.addError(error, stackTrace);
      return;
    }
    _logDenied(error, stackTrace);
    sink.add(const <RecipeVersion>[]);
  }

  /// Every version of the household's recipes, from the local cache first so
  /// it works offline, and from the server while the cache holds none.
  /// Versions are left out and a denied read is empty, as in [watchAll].
  Future<List<RecipeVersion>> readAll() async {
    final collection = _collection;
    if (collection == null) return const <RecipeVersion>[];
    await _writeBarrier;
    try {
      var snapshot = await readQueryLocalFirst(collection.reference);
      // A cache that holds none may only not have read them yet.
      if (snapshot.docs.isEmpty) snapshot = await collection.reference.get();
      return await _openAll(collection, snapshot);
    } on FirebaseException catch (error, stackTrace) {
      if (error.code != 'permission-denied') rethrow;
      _logDenied(error, stackTrace);
      return const <RecipeVersion>[];
    }
  }

  /// As [readAll], but asks the server first, so no version is missing that
  /// only the server holds yet; the local cache answers when that read fails,
  /// as offline.
  Future<List<RecipeVersion>> readAllFromServer() async {
    final collection = _collection;
    if (collection == null) return const <RecipeVersion>[];
    await _writeBarrier;
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot;
      try {
        snapshot = await collection.reference.get();
      } on FirebaseException catch (error, stackTrace) {
        if (error.code == 'permission-denied') rethrow;
        logFailure(
          'Failed to read the recipe versions from the server.',
          _logName,
          error,
          stackTrace,
        );
        snapshot = await collection.reference.get(
          const GetOptions(source: Source.cache),
        );
      }
      return await _openAll(collection, snapshot);
    } on FirebaseException catch (error, stackTrace) {
      if (error.code != 'permission-denied') rethrow;
      _logDenied(error, stackTrace);
      return const <RecipeVersion>[];
    }
  }

  /// Loads the version [id], from the local cache first so it works offline;
  /// `null` when it does not exist. Throws when it does not open or parse.
  Future<RecipeVersion?> load(String id) async {
    final collection = _collection;
    if (collection == null) return null;
    await _writeBarrier;
    final snapshot = await readDocumentLocalFirst(collection.reference.doc(id));
    final ownWrite = _ownWrites.notAppliedYet(id, snapshot.data());
    if (ownWrite != null) return ownWrite.value;
    final data = await collection.open(snapshot);
    return data == null ? null : _parse(data);
  }

  /// Writes [version] whole, replacing one with the same id.
  Future<void> save(RecipeVersion version) => _queue((collection) async {
    final sealed = await collection.seal(version.id, version.toJson());
    _ownWrites.create(version.id, sealed, version);
    final batch = collection.reference.firestore.batch()
      ..set(collection.reference.doc(version.id), sealed);
    unawaited(
      batch.commit().then<void>(
        (_) => _ownWrites.landed(version.id, sealed),
        onError: (Object error, StackTrace stackTrace) {
          _logRejected(version.id, error, stackTrace);
          // The cache rolls the write back.
          _ownWrites.remove(version.id);
        },
      ),
    );
  });

  /// Writes what [change] makes of the version [id] as it is now. It writes
  /// nothing when the version is gone, so a deleted one never comes back, or
  /// when [change] gives `null` or the same.
  Future<void> change(
    String id,
    RecipeVersion? Function(RecipeVersion version) change,
  ) => _queue((collection) async {
    final reference = collection.reference.doc(id);
    final snapshot = await readDocumentLocalFirst(reference);
    final stored = snapshot.data();
    final ownWrite = _ownWrites.notAppliedYet(id, stored);
    // Gone, or a document without a payload, which stays as it is.
    if (ownWrite == null && stored?[encryptedPayloadField] is! String) return;
    final version =
        ownWrite?.value ?? _parse((await collection.open(snapshot))!);
    final changed = change(version);
    if (changed == null || changed == version) return;
    final sealed = await collection.seal(id, changed.toJson());
    _ownWrites.update(
      id,
      overtaken: ownWrite,
      stored: stored,
      sealed: sealed,
      value: changed,
    );
    _commit(
      collection.reference.firestore.batch()..update(reference, sealed),
      id,
    );
  });

  /// Deletes the versions [ids].
  Future<void> delete(List<String> ids) => _queue((collection) async {
    final batch = collection.reference.firestore.batch();
    for (final id in ids) {
      _ownWrites.remove(id);
      batch.delete(collection.reference.doc(id));
    }
    _commit(batch, ids.join(', '));
  });

  Future<void> _queue(Future<void> Function(SealedCollection) write) {
    final collection = _collection;
    if (collection == null) {
      throw StateError('Recipe versions are not available while signed out.');
    }
    final result = _writeBarrier.then((_) => write(collection));
    _writeBarrier = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  void _commit(WriteBatch batch, String id) => commitBatchInBackground(
    batch,
    failureMessage: 'Server rejected recipe version $id.',
    logName: _logName,
    // The cache rolls the write back.
    onFailure: (_) => _ownWrites.remove(id),
  );

  Future<List<RecipeVersion>> _openAll(
    SealedCollection collection,
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final versions = await Future.wait(
      snapshot.docs.map((document) => _openOrSkip(collection, document)),
    );
    return List.unmodifiable(versions.nonNulls);
  }

  void _logRejected(String id, Object error, StackTrace stackTrace) =>
      logFailure(
        'Server rejected recipe version $id.',
        _logName,
        error,
        stackTrace,
      );

  void _logDenied(Object error, StackTrace stackTrace) => logFailure(
    'Recipe versions denied by Firestore rules.',
    _logName,
    error,
    stackTrace,
  );

  Future<RecipeVersion?> _openOrSkip(
    SealedCollection collection,
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    try {
      return _parse(
        await openDocument(
          document.data(),
          path: document.reference.path,
          cipher: collection.cipher,
        ),
      );
    } on Object catch (error, stackTrace) {
      logFailure(
        'Skipping unreadable recipe version ${document.id}.',
        _logName,
        error,
        stackTrace,
      );
      return null;
    }
  }

  RecipeVersion _parse(Map<String, dynamic> data) =>
      RecipeVersion.fromJson(normalizeFirestoreJson(data));
}
