import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_item_icon_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_image_tile.dart';

/// Head of the eat page: a tilted image tile, the brand, the name and a
/// short caption.
class EatPageHeader extends StatelessWidget {
  /// Creates the header.
  const new({
    required this.title,
    this.brand,
    this.caption,
    this.imageUrl,
    this.imageBytes,
    this.collageImageUrls = const <String?>[],
    this.imageKey,
    this.fallbackKey,
    this.heroTag,
    this.fallbackLetter,
    this.icon,
    this.canChangeIcon = false,
    super.key,
  });

  /// Whether a tap on a picture without a photo opens "Icon ändern" for
  /// [title].
  final bool canChangeIcon;

  /// Food name.
  final String title;

  /// Brand, shown small above the name.
  final String? brand;

  /// Line under the name, such as the stock.
  final String? caption;

  /// Image address.
  final String? imageUrl;

  /// Local image.
  final Uint8List? imageBytes;

  /// Product images of several foods, shown without an own image.
  final List<String?> collageImageUrls;

  /// Key of the image tile.
  final Key? imageKey;

  /// Key of the placeholder icon shown without an image.
  final Key? fallbackKey;

  /// Hero tag of the image tile, so an image from the page below flies
  /// into it. No hero without a tag.
  final Object? heroTag;

  /// Letter shown without an image instead of the fallback icon; the Vorrat
  /// rows show the same letter, so a hero flight does not switch it.
  final String? fallbackLetter;

  /// Name of the drawn icon, shown in place of the letter; the Vorrat rows
  /// show the same one.
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final brandText = brand?.trim();
    final captionText = caption;
    final tile = EatImageTile(
      key: imageKey,
      imageUrl: imageUrl,
      imageBytes: imageBytes,
      collageImageUrls: collageImageUrls,
      fallbackKey: fallbackKey,
      fallbackLetter: fallbackLetter,
      icon: icon,
    );
    var picture = switch (heroTag) {
      final tag? => Hero(tag: tag, child: tile),
      null => tile,
    };
    if (canChangeIcon && imageBytes == null) {
      picture = AppItemIconButton(
        name: title,
        icon: icon,
        imageUrl: imageUrl,
        child: picture,
      );
    }

    return Row(
      spacing: AppSpacing.xl,
      children: [
        picture,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              if (brandText != null && brandText.isNotEmpty)
                Text(
                  brandText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(color: colors.muted),
                ),
              Text(
                keepNumbersWithUnits(title),
                style: textTheme.displaySmall?.copyWith(
                  color: colors.ink,
                  height: 1,
                ),
              ),
              if (captionText != null)
                Text(
                  captionText,
                  style: textTheme.bodySmall?.copyWith(color: colors.muted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
