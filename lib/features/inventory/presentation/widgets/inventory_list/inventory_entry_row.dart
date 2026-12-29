import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/graphit_stock_bar.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_kcal_comparison.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_info_line.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_texts.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Flat Vorrat row: picture over its kcal per 100 g or per portion, name,
/// amount left, info line and a stock
/// bar with one segment per pack or portion. A rule separates the rows.
class InventoryEntryRow extends StatelessWidget {
  /// Creates the row for [entry].
  const new({
    required this.entry,
    required this.pictureWidth,
    this.onTap,
    this.onLongPress,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.planned = 0,
    this.missing = 0,
    this.status,
    this.icon,
    super.key,
  });

  /// The food or meal.
  final InventoryListEntry entry;

  /// Width of the picture, one for the whole list ([kcalComparisonWidth]).
  final double pictureWidth;

  /// Opens the entry, or toggles it in selection mode.
  final VoidCallback? onTap;

  /// Starts the selection.
  final VoidCallback? onLongPress;

  /// Whether the list selects foods.
  final bool isSelectionMode;

  /// Whether this entry is selected.
  final bool isSelected;

  /// What open plans take: stock of a food in its stored unit, or
  /// portions of a meal.
  final num planned;

  /// Stock of the food that its open plans lack, in its stored unit.
  final int missing;

  /// A plain word in place of the full amount, such as "für Pfannkuchen
  /// verplant"; `null` for the amount texts.
  final String? status;

  /// Name of the drawn icon of the entry, see [InventoryEntryPicture.icon].
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final texts = InventoryEntryTexts.of(
      entry,
      l10n,
      planned: planned,
      missing: missing,
    );
    final amountColor = entry.isLow ? colors.low : colors.ink;
    final small = textTheme.labelSmall?.copyWith(color: colors.muted);

    final comparison = inventoryKcalComparison(l10n, entry);
    final selecting = isSelectionMode && entry is InventoryFoodEntry;

    return Semantics(
      selected: selecting ? isSelected : null,
      child: AppInkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.rule)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppGraphit.stockRowMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AppKcalPicture(
                        picture: InventoryEntryPicture(
                          entry: entry,
                          icon: icon,
                        ),
                        width: pictureWidth,
                        pictureHeight: AppFoodLabel.rowPicture,
                        barHeight: AppFoodLabel.rowKcalBar,
                        radius: AppFoodLabel.rowPictureRadius,
                        kcal: comparison.kcal,
                        reference: comparison.reference,
                      ),
                      if (selecting)
                        Positioned(
                          right: -AppSpacing.xxs,
                          top: -AppSpacing.xxs,
                          child: _SelectMark(
                            key: ValueKey(
                              'inventory_entry_select_indicator_'
                              '${entry.id}',
                            ),
                            isSelected: isSelected,
                          ),
                        ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.xxs,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          spacing: AppSpacing.xs,
                          children: [
                            Expanded(
                              child: Text(
                                entry.name,
                                style: textTheme.titleMedium?.copyWith(
                                  color: colors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: texts.amount,
                                    style: context
                                        .graphitNumberOn(textTheme.titleMedium)
                                        ?.copyWith(color: amountColor),
                                  ),
                                  const TextSpan(text: noBreakSpace),
                                  TextSpan(
                                    text: texts.unit,
                                    style: small?.copyWith(color: amountColor),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        InventoryEntryInfoLine(
                          info: texts.info,
                          infoStyle: texts.infoIsWarning
                              ? small?.copyWith(color: colors.low)
                              : small,
                          ofFull: status ?? texts.ofFull,
                          ofFullStyle: status == null && texts.ofFullIsWarning
                              ? small?.copyWith(color: colors.low)
                              : small,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xxs),
                          child: GraphitStockBar(
                            share: entry.remainingShare,
                            segments: entry.segments,
                            isLow: entry.isLow,
                            plannedShare: entry.shareOf(planned),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small round mark at the top right of the picture, off its kcal: an empty
/// circle, or a
/// check mark on the accent fill when the food is selected.
class _SelectMark extends StatelessWidget {
  const new({required this.isSelected, super.key});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isSelected ? colors.primary : colors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? colors.surface : colors.outline,
          width: isSelected ? AppSizes.badgeBorderWidth : AppSizes.hairline,
        ),
      ),
      child: SizedBox.square(
        dimension: AppGraphit.pictureSelectMark,
        child: isSelected
            ? Icon(
                Icons.check_rounded,
                size: AppGraphit.pictureBadgeIcon,
                color: colors.onPrimary,
              )
            : null,
      ),
    );
  }
}
