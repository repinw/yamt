import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The comparison bar of a Vorrat [entry]: the kcal of a food per 100 g or
/// 100 ml, those of a meal per portion or piece.
AppKcalComparison inventoryKcalComparison(
  AppLocalizations l10n,
  InventoryListEntry entry,
) => switch (entry) {
  InventoryFoodEntry(:final item) => inventoryItemKcalComparison(l10n, item),
  InventoryMealEntry(:final meal) => preparedMealKcalComparison(l10n, meal),
};

/// The comparison bar of the food [item]. What the Vorrat holds in ml counts
/// per 100 ml.
AppKcalComparison inventoryItemKcalComparison(
  AppLocalizations l10n,
  InventoryItem item,
) => (
  kcal: switch (item.nutrition?.per100Kcal) {
    final kcal? => appKcalText(l10n, kcal, estimated: item.aiEstimated),
    null => null,
  },
  reference: item.amountUnit == InventoryAmountUnit.milliliter
      ? l10n.commonPer100ml
      : l10n.commonPer100g,
);

/// The comparison bar of the cooked [meal]. In the pot its portions are not
/// set yet, and with an open recipe row its nutrition is not known, so it has
/// no kcal then.
AppKcalComparison preparedMealKcalComparison(
  AppLocalizations l10n,
  PreparedMeal meal,
) {
  // Nothing counted of foods that lack values is not a known 0.
  final isUnknown =
      meal.isInPot ||
      meal.totalPortions <= 0 ||
      meal.hasPendingRecipeIngredients ||
      (meal.totalKcal == 0 &&
          meal.components.any((food) => food.hasIncompleteNutrition));
  return (
    kcal: isUnknown
        ? null
        : appKcalText(
            l10n,
            meal.totalKcal / meal.totalPortions,
            estimated: meal.components.any(
              (food) => food.sourceItemSnapshot.aiEstimated,
            ),
          ),
    reference: meal.isServedInPieces
        ? l10n.commonPerPiece
        : l10n.commonPerPortion,
  );
}

/// The one picture width of a list with the bars [comparisons].
double kcalComparisonWidth(
  BuildContext context,
  Iterable<AppKcalComparison> comparisons,
) => AppKcalPicture.widthFor(context, [
  for (final bar in comparisons) ?bar.kcal,
], barHeight: AppFoodLabel.rowKcalBar);
