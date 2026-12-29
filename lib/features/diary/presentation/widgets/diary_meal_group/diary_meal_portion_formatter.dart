import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/consumed_amount_l10n.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Formats the portion or bundle amount string for a diary meal entry.
String? formatDiaryMealPortionLabel(
  BuildContext context,
  DiaryMealEntry entry,
) {
  final l10n = AppLocalizations.of(context)!;
  // A several-food entry has no amount: its count stands on the image.
  if (entry.combinedFoods != null) {
    return null;
  }
  if (entry.isPreparedMeal) {
    return formatMealPortions(
      l10n,
      entry.bundleConsumedPortions ?? 0,
      entry.bundleTotalPortions!,
    );
  }
  return formatConsumedAmount(
    l10n,
    amount: entry.consumedAmount,
    unit: entry.consumedUnit,
    portionAmount: entry.portionAmount,
    portionLabel: entry.portionLabel,
    hasValues:
        entry.totalKcal != 0 ||
        entry.totalProtein != 0 ||
        entry.totalCarbs != 0 ||
        entry.totalFat != 0,
  );
}

/// The amount of a recipe plan in portions ("1 Portion"). For a meal plan,
/// the amount as the meal is now: a share of the pot while it is in the pot
/// ("½ Topf"), else its portions of the cooked meal. Null without the meal,
/// so the row keeps the stored amount.
String? diaryPlanPortionText(
  AppLocalizations l10n,
  CalorieEntry plan,
  PreparedMeal? meal,
) {
  final format = NumberFormat.decimalPattern(l10n.localeName)
    ..maximumFractionDigits = 2;
  if (plan.bundleSourceTemplateId != null && plan.bundleComponents.isEmpty) {
    final portions = plan.bundleConsumedPortions ?? 1;
    return l10n.inventoryEatSheetPortionsHeader(
      portions,
      formatQuickChipAmount(portions, format.format),
    );
  }
  if (meal == null || plan.bundleSourcePreparedMealId != meal.id) {
    return null;
  }
  final share = preparedMealPlanShare(plan, meal);
  final amount = formatQuickChipAmount(share, format.format);
  return meal.isInPot
      ? l10n.inventoryEatSheetAmountWithUnit(amount, l10n.eatPagePotUnit)
      : l10n.caloriesBundlePortions(amount, meal.totalPortions);
}
