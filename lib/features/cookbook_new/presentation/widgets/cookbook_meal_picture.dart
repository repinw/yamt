import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/product_image_collage.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/'
    'prepared_meal_cover.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

/// Square picture of a meal: its stored photo, its image link, the images of
/// its foods, the drawn icon known for its name, or the calm placeholder with
/// its first letter.
class CookbookMealPicture extends ConsumerWidget {
  /// Creates the picture of [meal] with the edge length [size].
  new({
    required PreparedMeal meal,
    this.size = double.infinity,
    this.fillsFrame = false,
    super.key,
  }) : label = meal.name,
       imageAssetId = meal.imageAssetId,
       imageUrl = meal.imageUrl,
       componentImageUrls = [
         for (final component in meal.components) component.imageUrl,
       ];

  /// Creates the picture of the cook run [run] shown as [name]: the photo of
  /// its recipe, or the first letter of [name].
  new run(
    CookRun run, {
    required String name,
    this.size = double.infinity,
    super.key,
  }) : label = name,
       imageAssetId = run.imageAssetId,
       imageUrl = run.imageUrl,
       componentImageUrls = const [],
       fillsFrame = false;

  /// The name whose first letter stands in for a missing photo.
  final String label;

  /// The stored photo.
  final String? imageAssetId;

  /// The image link.
  final String? imageUrl;

  /// The images of the foods.
  final List<String?> componentImageUrls;

  /// Edge length; [double.infinity] fills the parent.
  final double size;

  /// Whether the picture fills a frame that has its own corners and hairline,
  /// such as a card: then it has no round corners and no hairline of its own.
  final bool fillsFrame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageRef = maybeLocalImageAssetRef(imageAssetId);
    final imageBytes = imageRef == null
        ? null
        : ref.watch(localImageBytesProvider(imageRef)).asData?.value;
    final hasImage =
        imageBytes != null ||
        normalizeProductImageUrl(imageUrl) != null ||
        productCollageImageUrls(componentImageUrls).isNotEmpty;
    if (!hasImage) {
      final placeholder = AppImageSurface(
        fillsFrame: fillsFrame,
        child: AppItemPicture(
          name: label,
          icon: ref.watch(
            itemIconsProvider.select((known) => known.shownIcon(label, null)),
          ),
          surface: false,
        ),
      );
      return size.isFinite
          ? SizedBox.square(dimension: size, child: placeholder)
          : placeholder;
    }
    return PreparedMealCover(
      label: label,
      imageBytes: imageBytes,
      imageUrl: imageUrl,
      componentImageUrls: componentImageUrls,
      size: size,
      borderRadius: fillsFrame
          ? BorderRadius.zero
          : BorderRadius.circular(AppRadius.md),
    );
  }
}
