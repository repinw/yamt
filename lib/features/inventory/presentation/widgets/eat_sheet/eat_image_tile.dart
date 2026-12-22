import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/product_image_collage.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_hero_image.dart';

/// Tilted, framed food image of the food label pages. Without an own image
/// it shows the product images of the foods in [collageImageUrls], and
/// without those the drawn [icon], else the calm placeholder with the letter
/// [fallbackLetter], or a fallback icon without a letter.
class EatImageTile extends StatelessWidget {
  /// Creates the tile.
  const new({
    this.imageUrl,
    this.imageBytes,
    this.collageImageUrls = const <String?>[],
    this.size = AppFoodLabel.imageTile,
    this.angle = AppFoodLabel.imageTilt,
    this.fallbackKey,
    this.fallbackLetter,
    this.icon,
    super.key,
  });

  /// Image address.
  final String? imageUrl;

  /// Local image.
  final Uint8List? imageBytes;

  /// Product images of several foods, shown without an own image.
  final List<String?> collageImageUrls;

  /// Edge length of the tile.
  final double size;

  /// Tilt in radians.
  final double angle;

  /// Key of the placeholder shown without an image.
  final Key? fallbackKey;

  /// Letter shown on the calm placeholder without an image instead of the
  /// fallback icon, such as the first letter of the food's name.
  final String? fallbackLetter;

  /// Name of the drawn icon of the food, shown in place of the letter.
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final collageUrls = collageImageUrls;
    final collage = productCollageImageUrls(collageUrls);
    final letter = fallbackLetter;
    final hasImage =
        imageBytes != null ||
        normalizeProductImageUrl(imageUrl) != null ||
        collage.isNotEmpty;
    if (!hasImage && letter != null) {
      return SizedBox.square(
        key: fallbackKey,
        dimension: size,
        child: AppItemPicture(name: letter, icon: icon),
      );
    }
    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.tile,
          border: Border.all(color: colors.ink, width: AppFoodLabel.outline),
        ),
        child: SizedBox.square(
          dimension: size,
          // The image sits inside the frame, so the frame stays visible.
          child: Padding(
            padding: const EdgeInsets.all(AppFoodLabel.outline),
            child: ClipRect(
              child: EatSheetHeroImage(
                imageUrl: imageUrl,
                imageBytes: imageBytes,
                fallback: collage.isNotEmpty
                    ? ProductImageCollage(
                        key: const Key('eat_image_tile_collage'),
                        imageUrls: collage,
                      )
                    : letter == null
                    ? Center(
                        child: Icon(
                          Icons.restaurant_rounded,
                          key: fallbackKey,
                          color: colors.onTile,
                          size: size * AppFoodLabel.imageFallbackIconShare,
                        ),
                      )
                    : AppItemPicture(
                        key: fallbackKey,
                        name: letter,
                        icon: icon,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
