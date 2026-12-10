import 'dart:async';
import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_store.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_thumbnail.dart';

const String _logName = 'FirestoreKitchenUtensilRepository';

/// How long a save waits for the optional thumbnail after the photo upload;
/// a missing thumbnail is made later by the backfill.
const Duration _thumbnailUploadTimeout = Duration(seconds: 15);

/// Makes, uploads and backfills the thumbnails of utensil photos.
///
/// A thumbnail is optional: failures are only logged, because the photo is
/// stored and shows without it.
class KitchenUtensilThumbnailSync {
  /// Creates the thumbnail sync.
  new({
    required this._imageStore,
    required this._makeThumbnail,
  });

  final KitchenUtensilImageStore _imageStore;
  final KitchenUtensilThumbnailMaker _makeThumbnail;
  final Set<String> _backfilling = <String>{};
  final Set<String> _undecodablePaths = <String>{};
  Future<void> _backfillBarrier = Future<void>.value();

  /// Stores the thumbnail of a just uploaded photo, but waits at most 15
  /// seconds for it.
  Future<void> storeAfterUpload({
    required String imageStoragePath,
    required Uint8List photoBytes,
  }) async {
    await _storeThumbnail(
      imageStoragePath: imageStoragePath,
      photoBytes: photoBytes,
    ).timeout(
      _thumbnailUploadTimeout,
      onTimeout: () {
        log(
          'Timed out storing the thumbnail of a kitchen utensil image.',
          name: _logName,
        );
        return true;
      },
    );
  }

  /// Queues the thumbnail backfill of [imageStoragePath]: one at a time, once
  /// per path, and never again for a photo that is no image.
  Future<void> backfill(String imageStoragePath) {
    if (_undecodablePaths.contains(imageStoragePath) ||
        !_backfilling.add(imageStoragePath)) {
      return Future<void>.value();
    }
    final queued = _backfillBarrier.then((_) => _runBackfill(imageStoragePath));
    _backfillBarrier = queued;
    return queued;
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
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _backfilling.remove(imageStoragePath);
    }
  }
}
