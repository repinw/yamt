import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/data/firestore_offline_writes.dart';
import 'package:yamt/core/data/own_writes.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/data/sealed_document.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/recipes/data/cook_run_dto.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/recipes_exceptions.dart';

part 'cook_run_repository.g.dart';

const _logName = 'CookRunRepository';

/// The plaintext field next to the payload that holds a run's generation.
const _generationField = 'generation';

/// The server rejected a create or a change of the run `id`.
typedef CookRunRejection = ({String id, bool created});

/// The cook run repository of the active household.
@riverpod
CookRunRepository cookRunRepository(Ref ref) {
  return CookRunRepository(scope: ref.watch(householdDataScopeProvider));
}

/// Stores the cook runs of a household, one encrypted document per run plus
/// the plaintext `generation`, `version_id` and `not_weighed`
/// (`cookRunPlaintextFields`) and the encrypted `details`
/// (`cookRunDetailsFields`).
///
/// A run is written whole once by [create]. After that every write is a
/// [mutate]: a change applied to the freshest local copy, one after another,
/// written with `update`, so a run that another device ended never comes
/// back. When two devices change the same line at once, the later wins.
///
/// The next cooking of a recipe reuses the run id, so a change of the ended
/// cooking that waits offline would land on it. So [create] stores a random
/// `generation`, every [mutate] sends the one it read, and the rules refuse
/// a change with another one.
///
/// A commit is only posted, so a [mutate] or [load] right after it can
/// overtake it and then goes on from the run it wrote ([OwnWrites]). A change
/// that changes nothing writes nothing.
///
/// The write order, [pending] and the own writes hold per instance, so they
/// end with the household's scope. The provider is auto-dispose: a caller
/// keeps it alive (`ref.keepAlive()`, closed in `finally`) until its writes
/// are staged.
///
/// The scope is `null` while signed out or while the household key is not
/// ready: reads then return no runs and writes throw a [StateError].
class CookRunRepository {
  /// Creates the repository for [scope].
  new({required HouseholdDataScope? scope})
    : _collection = scope == null
          ? null
          : SealedCollection(
              scope.firestore
                  .collection('households')
                  .doc(scope.householdId)
                  .collection('cook_runs'),
              cipher: scope.cipher,
            );

  final SealedCollection? _collection;
  Future<void> _writeBarrier = Future<void>.value();
  final _ownWrites = OwnWrites<CookRun>();
  final _rejected = StreamController<CookRunRejection>.broadcast(sync: true);

  /// The writes the server rejected; the local cache rolls them back.
  Stream<CookRunRejection> get rejected => _rejected.stream;

  /// Completes when every write started so far is staged.
  Future<void> get pending => _writeBarrier;

  /// Watches every run of the household. A run that does not open or parse
  /// is logged and left out; a watch that Firestore rules deny emits no
  /// runs and ends.
  Stream<List<CookRun>> watchAll() async* {
    final collection = _collection;
    if (collection == null) {
      yield const <CookRun>[];
      return;
    }
    try {
      await for (final snapshot in collection.reference.snapshots()) {
        final runs = await Future.wait(
          snapshot.docs.map((document) => _openOrSkip(collection, document)),
        );
        yield List.unmodifiable(runs.nonNulls);
      }
    } on FirebaseException catch (error, stackTrace) {
      if (error.code != 'permission-denied') rethrow;
      _log('Cook run watch denied by Firestore rules.', error, stackTrace);
      yield const <CookRun>[];
    }
  }

  /// Loads the run [id], from the local cache first so it works offline;
  /// `null` when it does not exist. Throws when it does not open or parse.
  Future<CookRun?> load(String id) async {
    final collection = _collection;
    if (collection == null) {
      return null;
    }
    return await _runOf(
      collection,
      await readDocumentLocalFirst(collection.reference.doc(id)),
    );
  }

  /// Writes the new [run] with a new generation. Firestore queues the write
  /// offline, so this does not wait for the server; a later rejection is
  /// logged and reported on [rejected]. It replaces a run with the same id,
  /// so a caller opens an existing run (a recipe has one per household).
  Future<void> create(CookRun run) => _queue((collection) async {
    final reference = collection.reference.doc(run.id);
    final sealed = {
      ...await collection.seal(run.id, run.toJson()),
      _generationField: const Uuid().v4(),
      ...cookRunPlaintextFields(run, stored: null),
      ...await cookRunDetailsFields(
        run,
        before: null,
        stored: null,
        path: reference.path,
        cipher: collection.cipher,
      ),
    };
    _ownWrites.create(run.id, sealed, run);
    final batch = collection.reference.firestore.batch()
      ..set(reference, sealed);
    unawaited(
      batch.commit().then<void>(
        (_) => _ownWrites.landed(run.id, sealed),
        onError: (Object error, StackTrace stackTrace) {
          _log('Server rejected cook run ${run.id}.', error, stackTrace);
          _reject(run.id, created: true);
        },
      ),
    );
  });

