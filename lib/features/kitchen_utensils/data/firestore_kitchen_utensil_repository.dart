import 'dart:async';
import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_store.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

const String _repositoryLogName = 'FirestoreKitchenUtensilRepository';

/// Firestore kitchen utensil repository.
class FirestoreKitchenUtensilRepository implements KitchenUtensilRepository {
  /// Creates repository.
  new({required this._household, required this._sessionShutdownSignal});

  final HouseholdStore<KitchenUtensilStore>? _household;
  final SessionShutdownSignal _sessionShutdownSignal;
  Future<void> _writeBarrier = Future<void>.value();

  /// Only called after [_currentHouseholdId] returned a household.
  KitchenUtensilStore get _store => _household!.store;

  @override
  Stream<List<KitchenUtensil>> watchAll() {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return Stream<List<KitchenUtensil>>.value(const <KitchenUtensil>[]);
    }
    return _watchAllForHousehold(householdId);
  }

  @override
  Future<List<KitchenUtensil>> readAll() async {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return const <KitchenUtensil>[];
    }
    return await _readAllForHousehold(householdId);
  }

  @override
  Future<bool> save(KitchenUtensil utensil) {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return Future<bool>.value(false);
    }
    return _runExclusiveWrite(() {
      return _store.upsert(
        householdId: householdId,
        utensilId: utensil.id,
        data: utensil.toJson(),
      );
    });
  }

  // Not behind the write barrier: the transaction waits for the server, which
  // a local save must not do.
  @override
  Future<bool> update(
    String utensilId,
    KitchenUtensil Function(KitchenUtensil current) change,
  ) {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return Future<bool>.value(false);
    }
    return _store.update(
      householdId: householdId,
      utensilId: utensilId,
      change: (data) => change(_decode(utensilId, data)).toJson(),
    );
  }

  @override
  Future<bool> delete(String utensilId) {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return Future<bool>.value(false);
    }
    return _runExclusiveWrite(() {
      return _store.delete(householdId: householdId, utensilId: utensilId);
    });
  }

  String? _currentHouseholdId() {
    final householdId = _household?.householdId;
    if (householdId != null && householdId.isNotEmpty) {
      return householdId;
    }
    log(
      'No active household for kitchen utensil repository.',
      name: _repositoryLogName,
    );
    return null;
  }

  Stream<List<KitchenUtensil>> _watchAllForHousehold(
    String householdId,
  ) async* {
    final collectionPath = 'households/$householdId/kitchen_utensils';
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
          'Kitchen utensil watch closed during session shutdown for '
          '$collectionPath.',
          name: _repositoryLogName,
        );
        yield const <KitchenUtensil>[];
        return;
      }
      log(
        error.code == 'permission-denied'
            ? 'Kitchen utensil watch denied by Firestore rules for '
                  '$collectionPath.'
            : 'Failed to watch kitchen utensils for household $householdId.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to watch kitchen utensils for household $householdId.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<List<KitchenUtensil>> _readAllForHousehold(String householdId) async {
    try {
      final documents = await _store.readAll(householdId: householdId);
      return _decodeDocuments(documents);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to read kitchen utensils for household $householdId.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return const <KitchenUtensil>[];
    }
  }

  List<KitchenUtensil> _decodeDocuments(
    List<KitchenUtensilDocument> documents,
  ) {
    final utensils = <KitchenUtensil>[];
    for (var index = 0; index < documents.length; index += 1) {
      try {
        utensils.add(_decode(documents[index].id, documents[index].data));
      } on Object catch (error, stackTrace) {
        log(
          'Skipping corrupted kitchen utensil at index $index.',
          name: _repositoryLogName,
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    return utensils;
  }

  // The utensil of the document [id]; without an id of its own it takes that.
  KitchenUtensil _decode(String id, Map<String, dynamic> data) {
    final json = Map<String, dynamic>.from(data);
    final rawId = json['id'];
    if (rawId == null || (rawId is String && rawId.trim().isEmpty)) {
      json['id'] = id;
    }
    return KitchenUtensil.fromJson(json);
  }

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
