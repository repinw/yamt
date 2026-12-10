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

  /// Uploads utensil image and returns the storage path of the image.
  ///
  /// Returns as soon as the image is uploaded. A small thumbnail beside it is
  /// made and uploaded in the background; one that cannot be made or uploaded
  /// is logged and left for [imageUrl] to make later. Returns null when the
  /// image itself cannot be uploaded.
  Future<String?> uploadImage({
    required String utensilId,
    required String imageId,
    required Uint8List bytes,
  });

  /// Deletes utensil image and returns at once. Its thumbnail is deleted in
  /// the background, after thumbnail work that still runs for the image.
  /// Missing files count as success.
  Future<bool> deleteImage(String imageStoragePath);

  /// Resolves the download URL of the thumbnail of a stored image path.
  ///
  /// A URL resolved before on this device is remembered. A remembered
  /// thumbnail URL answers at once. Otherwise the network answers and its URL
  /// is remembered; when a photo URL is remembered, the remembered URL answers
  /// if the network fails or takes more than 3 seconds, so that a photo shown
  /// once stays visible offline.
  ///
  /// Falls back to the full photo when the thumbnail is missing (utensils
  /// saved before thumbnails, or a thumbnail that failed at upload) and then
  /// makes the thumbnail in the background. Returns null when neither exists.
  /// Throws on other failures when nothing is remembered.
  Future<String?> imageUrl(String imageStoragePath);
}
