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
