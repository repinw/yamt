import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_photo_repository.dart';

part 'kitchen_utensil_image_url_provider.g.dart';

/// Loads the download URL of the thumbnail of a stored kitchen utensil image,
/// or of the full photo when no thumbnail exists.
@riverpod
Future<String?> kitchenUtensilImageUrl(Ref ref, String imageStoragePath) {
  return ref
      .watch(kitchenUtensilPhotoRepositoryProvider)
      .imageUrl(imageStoragePath);
}
