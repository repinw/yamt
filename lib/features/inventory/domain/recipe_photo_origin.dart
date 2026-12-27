import 'package:yamt/features/inventory/domain/prepared_meal.dart';

// The fixed name under which the app stores the pictures it makes itself.
final _aiPicturePath = RegExp(
  r'(households|users)/[^/]+/recipes/[^/]+/images/cover\.jpg$',
);

/// Where the picture of a recipe comes from.
extension RecipePhotoOrigin on PreparedMeal {
  /// Whether the recipe has a photo of the cook's own, an imported one
  /// included. An AI picture is not one.
  bool get hasOwnPhoto {
    if (imageAssetId != null) return true;
    final url = imageUrl;
    if (url == null) return false;
    // A storage link carries the path of its file as one encoded segment.
    final path = Uri.tryParse(url)?.path.replaceAll('%2F', '/');
    return path == null || !_aiPicturePath.hasMatch(path);
  }
}
