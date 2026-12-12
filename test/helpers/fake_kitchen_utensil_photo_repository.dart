import 'dart:typed_data';

import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_photo_repository.dart';

/// Keeps no photos: records uploads and deletes, and hands out a URL for every
/// stored path.
class FakeKitchenUtensilPhotoRepository
    implements KitchenUtensilPhotoRepository {
  /// Creates the fake; uploads succeed unless [uploadSucceeds] is false.
  new({this.uploadSucceeds = true});

  /// Whether [uploadImage] stores the photo.
  bool uploadSucceeds;

  /// The paths of the uploaded photos, in order.
  final uploadedPaths = <String>[];

  /// The paths of the deleted photos, in order.
  final deletedImagePaths = <String>[];

  @override
  Future<String?> uploadImage({
    required String utensilId,
    required String imageId,
    required Uint8List bytes,
  }) async {
    if (!uploadSucceeds) {
      return null;
    }
    final path =
        'households/household-1/kitchen_utensils/$utensilId/images/$imageId.jpg';
    uploadedPaths.add(path);
    return path;
  }

  @override
  Future<bool> deleteImage(String imageStoragePath) async {
    deletedImagePaths.add(imageStoragePath);
    return true;
  }

  @override
  Future<String?> imageUrl(String imageStoragePath) async =>
      'https://example.test/$imageStoragePath';
}
