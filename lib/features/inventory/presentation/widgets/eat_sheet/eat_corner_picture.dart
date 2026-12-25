import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/initial_of.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/product_image_collage.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_hero_image.dart';

/// The square picture in the top right corner of the eat page: the photo,
/// else the pictures of the ingredients, else the drawn [icon], else the
/// first letter of [name]. It sits flush in the corner, so only its bottom
/// left is round.
class EatCornerPicture extends StatelessWidget {
  /// Creates the picture with edge length [size].
  const new({
    required this.name,
    required this.size,
    required this.clearance,
    this.imageUrl,
    this.imageBytes,
    this.collageImageUrls = const <String?>[],
    this.fallbackKey,
    this.icon,
    super.key,
  });

  /// Key of the whole picture.
  static const pictureKey = Key('eat_page_corner_picture');

  /// The name whose first letter stands for a missing picture.
  final String name;

  /// Edge length.
  final double size;

  /// Height at the top that the top row covers, so a letter or icon stands
  /// below it.
  final double clearance;

  /// Image address.
  final String? imageUrl;

  /// Local image.
  final Uint8List? imageBytes;

  /// Product images of several foods, shown without an own image.
  final List<String?> collageImageUrls;

  /// Key of what stands in for a missing photo.
  final Key? fallbackKey;

  /// Name of the drawn icon, shown in place of the letter.
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final collage = productCollageImageUrls(collageImageUrls);
    final theme = Theme.of(context);
    final letter = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        initialOf(name),
        style: theme.textTheme.displayLarge?.copyWith(color: colors.muted),
      ),
    );
    final drawn = icon;
    final fallback = collage.isNotEmpty
        ? ProductImageCollage(
            key: const Key('eat_image_tile_collage'),
            imageUrls: collage,
          )
        // One plain area up to the top edge.
        : ColoredBox(
            key: fallbackKey,
            color: colors.tile,
            child: Padding(
              padding: EdgeInsets.only(top: clearance, bottom: AppSpacing.xs),
              child: Center(
                child: drawn == null
                    ? letter
                    : AppItemPicture(
                        name: name,
                        icon: drawn,
                        framed: false,
                        placeholder: letter,
                      ),
              ),
            ),
          );
    // The icons of the status bar stay readable over a photo.
    final hasPhoto =
        collage.isNotEmpty ||
        imageBytes != null ||
        normalizeProductImageUrl(imageUrl) != null;
    return ClipRRect(
      key: pictureKey,
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(AppRadius.xl),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          EatSheetHeroImage(
            imageUrl: imageUrl,
            imageBytes: imageBytes,
            decodeSize: size,
            fallback: fallback,
          ),
          if (hasPhoto)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.paddingOf(context).top,
              child: ColoredBox(
                color: colors.paper.withValues(
                  alpha: AppFoodLabel.cornerScrimAlpha,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
