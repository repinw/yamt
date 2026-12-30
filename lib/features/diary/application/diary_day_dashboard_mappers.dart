import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/diary/application/diary_nutrition_bars_data.dart';
import 'package:yamt/features/diary/domain/diary_macro_targets.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/domain/diary_plans_without_meal.dart';

/// Builds diary meal sections from calorie entries and plans. The meal
/// totals add the plans only when [countsPlans]. A plan without a meal is in
/// none of them.
List<DiaryMealSection> buildDiaryDashboardMealSections(
  List<CalorieEntry> entries, {
  required List<CalorieEntry> plannedEntries,
  required bool countsPlans,
}) {
  List<DiaryMealEntry> rowsOf(Iterable<CalorieEntry> source, MealType type) =>
      List<DiaryMealEntry>.unmodifiable(
        source.where((entry) => entry.mealOrNone == type).map(_mealEntryFrom),
      );

  return MealType.sectionOrder
      .map((mealType) {
        final rows = rowsOf(entries, mealType);
        final plans = rowsOf(plannedEntries, mealType);
        return DiaryMealSection(
          mealType: mealType,
          entries: rows,
          plannedEntries: plans,
          countsPlans: countsPlans,
          totalKcal: [
            ...rows,
            if (countsPlans) ...plans,
          ].fold(0, (sum, entry) => sum + entry.totalKcal),
        );
      })
      .toList(growable: false);
}

/// The plans of [plannedEntries] that belong to no meal yet.
DiaryPlansWithoutMeal buildDiaryPlansWithoutMeal(
  List<CalorieEntry> plannedEntries,
) => DiaryPlansWithoutMeal(
  List<DiaryMealEntry>.unmodifiable(
    plannedEntries.where((plan) => plan.isWithoutMeal).map(_mealEntryFrom),
  ),
);

/// Builds diary nutrition bars from calorie entries.
DiaryNutritionBarsData buildDiaryDashboardNutritionBars(
  List<CalorieEntry> entries,
  double goalKcal, {
  DiaryMacroTargets? macroTargets,
}) {
  var carbs = 0.0;
  var protein = 0.0;
  var fat = 0.0;
  for (final entry in entries) {
    carbs += entry.totalCarbs;
    protein += entry.totalProtein;
    fat += entry.totalFat;
  }

  return DiaryNutritionBarsData(
    carbs: carbs,
    protein: protein,
    fat: fat,
    goals: macroTargets ?? DiaryMacroTargets.fromGoalKcal(goalKcal),
  );
}

/// [day] with [plannedEntries] added, for a day whose plans count.
CalorieWeekDayOverview addDiaryPlansToDay(
  CalorieWeekDayOverview day,
  List<CalorieEntry> plannedEntries,
) => plannedEntries.isEmpty
    ? day
    : CalorieWeekDayOverview(
        date: day.date,
        totalKcal: plannedEntries.fold(
          day.totalKcal,
          (sum, entry) => sum + entry.totalKcal,
        ),
        goalKcal: day.goalKcal,
        baseGoalKcal: day.baseGoalKcal,
        // A reminder without kcal tracks nothing yet.
        entryCount:
            day.entryCount +
            plannedEntries.where((entry) => !entry.nutritionPending).length,
        isPauseDay: day.isPauseDay,
      );

DiaryMealEntry _mealEntryFrom(CalorieEntry entry) {
  // A quick entry counts as 100 g of itself; the row shows no amount for it.
  final hasAmount = !entry.isQuickEntry;
  final recipeRow = _recipeRowOf(entry);
  return DiaryMealEntry(
    id: entry.id,
    mealType: entry.mealType,
    name: entry.name,
    imageUrl: entry.imageUrl,
    imageAssetId: entry.imageAssetId,
    icon: entry.icon,
    totalKcal: entry.totalKcal,
    totalProtein: entry.totalProtein,
    totalCarbs: entry.totalCarbs,
    totalFat: entry.totalFat,
    consumedAmount: hasAmount ? entry.consumedAmount : null,
    consumedUnit: hasAmount ? entry.consumedUnit : null,
    bundleConsumedPortions: entry.bundleConsumedPortions,
    bundleTotalPortions: entry.bundleTotalPortions,
    combinedFoods: entry.isCombined ? entry.bundleComponents : null,
    portionAmount: hasAmount ? entry.portionAmount : null,
    portionLabel: hasAmount ? entry.portionLabel : null,
    nutritionPending: entry.nutritionPending,
    nutritionEstimated: entry.nutritionEstimated,
    recipeRow: recipeRow,
    recipe: recipeRow == null
        ? null
        : (
            recipeId: entry.bundleSourceTemplateId!,
            versionId: entry.bundleSourceVersionId,
          ),
  );
}

// A recipe plan lists no foods; a Vorlage does.
DiaryRecipeRow? _recipeRowOf(CalorieEntry entry) {
  if (entry.bundleSourceTemplateId == null ||
      entry.bundleComponents.isNotEmpty) {
    return null;
  }
  if (entry.isRecipePlanLinked) return DiaryRecipeRow.cooked;
  return entry.nutritionEstimated
      ? DiaryRecipeRow.estimated
      : DiaryRecipeRow.plain;
}
