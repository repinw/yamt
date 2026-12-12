import 'dart:async';
import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';
import 'package:yamt/core/provider/firebase_storage_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_paths.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail.dart';

part 'kitchen_utensil_photo_repository.g.dart';

const String _logName = 'KitchenUtensilPhotoRepository';

/// How long the network may take to resolve an image URL that is already
/// remembered, before the remembered URL answers.
const Duration _rememberedUrlWait = Duration(seconds: 3);

/// The download URL resolved for a stored file, kept per user on this device.
const _rememberedUrl = PerUserPreference<StringPreference>(
  'kitchen_utensil_image_url',
  StringPreference.new,
);

/// Stores the photos of kitchen utensils and their thumbnails in Firebase
/// Storage. A thumbnail is optional: it is made in the background after the
/// photo is stored, or when the URL of a photo without one is asked for.
class KitchenUtensilPhotoRepository {
  /// Creates the repository. Without a storage, household or user it stores,
  /// uploads or remembers nothing.
  new({
    required this._storage,
    required this._householdId,
    required this._userId,
    required this._preferences,
    this._makeThumbnail = makeKitchenUtensilThumbnail,
  });

  final FirebaseStorage? _storage;
  final String? _householdId;
  final String? _userId;
  final AppPreferences _preferences;
  final KitchenUtensilThumbnailMaker _makeThumbnail;
  final Map<String, Future<void>> _thumbnailWork = <String, Future<void>>{};
  final Set<String> _backfilling = <String>{};
  final Set<String> _undecodablePaths = <String>{};
  Future<void> _backfillBarrier = Future<void>.value();

  /// Uploads [bytes] as an image of a utensil and returns the storage path,
  /// or null when it cannot be uploaded. Returns as soon as the image is
  /// uploaded; its thumbnail follows in the background.
  Future<String?> uploadImage({
    required String utensilId,
    required String imageId,
    required Uint8List bytes,
  }) async {
    final householdId = _householdId;
    if (householdId == null || householdId.isEmpty) {
      log('No active household for kitchen utensil photos.', name: _logName);
      return null;
    }
    final path = kitchenUtensilImageStoragePath(
      householdId: householdId,
      utensilId: utensilId,
      imageId: imageId,
    );
    if (!await _upload(path, bytes)) {
      return null;
    }
    unawaited(_trackThumbnailWork(path, _storeThumbnail(path, bytes)));
    return path;
  }

  /// Deletes the image and returns at once. Its thumbnail is deleted in the
  /// background, after thumbnail work that still runs for the image. Missing
  /// files count as success.
  Future<bool> deleteImage(String imageStoragePath) async {
    final photoDeleted = await _delete(imageStoragePath);
    unawaited(_deleteThumbnail(imageStoragePath));
    return photoDeleted;
  }

