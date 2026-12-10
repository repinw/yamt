import 'dart:typed_data';

import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

/// Repository for household-shared kitchen utensils.
abstract interface class KitchenUtensilRepository {
  /// Watches all utensils.
  Stream<List<KitchenUtensil>> watchAll();

  /// Reads all utensils once.
  Future<List<KitchenUtensil>> readAll();

  /// Saves one utensil.
  Future<bool> save(KitchenUtensil utensil);

  /// Deletes one utensil.
  Future<bool> delete(String utensilId);

  /// Uploads utensil image and its small thumbnail and returns the storage
  /// path of the image. Returns null and keeps nothing when either fails.
  Future<String?> uploadImage({
    required String utensilId,
    required String imageId,
    required Uint8List bytes,
  });

  /// Deletes utensil image and its thumbnail. Missing files count as success.
  Future<bool> deleteImage(String imageStoragePath);

  /// Resolves the download URL of the thumbnail of a stored image path.
  ///
  /// Falls back to the full photo for utensils saved before thumbnails.
  /// Returns null when neither exists. Throws on other failures.
  Future<String?> imageUrl(String imageStoragePath);
}
