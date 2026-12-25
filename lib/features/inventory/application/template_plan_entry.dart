import 'dart:math' show max;

import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/ingredient_stock_match.dart';
import 'package:yamt/features/inventory/application/prepared_meal_diary_entry.dart';
import 'package:yamt/features/inventory/application/prepared_meal_from_template.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';

/// A plan of [portions] portions of the Kochbuch [template] on [loggedDay],
/// or null when it has nothing to plan.
///
/// A recipe is cooked on paper for [cookedPortions] portions from the
/// Vorrat items in [assignments]. When an ingredient has no item, or the
/// items give no kcal, the plan is a portion of the recipe that counts its
/// AI estimate ([CalorieEntry.nutritionEstimated]) and lists no foods, if
/// the estimate fits the recipe's lines and portions. Else an ingredient
/// without an item makes it a reminder without kcal
/// ([CalorieEntry.nutritionPending]), and items that give no kcal make it a
/// plan of 0 kcal. A Vorlage keeps its own values.
///
/// shortcut: a plan takes no stock, so each assigned item counts as a full
/// pack; an ingredient that needs more than that stays open. Give the
/// template builder a no-stock mode when plans need several packs.
CalorieEntry? buildTemplatePlanEntry({
  required PreparedMeal template,
  required int cookedPortions,
  required Map<String, List<String>> assignments,
  required List<InventoryItem> items,
  required TemplateIngredientParser parser,
  required MealType mealType,
  required DateTime loggedDay,
  required DateTime Function() now,
  required String Function() nextEntryId,
  num portions = 1,
}) {
  final meal = template.recipeIngredients.isEmpty
      ? template
      : _cookedOnPaper(
          template,
          cookedPortions: cookedPortions,
          assignments: assignments,
          items: items,
          parser: parser,
          now: now(),
        )?.preparedMeal;
  if (meal == null) {
    return null;
  }
  final plan =
      buildConsumedPreparedMealCalorieEntry(
        meal: meal,
        consumedPortions: portions,
        mealType: mealType,
        now: now,
        nextEntryId: nextEntryId,
        loggedDay: loggedDay,
      )?.copyWith(
        bundleSourcePreparedMealId: null,
        bundleSourceTemplateId: template.id,
      );
  final estimate = template.recipeEstimate;
  if (plan == null ||
      !(plan.nutritionPending || plan.totalKcal <= 0) ||
      estimate == null ||
      !estimate.isFor(template.recipeIngredients, template.totalPortions)) {
    return plan;
  }
  // A meal plan counts as 100 g, so its values per 100 are its totals.
  return plan.copyWith(
    per100Kcal: estimate.kcal * portions,
    per100Protein: estimate.protein * portions,
    per100Carbs: estimate.carbs * portions,
    per100Fat: estimate.fat * portions,
    totalKcal: estimate.kcal * portions,
    totalProtein: estimate.protein * portions,
    totalCarbs: estimate.carbs * portions,
    totalFat: estimate.fat * portions,
    nutritionPending: false,
    nutritionEstimated: true,
    bundleComponents: const [],
    // The estimate has no other values.
    nutrientDetails: null,
  );
}

/// [plan] of the Kochbuch [template] planned again from the Vorrat [items]
/// now ([templatePlanAssignments]), for the plan's cooked and eaten
/// portions. It keeps the plan's id, user, day, meal, and times; null when
/// the recipe has nothing to eat, or gives an estimated plan no kcal.
CalorieEntry? replanTemplatePlan(
  CalorieEntry plan,
  PreparedMeal template, {
  required List<InventoryItem> items,
  required TemplateIngredientParser parser,
}) {
  final counted =
      buildTemplatePlanEntry(
        template: template,
        cookedPortions: plan.bundleTotalPortions ?? template.totalPortions,
        assignments: templatePlanAssignments(template, items, parser: parser),
        items: items,
        parser: parser,
        mealType: plan.mealType,
        loggedDay: plan.loggedAt,
        now: () => plan.updatedAt,
        nextEntryId: () => plan.id,
        portions: plan.bundleConsumedPortions ?? 1,
      )?.copyWith(
        userId: plan.userId,
        loggedAt: plan.loggedAt,
        createdAt: plan.createdAt,
      );
  // An estimated plan keeps its values while the recipe gives no kcal.
  return plan.nutritionEstimated && (counted?.totalKcal ?? 0) <= 0
      ? null
      : counted;
}

