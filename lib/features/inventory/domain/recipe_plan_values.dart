import 'package:collection/collection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// What one portion of a recipe plan counts, whether it is a guess that
/// shows "≈", and which of its values are only minimums.
typedef RecipePlanValues = ({
  NutritionFacts facts,
  bool estimated,
  Set<Nutrient> atLeast,
});

/// What a plan of the version [versionId] of [recipe] counts, `null` for the
/// original: its own last cooking in [lastCooks], else the estimate that
/// fits the lines of that version; `null` without kcal. No Vorrat food counts
/// before the recipe was cooked. [cooked] is the recipe as that version cooks
/// it; without it a version has no estimate, since [recipe] holds the lines
/// of the original.
RecipePlanValues? recipePlanValues(
  PreparedMeal recipe,
  String? versionId,
  List<RecipeLastCook> lastCooks, {
  PreparedMeal? cooked,
}) {
  final own = lastCooks.firstWhereOrNull(
    (last) => last.isOf(recipe.id, versionId),
  );
  if (own != null) {
    final facts = own.perPortion;
    return facts.kcal == null
        ? null
        : (
            facts: facts,
            estimated: own.isEstimated,
            atLeast: own.atLeast ?? const {},
          );
  }
  final lines = cooked ?? (versionId == null ? recipe : null);
  final estimate = lines?.recipeEstimate;
  if (estimate == null ||
      !estimate.isFor(lines!.recipeIngredients, lines.totalPortions)) {
    return null;
  }
  return (
    facts: NutritionFacts(
      kcal: estimate.kcal,
      protein: estimate.protein,
      carbs: estimate.carbs,
      fat: estimate.fat,
    ),
    estimated: true,
    atLeast: const {},
  );
}

/// [recipe] as its Fassung [versionId] of [versions] cooks it; `null` for a
/// Fassung that is not there, as a removed one, and for the Original.
PreparedMeal? recipeOfVersion(
  PreparedMeal recipe,
  String? versionId,
  List<RecipeVersion> versions,
) => versions
    .firstWhereOrNull(
      (version) => version.id == versionId && version.recipeId == recipe.id,
    )
    ?.applyTo(recipe);

/// A new plan of one portion of [recipe] for [mealType] at [loggedAt].
CalorieEntry newRecipePlan({
  required String id,
  required PreparedMeal recipe,
  required String? versionId,
  required RecipePlanValues values,
  required MealType mealType,
  required DateTime loggedAt,
  required DateTime now,
}) => recipePlanCounting(
  CalorieEntry(
    id: id,
    userId: '',
    name: recipe.name,
    imageUrl: recipe.imageUrl,
    imageAssetId: recipe.imageAssetId,
    mealType: mealType,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 0,
    per100Protein: 0,
    per100Carbs: 0,
    per100Fat: 0,
    totalKcal: 0,
    totalProtein: 0,
    totalCarbs: 0,
    totalFat: 0,
    loggedAt: loggedAt,
    createdAt: now,
    updatedAt: now,
    bundleSourceTemplateId: recipe.id,
    bundleSourceVersionId: versionId,
    isQuickEntry: false,
  ),
  values.facts,
  estimated: values.estimated,
  atLeast: values.atLeast,
  totalPortions: recipe.totalPortions,
);

/// [plan] counting [portions] portions with [facts] each. A recipe plan
/// counts as 100 g, so its values per 100 are its totals, and it lists no
/// foods. Fat, carbs or protein that no food gives count as 0; other
/// unknown nutrients stay empty. [atLeast] names the values of [facts] that
/// are only minimums.
CalorieEntry recipePlanCounting(
  CalorieEntry plan,
  NutritionFacts facts, {
  required bool estimated,
  num portions = 1,
  int? totalPortions,
  Set<Nutrient> atLeast = const {},
}) {
  final total = facts.scaled(portions.toDouble());
  final kcal = total.kcal ?? 0;
  final protein = total.protein ?? 0;
  final carbs = total.carbs ?? 0;
  final fat = total.fat ?? 0;
  final details = CalorieNutrientDetails(
    per100SaturatedFat: total.saturatedFat,
    per100PolyunsaturatedFat: total.polyunsaturatedFat,
    per100Sugar: total.sugar,
    per100Fiber: total.fiber,
    per100Salt: total.salt,
    atLeast: atLeast,
  );
  return plan.copyWith(
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: kcal,
    per100Protein: protein,
    per100Carbs: carbs,
    per100Fat: fat,
    totalKcal: kcal,
    totalProtein: protein,
    totalCarbs: carbs,
    totalFat: fat,
    nutrientDetails: details.hasAnyValue ? details : null,
    bundleConsumedPortions: portions,
    bundleTotalPortions: totalPortions ?? plan.bundleTotalPortions,
    bundleComponents: const [],
    nutritionPending: false,
    nutritionEstimated: estimated,
  );
}
