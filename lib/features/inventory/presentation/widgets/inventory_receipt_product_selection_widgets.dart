import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The nutrition of a selected or suggested product in one line, with the
/// package weight before it. Shows the macro line when kcal, protein, carbs
/// and fat are all known, and kcal alone when only they are known.
class InventoryReceiptNutritionChips extends StatelessWidget {
  /// The inventory receipt nutrition chips.
  const new({required this.nutrition, super.key, this.leadingLabel});

  /// The nutrition.
  final GlobalFoodNutrition nutrition;

  /// The leading label.
  final String? leadingLabel;

  @override
  Widget build(BuildContext context) {
    final label = leadingLabel?.trim();
    final kcal = nutrition.per100Kcal;
    final protein = nutrition.per100Protein;
    final carbs = nutrition.per100Carbs;
    final fat = nutrition.per100Fat;
    final hasLabel = label != null && label.isNotEmpty;
    final hasMacros =
        kcal != null && protein != null && carbs != null && fat != null;

    if (!hasLabel && kcal == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (hasLabel)
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        if (hasMacros)
          AppMacroLine(kcal: kcal, protein: protein, carbs: carbs, fat: fat)
        else if (kcal != null)
          Text(
            AppLocalizations.of(context)!.commonKcalValue(kcal.round()),
            style: context.graphitNumberStyle,
          ),
      ],
    );
  }
}

/// Thumbnail that only shows the image already present on the selected product.
class InventoryReceiptSelectionThumbnail extends StatelessWidget {
  /// The inventory receipt selection thumbnail.
  const new({
    required this.imageUrl,
    super.key,
    this.name,
    this.drawnIcon,
    this.icon = Icons.inventory_2_rounded,
    this.backgroundColor,
    this.foregroundColor,
    this.dimension = 28,
  });

  /// The image url.
  final String? imageUrl;

  /// With a name, a product without an image, or whose image fails to load,
  /// shows [drawnIcon], else the initial of the name, in place of [icon].
  final String? name;

  /// Name of the drawn icon of the product.
  final String? drawnIcon;

  /// The icon.
  final IconData icon;

  /// The background color.
  final Color? backgroundColor;

  /// The foreground color.
  final Color? foregroundColor;

  /// The dimension.
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final normalizedImageUrl = normalizeProductImageUrl(imageUrl);
    final hasImage =
        normalizedImageUrl != null && normalizedImageUrl.isNotEmpty;
    final effectiveBackground =
        backgroundColor ?? colors.surfaceContainerHighest;
    final effectiveForeground = foregroundColor ?? colors.onSurfaceVariant;

    final name = this.name;
    if (!hasImage && name != null) {
      return SizedBox.square(
        dimension: dimension,
        child: AppItemPicture(name: name, icon: drawnIcon),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox.square(
        dimension: dimension,
        child: hasImage
            ? AppCachedNetworkImage(
                imageUrl: normalizedImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stackTrace) {
                  if (name != null) {
                    return AppItemPicture(name: name, icon: drawnIcon);
                  }
                  return ColoredBox(
                    color: effectiveBackground,
                    child: Icon(
                      icon,
                      size: dimension * 0.5,
                      color: effectiveForeground,
                    ),
                  );
                },
              )
            : ColoredBox(
                color: effectiveBackground,
                child: Icon(
                  icon,
                  size: dimension * 0.5,
                  color: effectiveForeground,
                ),
              ),
      ),
    );
  }
}
