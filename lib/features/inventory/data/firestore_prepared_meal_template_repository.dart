import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/data/firestore_json_normalizer.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/data/prepared_meal_snapshot_migration.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository_contract.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_store.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

const String _repositoryLogName = 'FirestorePreparedMealTemplateRepository';

/// Defines firestore prepared meal template repository.
class FirestorePreparedMealTemplateRepository
    with OldSnapshotTracking
    implements PreparedMealTemplateRepository {
  /// Creates an instance.
  new({required this._household, required this._sessionShutdownSignal});

  final HouseholdStore<PreparedMealTemplateStore>? _household;
  final SessionShutdownSignal _sessionShutdownSignal;

  /// Only called after [_currentHouseholdId] returned a household.
  PreparedMealTemplateStore get _store => _household!.store;
  Future<void> _writeBarrier = Future<void>.value();

  @override
  Stream<List<PreparedMeal>> watchAll() {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return Stream<List<PreparedMeal>>.value(const <PreparedMeal>[]);
    }
    return _watchAllForHousehold(householdId);
  }

  @override
  Future<List<PreparedMeal>> readAll() async {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return const <PreparedMeal>[];
    }
    return await _readAllForHousehold(householdId);
  }

  @override
  Future<bool> save(PreparedMeal template) {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return Future<bool>.value(false);
    }
    return _runExclusiveWrite(
      () => _store.save(
        householdId: householdId,
        id: template.id,
        data: template.toJson(),
      ),
    );
  }

  // Not behind the write barrier: the transaction waits for the server, which
  // a local save must not do. A save that gets there first makes it read again.
  @override
  Future<bool> update(
    String id,
    PreparedMeal? Function(PreparedMeal current) change,
  ) {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return Future<bool>.value(false);
    }
    return _store.update(
      householdId: householdId,
      id: id,
      change: (data) => change(_decode(id, data))?.toJson(),
    );
  }

  @override
  Future<bool> delete(String templateId) {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return Future<bool>.value(false);
    }
    return _runExclusiveWrite(
      () => _store.delete(householdId: householdId, id: templateId),
    );
  }

  @override
  Future<bool> migrateOldSnapshots(String id) {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return Future<bool>.value(false);
    }
    return _runExclusiveWrite(
      () => _store.update(
        householdId: householdId,
        id: id,
        change: addNeverStockedToSnapshots,
      ),
    );
  }

  String? _currentHouseholdId() {
    final householdId = _household?.householdId;
    if (householdId != null && householdId.isNotEmpty) {
      return householdId;
    }
    log(
      'No active household for prepared meal template repository.',
      name: _repositoryLogName,
    );
    return null;
  }

  Stream<List<PreparedMeal>> _watchAllForHousehold(String householdId) async* {
    final collectionPath = 'households/$householdId/prepared_meal_templates';
    final shutdownEpoch = _sessionShutdownSignal.epoch;
    try {
      await for (final documents in _store.watchAll(householdId: householdId)) {
        yield _decodeDocuments(documents);
      }
    } on FirebaseException catch (error, stackTrace) {
      if (_isShutdownRelatedPermissionDenied(
        error: error,
        shutdownEpoch: shutdownEpoch,
      )) {
        log(
          'Prepared meal template watch closed during session shutdown for '
          '$collectionPath.',
          name: _repositoryLogName,
        );
        yield const <PreparedMeal>[];
        return;
      }
      log(
        error.code == 'permission-denied'
            ? 'Prepared meal template watch denied by Firestore rules for '
                  '$collectionPath.'
            : 'Failed to watch prepared meal templates for '
                  'household $householdId.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to watch prepared meal templates for household $householdId.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<List<PreparedMeal>> _readAllForHousehold(String householdId) async {
    try {
      final documents = await _store.readAll(householdId: householdId);
      return _decodeDocuments(documents);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to read prepared meal templates for household $householdId.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  List<PreparedMeal> _decodeDocuments(
    List<PreparedMealTemplateDocument> documents,
  ) {
    noteOldSnapshots([for (final d in documents) (d.id, d.data)]);
    final templates = <PreparedMeal>[];
    for (var index = 0; index < documents.length; index += 1) {
      try {
        templates.add(_decode(documents[index].id, documents[index].data));
      } on Object catch (error, stackTrace) {
        log(
          'Skipping corrupted prepared meal template at index $index.',
          name: _repositoryLogName,
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    return templates;
  }

  /// Decodes a stored document.
  PreparedMeal _decode(String id, Map<String, dynamic> data) =>
      PreparedMeal.fromJson(withDocumentId(id, data));

  Future<T> _runExclusiveWrite<T>(Future<T> Function() operation) {
    final queuedOperation = _writeBarrier.then((_) => operation());
    _writeBarrier = queuedOperation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return queuedOperation;
  }

  bool _isShutdownRelatedPermissionDenied({
    required FirebaseException error,
    required int shutdownEpoch,
  }) {
    return error.code == 'permission-denied' &&
        (_sessionShutdownSignal.isInProgress ||
            _sessionShutdownSignal.hasShutdownSince(shutdownEpoch));
  }
}