  /// Applies [change] to the freshest local copy of the run [id] and writes
  /// the result, after every earlier write of this repository; returns the
  /// changed run. Throws a [CookRunGoneException] when the run is gone, then
  /// writes nothing. A later rejection is reported on [rejected].
  Future<CookRun> mutate(String id, CookRun Function(CookRun run) change) =>
      _queue((collection) async {
        final reference = collection.reference.doc(id);
        final snapshot = await readDocumentLocalFirst(reference);
        final stored = snapshot.data();
        final ownWrite = _ownWrites.notAppliedYet(id, stored);
        final run = await _runOf(collection, snapshot);
        if (run == null) {
          throw CookRunGoneException(id);
        }
        final changed = change(run);
        if (changed.id != id) {
          throw ArgumentError.value(changed.id, 'change', 'changed the id');
        }
        if (changed == run) return run;
        final current = ownWrite?.sealed ?? stored;
        final generation = current?[_generationField];
        final sealed = {
          ...await collection.seal(id, changed.toJson()),
          // Temporary compatibility, added in 3.11.2; remove past min_version.
          _generationField: ?generation,
          ...cookRunPlaintextFields(changed, stored: current),
          ...await cookRunDetailsFields(
            changed,
            before: run,
            stored: current,
            path: reference.path,
            cipher: collection.cipher,
          ),
        };
        _ownWrites.update(
          id,
          overtaken: ownWrite,
          stored: stored,
          sealed: sealed,
          value: changed,
        );
        final batch = collection.reference.firestore.batch()
          ..update(reference, sealed);
        _commit(batch, id);
        return changed;
      });

  /// Adds the deletion of the run [id] to [batch], which the caller commits
  /// with other writes. Waits for the earlier writes first, so none of them
  /// lands after it. Throws a [StateError] while signed out.
  Future<void> stageDelete(WriteBatch batch, String id) async {
    final collection = _require();
    await _writeBarrier;
    _ownWrites.remove(id);
    batch.delete(collection.reference.doc(id));
  }

  // The run that [snapshot] stands for: the write it does not show yet, else
  // what it holds; `null` when it holds nothing.
  Future<CookRun?> _runOf(
    SealedCollection collection,
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final ownWrite = _ownWrites.notAppliedYet(snapshot.id, snapshot.data());
    if (ownWrite != null) {
      return ownWrite.value;
    }
    final data = await collection.open(snapshot);
    return data == null
        ? null
        : await cookRunFromStored(
            data,
            snapshot.data()!,
            path: snapshot.reference.path,
            cipher: collection.cipher,
          );
  }

  Future<T> _queue<T>(Future<T> Function(SealedCollection) write) {
    final collection = _require();
    final result = _writeBarrier.then((_) => write(collection));
    _writeBarrier = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  void _commit(WriteBatch batch, String id) {
    commitBatchInBackground(
      batch,
      failureMessage: 'Server rejected cook run $id.',
      logName: _logName,
      onFailure: (_) => _reject(id, created: false),
    );
  }

  // What this instance wrote of the run [id] no longer stands.
  void _reject(String id, {required bool created}) {
    _ownWrites.remove(id);
    _rejected.add((id: id, created: created));
  }

  SealedCollection _require() {
    final collection = _collection;
    if (collection == null) {
      throw StateError('Cook runs are not available while signed out.');
    }
    return collection;
  }

  Future<CookRun?> _openOrSkip(
    SealedCollection collection,
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    try {
      final data = await openDocument(
        document.data(),
        path: document.reference.path,
        cipher: collection.cipher,
      );
      return await cookRunFromStored(
        data,
        document.data(),
        path: document.reference.path,
        cipher: collection.cipher,
      );
    } on Object catch (error, stackTrace) {
      _log('Skipping unreadable cook run ${document.id}.', error, stackTrace);
      return null;
    }
  }

  void _log(String message, Object error, StackTrace stackTrace) {
    logFailure(message, _logName, error, stackTrace);
  }
}
