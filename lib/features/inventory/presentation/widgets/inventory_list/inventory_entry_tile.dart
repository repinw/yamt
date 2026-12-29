import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/graphit_stock_bar.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_kcal_comparison.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_texts.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Small Vorrat tile for the quick overview grid: picture over its kcal,
/// name, amount left
/// and the stock bar, with the part open plans take in the plan color.
class InventoryEntryTile extends StatelessWidget {
  /// Creates the tile for [entry].
  const new({
    required this.entry,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.planned = 0,
    this.icon,
    super.key,
  });

  /// The food or meal.
  final InventoryListEntry entry;

  /// Opens the entry, or toggles it in selection mode.
  final VoidCallback? onTap;

  /// Starts the selection.
  final VoidCallback? onLongPress;

  /// Whether this entry is selected.
  final bool isSelected;

  /// What open plans take: stock of a food in its stored unit, or
  /// portions of a meal.
  final num planned;

  /// Name of the drawn icon of the entry, see [InventoryEntryPicture.icon].
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final texts = InventoryEntryTexts.of(entry, l10n);
    final comparison = inventoryKcalComparison(l10n, entry);
    final amountColor = entry.isLow ? colors.low : colors.ink;
    final radius = BorderRadius.circular(AppRadius.lg);

    return Material(
      color: isSelected ? colors.tile : colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: isSelected
            ? BorderSide(color: colors.ink, width: AppGraphit.stockBarGap)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: AppInkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xxs),
                // Large text on a narrow tile shrinks to the tile.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: AppKcalPicture(
                    picture: InventoryEntryPicture(entry: entry, icon: icon),
                    width: math.max(
                      AppGraphit.stockTilePicture,
                      kcalComparisonWidth(context, [comparison]),
                    ),
                    pictureHeight:
                        AppGraphit.stockTilePicture - AppFoodLabel.rowKcalBar,
                    barHeight: AppFoodLabel.rowKcalBar,
                    radius: AppFoodLabel.rowPictureRadius,
                    kcal: comparison.kcal,
                    reference: comparison.reference,
                  ),
                ),
              ),
              Text(
                entry.name,
                style: textTheme.labelLarge?.copyWith(
                  color: colors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                keepTogether(
                  l10n.inventoryEatSheetAmountWithUnit(
                    texts.amount,
                    texts.unit,
                  ),
                ),
                style: context
                    .graphitNumberOn(textTheme.labelLarge)
                    ?.copyWith(color: amountColor),
              ),
              GraphitStockBar(
                share: entry.remainingShare,
                segments: entry.segments,
                isLow: entry.isLow,
                plannedShare: entry.shareOf(planned),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