  /// Resolves the download URL of the thumbnail of a stored image, or of the
  /// full photo while the thumbnail is missing (and then makes the thumbnail
  /// in the background). Returns null when neither exists.
  ///
  /// Resolved URLs are remembered on this device. A remembered thumbnail URL
  /// answers at once, because Firebase Storage retries a long time without
  /// network. A remembered photo URL answers when the network fails or takes
  /// more than 3 seconds. Without one, a network failure is thrown, so that
  /// the caller can retry.
  Future<String?> imageUrl(String imageStoragePath) async {
    final thumbnailPath = kitchenUtensilThumbnailStoragePath(imageStoragePath);
    final rememberedThumbnailUrl = await _recall(thumbnailPath);
    if (rememberedThumbnailUrl != null) {
      return rememberedThumbnailUrl;
    }
    final rememberedPhotoUrl = await _recall(imageStoragePath);
    try {
      final lookup = _lookUpUrl(imageStoragePath, thumbnailPath);
      return rememberedPhotoUrl == null
          ? await lookup
          : await lookup.timeout(
              _rememberedUrlWait,
              onTimeout: () {
                log(
                  'Timed out resolving a kitchen utensil image URL, using '
                  'the remembered one.',
                  name: _logName,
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

  Future<String?> _lookUpUrl(String path, String thumbnailPath) async {
    final thumbnailUrl = await _downloadUrl(thumbnailPath);
    if (thumbnailUrl != null) {
      unawaited(_remember(thumbnailPath, thumbnailUrl));
      return thumbnailUrl;
    }
    final photoUrl = await _downloadUrl(path);
    if (photoUrl != null) {
      unawaited(_remember(path, photoUrl));
      unawaited(_backfill(path));
    }
    return photoUrl;
  }

  /// Queues the thumbnail backfill of [path]: one at a time, once per path,
  /// never again for a photo that is no image, and not while the thumbnail of
  /// a just uploaded photo is being made.
  Future<void> _backfill(String path) {
    if (_undecodablePaths.contains(path) ||
        _thumbnailWork.containsKey(path) ||
        !_backfilling.add(path)) {
      return Future<void>.value();
    }
    final queued = _backfillBarrier.then(
      (_) => _trackThumbnailWork(path, _backfillPhoto(path)),
    );
    _backfillBarrier = queued;
    return queued;
  }

  /// Never throws, so the backfill queue keeps running.
  Future<void> _backfillPhoto(String path) async {
    try {
      final photoBytes = await _storage?.ref(path).getData();
      if (photoBytes != null && !await _storeThumbnail(path, photoBytes)) {
        _undecodablePaths.add(path);
      }
    } on Object catch (error, stackTrace) {
      if (!_isMissing(error)) {
        _logFailure('Failed to load a utensil photo.', error, stackTrace);
      }
    } finally {
      _backfilling.remove(path);
    }
  }

  /// Makes and stores the thumbnail of a photo. Never throws. Returns false
  /// when [photoBytes] are no image, so that no later try can make it.
  Future<bool> _storeThumbnail(String path, Uint8List photoBytes) async {
    try {
      final thumbnail = await _makeThumbnail(photoBytes);
      await _upload(kitchenUtensilThumbnailStoragePath(path), thumbnail);
      return true;
    } on FormatException catch (error, stackTrace) {
      _logFailure('A utensil photo is no image.', error, stackTrace);
      return false;
    } on Object catch (error, stackTrace) {
      _logFailure('Failed to make a utensil thumbnail.', error, stackTrace);
      return true;
    }
  }

  /// Remembers [work] as the thumbnail work of [path] until it is done.
  Future<void> _trackThumbnailWork(String path, Future<Object?> work) {
    final tracked = work.then<void>((_) {}).whenComplete(() {
      unawaited(_thumbnailWork.remove(path));
    });
    _thumbnailWork[path] = tracked;
    return tracked;
  }

  /// Waits for thumbnail work that still runs for [path], so that no thumbnail
  /// is stored after the delete, then deletes it. Never throws.
  Future<void> _deleteThumbnail(String path) async {
    final thumbnailPath = kitchenUtensilThumbnailStoragePath(path);
    await (_thumbnailWork[path] ?? Future<void>.value());
    await _delete(thumbnailPath);
    await _forget(path);
    await _forget(thumbnailPath);
  }

  Future<bool> _upload(String path, Uint8List bytes) async {
    final storage = _storage;
    if (storage == null) {
      return false;
    }
    try {
      await storage
          .ref(path)
          .putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      return true;
    } on Object catch (error, stackTrace) {
      _logFailure('Failed to upload a utensil image.', error, stackTrace);
      return false;
    }
  }

  Future<bool> _delete(String path) async {
    try {
      await _storage?.ref(path).delete();
      return _storage != null;
    } on Object catch (error, stackTrace) {
      if (_isMissing(error)) {
        return true;
      }
      _logFailure('Failed to delete a utensil image.', error, stackTrace);
      return false;
    }
  }

  /// The download URL of [path], or null when the file does not exist.
  /// Throws on other failures, so that callers can retry.
  Future<String?> _downloadUrl(String path) async {
    try {
      return await _storage?.ref(path).getDownloadURL();
    } on Object catch (error, stackTrace) {
      if (_isMissing(error)) {
        return null;
      }
      _logFailure('Failed to load a utensil image URL.', error, stackTrace);
      rethrow;
    }
  }

  bool _isMissing(Object error) =>
      error is FirebaseException && error.code == 'object-not-found';

  StringPreference? _rememberedKey(String path) {
    final userId = _userId;
    return userId == null
        ? null
        : _rememberedUrl.forUser(userId, segment: path);
  }

  Future<String?> _recall(String path) async =>
      await _rememberedKey(path)?.read(_preferences);

  Future<void> _remember(String path, String url) =>
      _changeRemembered(() => _rememberedKey(path)?.write(_preferences, url));

  Future<void> _forget(String path) =>
      _changeRemembered(() => _rememberedKey(path)?.remove(_preferences));

  /// Never throws: a URL that is not remembered only costs a lookup later.
  Future<void> _changeRemembered(Future<bool>? Function() change) async {
    try {
      await change();
    } on Object catch (error, stackTrace) {
      _logFailure('Failed to update a remembered URL.', error, stackTrace);
    }
  }

  void _logFailure(String message, Object error, StackTrace stackTrace) {
    log(message, name: _logName, error: error, stackTrace: stackTrace);
  }
}

/// Utensil photo repository of the active household.
@riverpod
KitchenUtensilPhotoRepository kitchenUtensilPhotoRepository(Ref ref) {
  return KitchenUtensilPhotoRepository(
    storage: ref.watch(firebaseStorageProvider),
    householdId: ref.watch(householdDataScopeProvider)?.householdId,
    userId: ref.watch(userDataCipherProvider)?.uid,
    preferences: ref.watch(appPreferencesProvider),
  );
}
