import 'dart:async';
import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_store.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_url_memory.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_store.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail_sync.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

const String _repositoryLogName = 'FirestoreKitchenUtensilRepository';

/// How long the network may take to resolve an image URL that is already
/// remembered, before the remembered URL answers.
const Duration _rememberedUrlWait = Duration(seconds: 3);

/// Firestore/Firebase Storage kitchen utensil repository.
class FirestoreKitchenUtensilRepository implements KitchenUtensilRepository {
  /// Creates repository.
  new({
    required this._household,
    required this._sessionShutdownSignal,
    required this._imageStore,
    required AppPreferences preferences,
    KitchenUtensilThumbnailMaker makeThumbnail = makeKitchenUtensilThumbnail,
  }) : _thumbnails = KitchenUtensilThumbnailSync(
         imageStore: _imageStore,
         makeThumbnail: makeThumbnail,
       ),
       _urls = KitchenUtensilImageUrlMemory(preferences);

  final HouseholdStore<KitchenUtensilStore>? _household;
  final SessionShutdownSignal _sessionShutdownSignal;
  final KitchenUtensilImageStore _imageStore;
  final KitchenUtensilThumbnailSync _thumbnails;
  final KitchenUtensilImageUrlMemory _urls;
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
    unawaited(
      _thumbnails.storeAfterUpload(imageStoragePath: path, photoBytes: bytes),
    );
    return uploadedPath;
  }

  @override
  Future<bool> deleteImage(String imageStoragePath) async {
    final photoDeleted = await _imageStore.deleteImage(imageStoragePath);
    unawaited(
      _thumbnails
          .deleteThumbnail(imageStoragePath)
          .then((_) => _urls.forgetImage(imageStoragePath)),
    );
    return photoDeleted;
  }

  @override
  Future<String?> imageUrl(String imageStoragePath) async {
    final thumbnailPath = kitchenUtensilThumbnailStoragePath(imageStoragePath);
    final rememberedThumbnailUrl = await _urls.recall(thumbnailPath);
    if (rememberedThumbnailUrl != null) {
      return rememberedThumbnailUrl;
    }
    final rememberedPhotoUrl = await _urls.recall(imageStoragePath);
    try {
      final lookup = _lookUpImageUrl(imageStoragePath, thumbnailPath);
      return rememberedPhotoUrl == null
          ? await lookup
          : await lookup.timeout(
              _rememberedUrlWait,
              onTimeout: () {
                log(
                  'Timed out resolving a kitchen utensil image URL, using '
                  'the remembered one.',
                  name: _repositoryLogName,
                );
                return rememberedPhotoUrl;
              },
            );
    } on Object {
      if (rememberedPhotoUrl == null) {
        rethrow;
      }
      return rememberedPhotoUrl;
    }
  }

  Future<String?> _lookUpImageUrl(
    String imageStoragePath,
    String thumbnailPath,
  ) async {
    final thumbnailUrl = await _imageStore.downloadUrl(thumbnailPath);
    if (thumbnailUrl != null) {
      unawaited(_urls.remember(thumbnailPath, thumbnailUrl));
      return thumbnailUrl;
    }
    final photoUrl = await _imageStore.downloadUrl(imageStoragePath);
    if (photoUrl != null) {
      unawaited(_urls.remember(imageStoragePath, photoUrl));
      unawaited(_thumbnails.backfill(imageStoragePath));
    }
    return photoUrl;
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
