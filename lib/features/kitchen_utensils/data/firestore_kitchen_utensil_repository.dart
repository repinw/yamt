import 'dart:async';
import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_store.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_store.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

const String _repositoryLogName = 'FirestoreKitchenUtensilRepository';

/// How long a save waits for the optional thumbnail after the photo upload;
/// a missing thumbnail is made later by the backfill.
const Duration _thumbnailUploadTimeout = Duration(seconds: 15);

/// Firestore/Firebase Storage kitchen utensil repository.
class FirestoreKitchenUtensilRepository implements KitchenUtensilRepository {
  /// Creates repository.
  new({
    required this._household,
    required this._sessionShutdownSignal,
    required this._imageStore,
    this._makeThumbnail = makeKitchenUtensilThumbnail,
  });

  final HouseholdStore<KitchenUtensilStore>? _household;
  final SessionShutdownSignal _sessionShutdownSignal;
  final KitchenUtensilImageStore _imageStore;
  final KitchenUtensilThumbnailMaker _makeThumbnail;
  final Set<String> _backfilling = <String>{};
  final Set<String> _undecodablePaths = <String>{};
  Future<void> _backfillBarrier = Future<void>.value();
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

  @override
  Future<String?> uploadImage({
    required String utensilId,
    required String imageId,
    required Uint8List bytes,
  }) async {
    final householdId = _currentHouseholdId();
    if (householdId == null) {
      return null;
    }
    final path = kitchenUtensilImageStoragePath(
      householdId: householdId,
      utensilId: utensilId,
      imageId: imageId,
    );
    final uploadedPath = await _imageStore.uploadBytes(
      path: path,
      bytes: bytes,
    );
    if (uploadedPath == null) {
      return null;
    }
    await _storeThumbnail(imageStoragePath: path, photoBytes: bytes).timeout(
      _thumbnailUploadTimeout,
      onTimeout: () {
        log(
          'Timed out storing the thumbnail of a kitchen utensil image.',
          name: _repositoryLogName,
        );
        return true;
      },
    );
    return uploadedPath;
  }

  @override
  Future<bool> deleteImage(String imageStoragePath) async {
    final photoDeleted = await _imageStore.deleteImage(imageStoragePath);
    final thumbnailDeleted = await _imageStore.deleteImage(
      kitchenUtensilThumbnailStoragePath(imageStoragePath),
    );
    return photoDeleted && thumbnailDeleted;
  }

  @override
  Future<String?> imageUrl(String imageStoragePath) async {
    final thumbnailUrl = await _imageStore.downloadUrl(
      kitchenUtensilThumbnailStoragePath(imageStoragePath),
    );
    if (thumbnailUrl != null) {
      return thumbnailUrl;
    }
    final photoUrl = await _imageStore.downloadUrl(imageStoragePath);
    if (photoUrl != null) {
      unawaited(_backfillThumbnail(imageStoragePath));
    }
    return photoUrl;
  }

  /// Makes and stores the thumbnail of a photo; failures are only logged,
  /// because the photo is stored and shows without it.
  ///
  /// Returns false when [photoBytes] are no image, so that no later try can
  /// make the thumbnail either.
  Future<bool> _storeThumbnail({
    required String imageStoragePath,
    required Uint8List photoBytes,
  }) async {
    try {
      final thumbnail = await _makeThumbnail(photoBytes);
      await _imageStore.uploadBytes(
        path: kitchenUtensilThumbnailStoragePath(imageStoragePath),
        bytes: thumbnail,
      );
      return true;
    } on FormatException catch (error, stackTrace) {
      log(
        'A kitchen utensil image is no image, so it gets no thumbnail.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to make the thumbnail of a kitchen utensil image.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }
  }

  /// Queues the thumbnail backfill of [imageStoragePath]: one at a time, once
  /// per path, and never again for a photo that is no image.
  Future<void> _backfillThumbnail(String imageStoragePath) {
    if (_undecodablePaths.contains(imageStoragePath) ||
        !_backfilling.add(imageStoragePath)) {
      return Future<void>.value();
    }
    final queued = _backfillBarrier.then((_) => _runBackfill(imageStoragePath));
    _backfillBarrier = queued;
    return queued;
  }

  /// Never throws, so the backfill queue keeps running.
  Future<void> _runBackfill(String imageStoragePath) async {
    try {
      final photoBytes = await _imageStore.downloadBytes(imageStoragePath);
      if (photoBytes != null) {
        final decodable = await _storeThumbnail(
          imageStoragePath: imageStoragePath,
          photoBytes: photoBytes,
        );
        if (!decodable) {
          _undecodablePaths.add(imageStoragePath);
        }
      }
    } on Object catch (error, stackTrace) {
      log(
        'Failed to load a kitchen utensil image for its thumbnail.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _backfilling.remove(imageStoragePath);
    }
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
        final json = Map<String, dynamic>.from(documents[index].data);
        final rawId = json['id'];
        if (rawId == null || (rawId is String && rawId.trim().isEmpty)) {
          json['id'] = documents[index].id;
        }
        utensils.add(KitchenUtensil.fromJson(json));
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
