import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/calories/domain/planned_recipe_cooking.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_values.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// The recipe plans of [plans] that have to change so that each follows what
/// was cooked, as they are then. [meals] are the meals of the Vorrat,
/// [templates] the saved recipes, [versions] their Fassungen, [lastCooks] the
/// last cooking of each recipe version.
///
/// A plan stays linked to its cooking while portions of it are left. From
/// today on, an unlinked plan takes a free portion of the newest cooking that
/// fits it, the earliest plan first: a cooking after the plan was made of any
/// version, an earlier one only of the plan's version. A linked plan counts
/// its cooking, any other one what [recipePlanValues] gives. Past plans that
/// are not linked stay as they are.
List<CalorieEntry> relinkRecipePlans({
  required List<CalorieEntry> plans,
  required List<RecipeLastCook> lastCooks,
  required List<PreparedMeal> meals,
  required List<PreparedMeal> templates,
  required List<RecipeVersion> versions,
  required DateTime today,
}) {
  final recipes = {for (final template in templates) template.id: template};
  final portions = _Portions(
    {for (final meal in meals) meal.id: meal},
    // Whether each cooking still on record holds a guess, by its meals.
    {
      for (final cook in lastCooks)
        for (final meal in cook.meals) meal.mealId: cook.isEstimated,
    },
  );
  final ordered = plans
      .where((plan) => _isRecipePlan(plan, recipes))
      .sorted(_byDay);
  // Kept links take their portions before new ones are given out.
  final kept = {
    for (final plan in ordered)
      if (portions.keep(plan)) plan.id: portions.refreshed(plan),
  };
  const same = DeepCollectionEquality();
  return [
    for (final plan in ordered)
      if (_next(
            plan,
            kept: kept[plan.id],
            portions: portions,
            recipe: recipes[plan.bundleSourceTemplateId],
            versions: versions,
            lastCooks: lastCooks,
            today: dateOnly(today),
          )
          case final next when !same.equals(next.toJson(), plan.toJson()))
        next,
  ];
}

CalorieEntry _next(
  CalorieEntry plan, {
  required CalorieEntry? kept,
  required _Portions portions,
  required PreparedMeal? recipe,
  required List<RecipeVersion> versions,
  required List<RecipeLastCook> lastCooks,
  required DateTime today,
}) {
  if (kept != null) return kept;
  final unlinked = plan.copyWith(
    bundleSourcePreparedMealId: null,
    recipeCooking: null,
  );
  final upcoming = !dateOnly(plan.loggedAt).isBefore(today);
  if (upcoming) {
    if (portions.link(unlinked, lastCooks) case final linked?) return linked;
  } else if (!plan.isRecipePlanLinked) {
    return plan;
  }
  final versionId = plan.bundleSourceVersionId;
  // The recipe as the plan cooks it; `null` for a Fassung that is not there.
  final cooked = recipe == null || versionId == null
      ? recipe
      : recipeOfVersion(recipe, versionId, versions);
  final values = recipe == null
      ? null
      : recipePlanValues(recipe, versionId, lastCooks, cooked: cooked);
  // The estimate of the recipe never replaces values that are no guess, such
  // as those of a cooking whose record is gone.
  final keepsValues =
      values == null ||
      (values.estimated &&
          !lastCooks.any((cook) => cook.isOf(recipe!.id, versionId)) &&
          !plan.isRecipePlanLinked &&
          !plan.nutritionPending &&
          !plan.nutritionEstimated);
  if (keepsValues) return unlinked;
  return recipePlanCounting(
    unlinked,
    values.facts,
    estimated: values.estimated,
    atLeast: values.atLeast,
    portions: plan.bundleConsumedPortions ?? 1,
    // A Fassung that is not there leaves the portions the plan holds.
    totalPortions: cooked?.totalPortions,
  );
}

/// Whether [plan] plans a recipe, not a Vorlage: a saved one with lines, or a
/// removed one whose plan lists no foods.
bool _isRecipePlan(CalorieEntry plan, Map<String, PreparedMeal> recipes) {
  final id = plan.bundleSourceTemplateId;
  if (id == null) return false;
  final recipe = recipes[id];
  return recipe == null
      ? plan.bundleComponents.isEmpty
      : recipe.recipeIngredients.isNotEmpty;
}

int _byDay(CalorieEntry a, CalorieEntry b) {
  // The plans without a meal go last: a meal is a surer wish.
  int meal(CalorieEntry plan) => plan.isWithoutMeal
      ? MealType.sectionOrder.length
      : MealType.sectionOrder.indexOf(plan.mealType);
  final byDay = dateOnly(a.loggedAt).compareTo(dateOnly(b.loggedAt));
  if (byDay != 0) return byDay;
  final byMeal = meal(a).compareTo(meal(b));
  if (byMeal != 0) return byMeal;
  final byAge = a.createdAt.compareTo(b.createdAt);
  return byAge != 0 ? byAge : a.id.compareTo(b.id);
}

/// The portions of the cooked meals that plans hold.
class _Portions {
  new(this.meals, this.estimated);

  final Map<String, PreparedMeal> meals;

