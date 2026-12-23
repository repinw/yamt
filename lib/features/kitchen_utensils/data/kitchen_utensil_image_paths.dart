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
  return imageStoragePath.replaceFirst(RegExp(r'\.jpg$'), '_640.jpg');
}

/// Builds the path of the 256 px thumbnail that earlier versions stored. It
/// is never shown, only deleted with its photo.
///
/// Temporary compatibility, added in 3.12.0: removed from 3.15.0 on, together
/// with its delete in `KitchenUtensilPhotoRepository.deleteImage`.
String kitchenUtensilOldThumbnailStoragePath(String imageStoragePath) {
  return imageStoragePath.replaceFirst(RegExp(r'\.jpg$'), '_thumb.jpg');
}
