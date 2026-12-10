import 'dart:async';
import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_store.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail.dart';

const String _logName = 'FirestoreKitchenUtensilRepository';

/// Makes, uploads and backfills the thumbnails of utensil photos.
///
/// A thumbnail is optional: failures are only logged, because the photo is
/// stored and shows without it.
class KitchenUtensilThumbnailSync {
  /// Creates the thumbnail sync.
  new({required this._imageStore, required this._makeThumbnail});

  final KitchenUtensilImageStore _imageStore;
  final KitchenUtensilThumbnailMaker _makeThumbnail;
  final Set<String> _backfilling = <String>{};
  final Set<String> _undecodablePaths = <String>{};
  final Map<String, Future<void>> _thumbnailWork = <String, Future<void>>{};
  Future<void> _backfillBarrier = Future<void>.value();

  /// Stores the thumbnail of a just uploaded photo. Never throws, so the
  /// caller can run it in the background.
  Future<void> storeAfterUpload({
    required String imageStoragePath,
    required Uint8List photoBytes,
  }) {
    return _track(
      imageStoragePath,
      _storeThumbnail(
        imageStoragePath: imageStoragePath,
        photoBytes: photoBytes,
      ).then<void>((_) {}),
    );
  }

  /// Completes when the thumbnail work that runs now for [imageStoragePath]
  /// (the upload of a new photo or a backfill) is done, so that a delete can
  /// remove what it stores. Never throws.
  Future<void> waitForThumbnailWork(String imageStoragePath) {
    return _thumbnailWork[imageStoragePath] ?? Future<void>.value();
  }

  /// Deletes the thumbnail of [imageStoragePath] once the thumbnail work that
  /// still runs for it is done. Never throws.
  Future<void> deleteThumbnail(String imageStoragePath) async {
    try {
      await waitForThumbnailWork(imageStoragePath);
      await _imageStore.deleteImage(
        kitchenUtensilThumbnailStoragePath(imageStoragePath),
      );
    } on Object catch (error, stackTrace) {
      log(
        'Failed to delete the thumbnail of a kitchen utensil image.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Queues the thumbnail backfill of [imageStoragePath]: one at a time, once
  /// per path, never again for a photo that is no image, and not while the
  /// thumbnail of a just uploaded photo is being made.
  Future<void> backfill(String imageStoragePath) {
    if (_undecodablePaths.contains(imageStoragePath) ||
        _thumbnailWork.containsKey(imageStoragePath) ||
        !_backfilling.add(imageStoragePath)) {
      return Future<void>.value();
    }
    final queued = _backfillBarrier.then((_) => _runBackfill(imageStoragePath));
    _backfillBarrier = queued;
    return queued;
  }

  /// Remembers [work] as the running thumbnail work of [imageStoragePath]
  /// until it is done.
  Future<void> _track(String imageStoragePath, Future<void> work) {
    final tracked = work.whenComplete(() {
      unawaited(_thumbnailWork.remove(imageStoragePath));
    });
    _thumbnailWork[imageStoragePath] = tracked;
    return tracked;
  }

  /// Makes and stores the thumbnail of a photo.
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
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to make the thumbnail of a kitchen utensil image.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }
  }

  /// Never throws, so the backfill queue keeps running.
  Future<void> _runBackfill(String imageStoragePath) {
    return _track(imageStoragePath, _backfillPhoto(imageStoragePath));
  }

  Future<void> _backfillPhoto(String imageStoragePath) async {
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
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _backfilling.remove(imageStoragePath);
    }
  }
}
