import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_summary.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_save_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The strip at the bottom that shows the collection (K24): the count, the
/// food collected last, and the save button. A tap on the left part opens the
/// list (K25). Compact, it is one line without the food and the kcal (S72).
class ProductSearchCollectionBar extends StatelessWidget {
  /// Creates the bar of [foods], which holds at least one.
  const new({
    required this.foods,
    required this.latest,
    required this.isDiary,
    required this.onOpenList,
    required this.onSave,
    required this.isCompact,
    this.plans = false,
    super.key,
  });

  /// Key of the left part, which opens the list.
  static const openListKey = Key('product_search_collection_open_list');

  /// Key of the save button.
  static const saveKey = Key('product_search_collection_save');

  /// The collected foods.
  final List<CollectedFood> foods;

  /// The food collected last, which the bar names.
  final CollectedFood latest;

  /// Whether they go into the diary, not into the Vorrat.
  final bool isDiary;

  /// Opens the list.
  final VoidCallback onOpenList;

  /// Saves everything; null while it cannot be saved.
  final VoidCallback? onSave;

  /// Whether the page has too little room for the food collected last.
  final bool isCompact;

  /// Whether saving plans the foods, as for a later day (K53).
  final bool plans;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >
        AppProductSearch.largeTextScale;
    final (name, amount, below) = _lines(l10n);
    final summary = ProductSearchCollectionSummary(
      key: openListKey,
      count: foods.length,
      name: name,
      amount: amount,
      below: below,
      isCompact: isCompact,
      onPressed: onOpenList,
    );
    final label = !isDiary
        ? l10n.productSearchSaveStock
        : plans
        ? l10n.eatPagePlanAction
        : l10n.productSearchSaveDiary;
    final save = ProductSearchSaveButton(
      key: saveKey,
      label: label,
      onPressed: onSave,
    );
    return Material(
      color: colors.tile,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        // Low, so hits keep room above the keyboard (K58).
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.tight,
        ),
        child: isCompact
            ? Row(
                spacing: AppSpacing.xs,
                children: [
                  summary,
                  Expanded(child: save),
                ],
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  // The amount stays whole: large text, or no room for it
                  // beside the button, puts the button below.
                  final isStacked =
                      isLargeText ||
                      !_fitsBeside(
                        context,
                        width: constraints.maxWidth,
                        label: label,
                        // The least the lines can say: a name cut to its
                        // first letter, and the whole amount.
                        summaryWidth: ProductSearchCollectionSummary.widthOf(
                          context,
                          name: '${name.characters.take(1)}…',
                          amount: amount,
                          wholeBelow: isDiary ? '' : below,
                        ),
                      );
                  return isStacked
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.xs,
                          children: [summary, save],
                        )
                      : Row(
                          spacing: AppSpacing.xs,
                          children: [
                            Expanded(child: summary),
                            save,
                          ],
                        );
                },
              ),
      ),
    );
  }

  /// The food collected last and its amount, and below them the kcal of all
  /// in the diary. The Vorrat says the amount below the name instead.
  (String, String, String) _lines(AppLocalizations l10n) {
    // In the diary a food in pieces names the pieces alone (K24).
    final amount = switch (latest.eatenPieces) {
      final pieces? when isDiary => productSearchAmountText(
        l10n,
        pieces.toDouble(),
        InventoryAmountUnit.piece,
      ),
      _ => productSearchBarAmountText(l10n, latest.amount),
    };
    if (!isDiary) return (latest.name, '', amount);
    final sum = collectedSum(foods, (food) => food.kcal);
    final kcal = sum == null ? null : productSearchKcalNumber(l10n, sum);
    return (
      latest.barName,
      amount,
      kcal == null
          ? ''
          : foods.length == 1
          ? l10n.productSearchKcal(kcal)
          : l10n.productSearchBarTotal(kcal),
    );
  }

  /// Whether a summary of [summaryWidth] fits beside the button [label] in
  /// [width].
  bool _fitsBeside(
    BuildContext context, {
    required double width,
    required String label,
    required double summaryWidth,
  }) {
    final button = math.max(
      AppSizes.minTapTarget,
      measureTextWidth(context, label, Theme.of(context).textTheme.labelLarge) +
          AppSpacing.md * 2,
    );
    return summaryWidth <= width - button - AppSpacing.xs;
  }
}
