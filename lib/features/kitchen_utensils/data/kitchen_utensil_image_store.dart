import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

const String _imageStoreLogName = 'FirebaseKitchenUtensilImageStore';

/// Builds the Firebase Storage path for a utensil photo.
String kitchenUtensilImageStoragePath({
  required String householdId,
  required String utensilId,
  required String imageId,
}) {
  return 'households/$householdId/kitchen_utensils/$utensilId/images/'
      '$imageId.jpg';
}

/// Builds the Firebase Storage path of the thumbnail of a utensil photo.
///
/// The thumbnail lies beside the photo, so the same storage rule covers both.
String kitchenUtensilThumbnailStoragePath(String imageStoragePath) {
  return imageStoragePath.replaceFirst(RegExp(r'\.jpg$'), '_thumb.jpg');
}

/// Store for utensil images.
abstract interface class KitchenUtensilImageStore {
  /// Uploads image bytes and returns the storage path.
  Future<String?> uploadBytes({required String path, required Uint8List bytes});

  /// Deletes image at path. Missing images count as success.
  Future<bool> deleteImage(String path);

  /// Resolves a download URL for path.
  ///
  /// Returns null when the photo does not exist. Throws on other failures so
  /// that callers can retry.
  Future<String?> downloadUrl(String path);

  /// Downloads the bytes stored at path.
  ///
  /// Returns null when the photo does not exist. Throws on other failures.
  Future<Uint8List?> downloadBytes(String path);
}

/// Firebase Storage implementation.
class FirebaseKitchenUtensilImageStore implements KitchenUtensilImageStore {
  /// Creates image store.
  const new({required this._storage});

  final FirebaseStorage _storage;

  @override
  Future<String?> uploadBytes({
    required String path,
    required Uint8List bytes,
  }) async {
    try {
      await _storage
          .ref(path)
          .putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      return path;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to upload kitchen utensil image.',
        name: _imageStoreLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  @override
  Future<bool> deleteImage(String path) async {
    try {
      await _storage.ref(path).delete();
      return true;
    } on FirebaseException catch (error, stackTrace) {
      if (error.code == 'object-not-found') {
        return true;
      }
      log(
        'Failed to delete kitchen utensil image.',
        name: _imageStoreLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to delete kitchen utensil image.',
        name: _imageStoreLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  @override
  Future<String?> downloadUrl(String path) async {
    try {
      return await _storage.ref(path).getDownloadURL();
    } on FirebaseException catch (error, stackTrace) {
      if (error.code == 'object-not-found') {
        return null;
      }
      _logDownloadFailure(error, stackTrace);
      rethrow;
    } on Object catch (error, stackTrace) {
      _logDownloadFailure(error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<Uint8List?> downloadBytes(String path) async {
    try {
      return await _storage.ref(path).getData();
    } on FirebaseException catch (error) {
      if (error.code == 'object-not-found') {
        return null;
      }
      rethrow;
    }
  }

  void _logDownloadFailure(Object error, StackTrace stackTrace) {
    log(
      'Failed to load kitchen utensil image URL.',
      name: _imageStoreLogName,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
