import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/utils/product_image_url.dart';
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
  /// Without [showInitial], a missing photo leaves the plain background.
  new({
    required PreparedMeal meal,
    this.size = double.infinity,
    this.background,
    this.borderRadius,
    bool showInitial = true,
    super.key,
  }) : label = showInitial ? meal.name : null,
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
       borderRadius = null,
       background = null;

  /// The name whose first letter stands in for a missing photo; `null`
  /// for none.
  final String? label;

  /// The stored photo.
  final String? imageAssetId;

  /// The image link.
  final String? imageUrl;

  /// The images of the foods.
  final List<String?> componentImageUrls;

  /// Edge length; [double.infinity] fills the parent.
  final double size;

  /// The plain color under the picture; `null` for the calm surface of the
  /// theme.
  final Color? background;

  /// The corners; `null` for [AppRadius.md].
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageRef = maybeLocalImageAssetRef(imageAssetId);
    final imageBytes = imageRef == null
        ? null
        : ref.watch(localImageBytesProvider(imageRef)).asData?.value;
    final label = this.label;
    final hasImage =
        imageBytes != null ||
        normalizeProductImageUrl(imageUrl) != null ||
        productCollageImageUrls(componentImageUrls).isNotEmpty;
    if (!hasImage && label != null) {
      final placeholder = AppItemPicture(
        name: label,
        icon: ref.watch(
          itemIconsProvider.select((known) => known.shownIcon(label, null)),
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
      borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.md),
      background: background,
    );
  }
}
