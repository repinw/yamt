import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_item_icon_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_image_tile.dart';

/// Head of a page about one stored food that eats nothing, such as its
/// amount page: a tilted image tile, the brand, the name and a short caption.
class EatSideHeader extends StatelessWidget {
  /// Creates the header.
  const new({
    required this.title,
    this.brand,
    this.caption,
    this.imageUrl,
    this.heroTag,
    this.fallbackLetter,
    this.icon,
    this.canChangeIcon = false,
    super.key,
  });

  /// Food name.
  final String title;

  /// Brand, shown small above the name.
  final String? brand;

  /// Line under the name, such as the stock.
  final String? caption;

  /// Image address.
  final String? imageUrl;

  /// Hero tag of the image tile, so an image from the page below flies
  /// into it. No hero without a tag.
  final Object? heroTag;

  /// Letter shown without an image instead of the fallback icon; the Vorrat
  /// rows show the same letter, so a hero flight does not switch it.
  final String? fallbackLetter;

  /// Name of the drawn icon, shown in place of the letter; the Vorrat rows
  /// show the same one.
  final String? icon;

  /// Whether a tap on a picture without a photo opens "Icon ändern" for
  /// [title].
  final bool canChangeIcon;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final brandText = brand?.trim();
    Widget picture = EatImageTile(
      imageUrl: imageUrl,
      fallbackLetter: fallbackLetter,
      icon: icon,
    );
    if (heroTag case final tag?) picture = Hero(tag: tag, child: picture);
    if (canChangeIcon) {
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
              if (caption case final text?)
                Text(
                  text,
                  style: textTheme.bodySmall?.copyWith(color: colors.muted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