  /// Whether the values of a meal hold a guess, by meal id; a meal without a
  /// record of its cooking is missing.
  final Map<String, bool> estimated;

  /// Held portions by meal id or cooking id.
  final _held = <String, num>{};

  /// Whether the linked [plan] keeps its link; its portions are held then.
  bool keep(CalorieEntry plan) {
    final mealId = plan.bundleSourcePreparedMealId;
    final cooking = plan.recipeCooking;
    final key = mealId ?? cooking?.cookingId;
    if (key == null) return false;
    final meal = meals[mealId];
    // A meal with a reopened row has no known values, so its link ends.
    final left = mealId == null
        ? _cookingLeft(cooking!)
        : meal == null || meal.hasPendingRecipeIngredients
        ? 0
        : meal.remainingPortions;
    return _take(key, plan.bundleConsumedPortions ?? 1, left);
  }

  /// The kept [plan] with the values of its meal as it is now. A meal that
  /// was shared anew counts one portion of the new sharing.
  CalorieEntry refreshed(CalorieEntry plan) {
    final meal = meals[plan.bundleSourcePreparedMealId];
    if (meal == null) return plan;
    return _ofMeal(
      plan,
      meal,
      portions: plan.bundleTotalPortions == meal.totalPortions
          ? plan.bundleConsumedPortions ?? 1
          : 1,
    );
  }

  /// [plan] with one portion of the newest cooking in [lastCooks] that fits
  /// it and has one free, `null` without one.
  CalorieEntry? link(CalorieEntry plan, List<RecipeLastCook> lastCooks) {
    final fitting = lastCooks
        .where(
          (cook) =>
              cook.recipeId == plan.bundleSourceTemplateId &&
              cook.total.kcal != null &&
              (cook.cookedAt.isAfter(plan.createdAt) ||
                  cook.versionId == plan.bundleSourceVersionId),
        )
        .sorted((a, b) => b.cookedAt.compareTo(a.cookedAt));
    for (final cook in fitting) {
      final linked = switch (cook.meals) {
        [final only] when !only.inPieces => _linkMeal(plan, only.mealId),
        _ => _linkCooking(plan, cook),
      };
      if (linked != null) return linked;
    }
    return null;
  }

  CalorieEntry? _linkMeal(CalorieEntry plan, String mealId) {
    final meal = meals[mealId];
    if (meal == null ||
        !meal.allows(PreparedMealAction.eat) ||
        !_take(mealId, 1, meal.remainingPortions)) {
      return null;
    }
    return _ofMeal(
      plan.copyWith(bundleSourcePreparedMealId: mealId),
      meal,
      portions: 1,
    );
  }

  CalorieEntry? _linkCooking(CalorieEntry plan, RecipeLastCook cook) {
    final cooking = PlannedRecipeCooking(
      cookingId: cook.cookingId,
      mealIds: [for (final meal in cook.meals) meal.mealId],
      portions: cook.portionCount,
      totalKcal: cook.total.kcal!,
    );
    final eatable = cooking.mealIds.any(
      (id) => meals[id]?.allows(PreparedMealAction.eat) ?? false,
    );
    if (!eatable || !_take(cooking.cookingId, 1, _cookingLeft(cooking))) {
      return null;
    }
    return recipePlanCounting(
      plan.copyWith(recipeCooking: cooking),
      cook.perPortion,
      estimated: cook.isEstimated,
      atLeast: cook.atLeast ?? const {},
      totalPortions: cooking.portions,
    );
  }

  bool _take(String key, num portions, num left) {
    final held = _held[key] ?? 0;
    if (held + portions > left + 1e-9) return false;
    _held[key] = held + portions;
    return true;
  }

  /// The portions left of a cooking of several meals or pieces: its share of
  /// the kcal left, at least one while anything is left.
  int _cookingLeft(PlannedRecipeCooking cooking) {
    final left = [
      for (final id in cooking.mealIds)
        if (meals[id] case final meal?
            when meal.totalPortions > 0 && meal.remainingPortions > 0)
          meal,
    ];
    if (left.isEmpty) return 0;
    final share = cooking.totalKcal > 0
        ? left
                  .map(
                    (meal) =>
                        meal.totalKcal *
                        meal.remainingPortions /
                        meal.totalPortions,
                  )
                  .sum /
              cooking.totalKcal
        : left.map((meal) => meal.remainingPortions).sum /
              left.map((meal) => meal.totalPortions).sum;
    return math.max(1, (cooking.portions * share + 1e-9).floor());
  }

  CalorieEntry _ofMeal(
    CalorieEntry plan,
    PreparedMeal meal, {
    required num portions,
  }) {
    final nutrition = EatMealNutrition.ofPreparedMeal(
      meal,
      1 / meal.totalPortions,
    );
    return recipePlanCounting(
      plan,
      nutrition.total,
      // A linked plan whose cooking is no longer on record keeps its mark.
      estimated:
          estimated[meal.id] ??
          (plan.isRecipePlanLinked && plan.nutritionEstimated),
      portions: portions,
      totalPortions: meal.totalPortions,
      atLeast: nutrition.incomplete,
    );
  }
}