/// The Vorrat items in [items] that supply each ingredient of [recipe], as
/// the recipe page picks them ([ingredientStockPick]). A plan cooks from
/// full packs, so a saved item stays even when it is used up.
///
/// shortcut: plans match with the lexicon of all languages; pass the app
/// locale when a plan needs one language's food words.
Map<String, List<String>> templatePlanAssignments(
  PreparedMeal recipe,
  List<InventoryItem> items, {
  required TemplateIngredientParser parser,
}) {
  return {
    for (final ingredient in recipe.recipeIngredients)
      ingredient: _planItems(recipe, ingredient, items, parser),
  };
}

List<String> _planItems(
  PreparedMeal recipe,
  String ingredient,
  List<InventoryItem> items,
  TemplateIngredientParser parser,
) {
  final saved =
      recipe.recipeIngredientAssignments[ingredient] ?? const <String>[];
  final candidates = ingredientStockCandidates(
    text: ingredient,
    requirement: parser.parseRequirement(
      ingredient: ingredient,
      selectedPortions: 1,
      basePortions: 1,
    ),
    items: [
      for (final item in items)
        if (saved.contains(item.id)) _fullPack(item) else item,
    ],
    localeCode: null,
    amountConversion:
        recipe.recipeIngredientAmountConversions[ingredient.trim()],
  );
  return [
    for (final item in ingredientStockPick(
      recipe: recipe,
      text: ingredient,
      candidates: candidates,
    ))
      item.id,
  ];
}

/// The stock [plan] of the Kochbuch [template] takes from each Vorrat item
/// in [items], by item id, in the item's stored unit: the recipe cooked on
/// paper from its assignments for the plan's cooked portions, or the
/// Vorlage's components, scaled to the portions the plan eats. Ingredients
/// without an item take nothing.
Map<String, int> templatePlanIngredientNeeds({
  required CalorieEntry plan,
  required PreparedMeal template,
  required List<InventoryItem> items,
  required TemplateIngredientParser parser,
  required DateTime now,
}) {
  final cookedPortions = plan.bundleTotalPortions ?? template.totalPortions;
  final share = (plan.bundleConsumedPortions ?? 1) / max(1, cookedPortions);
  final whole = <String, int>{};
  if (template.recipeIngredients.isEmpty) {
    final ids = {for (final item in items) item.id};
    for (final component in template.components) {
      if (ids.contains(component.inventoryItemId)) {
        whole.update(
          component.inventoryItemId,
          (sum) => sum + component.usedAmount,
          ifAbsent: () => component.usedAmount,
        );
      }
    }
  } else {
    final cooked = _cookedOnPaper(
      template,
      cookedPortions: cookedPortions,
      assignments: templatePlanAssignments(template, items, parser: parser),
      items: items,
      parser: parser,
      now: now,
    );
    final before = {for (final item in _fullPacks(items)) item.id: item};
    for (final next in cooked?.nextItems ?? const <InventoryItem>[]) {
      final taken = before[next.id]!.availableAmount - next.availableAmount;
      if (taken > 0) {
        whole[next.id] = taken;
      }
    }
  }
  return {
    for (final MapEntry(key: id, value: amount) in whole.entries)
      if ((amount * share).ceil() case final needed when needed > 0) id: needed,
  };
}

// A plan takes no stock, so each item counts as a full pack.
List<InventoryItem> _fullPacks(List<InventoryItem> items) => [
  for (final item in items) _fullPack(item),
];

InventoryItem _fullPack(InventoryItem item) => item.copyWith(
  quantity: max(item.quantity, item.initialQuantity),
  currentAmount: max(item.currentAmount, item.initialAmount),
);

PreparedMealBuildResult? _cookedOnPaper(
  PreparedMeal recipe, {
  required int cookedPortions,
  required Map<String, List<String>> assignments,
  required List<InventoryItem> items,
  required TemplateIngredientParser parser,
  required DateTime now,
}) {
  try {
    return buildPreparedMealCreationFromTemplateResult(
      currentItems: _fullPacks(items),
      preparedMealId: recipe.id,
      now: now,
      template: recipe.copyWith(totalPortions: max(1, recipe.totalPortions)),
      totalPortions: max(1, cookedPortions),
      recipeIngredientAssignments: assignments,
      recipeIngredientAmountConversions:
          recipe.recipeIngredientAmountConversions,
      ingredientParser: parser,
    );
  } on PreparedMealBuildException {
    // Every ingredient is ignored, so there is nothing to eat.
    return null;
  }
}
