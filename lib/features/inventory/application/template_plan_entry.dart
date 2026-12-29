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

/// A plan of one portion of the Vorlage [template] on [loggedDay], without a
/// meal and with its own values, or null when it has no portions. A recipe
/// plan counts the recipe's values instead (`newRecipePlan`).
CalorieEntry? buildVorlagePlanEntry({
  required PreparedMeal template,
  required DateTime loggedDay,
  required DateTime Function() now,
  required String Function() nextEntryId,
}) =>
    buildConsumedPreparedMealCalorieEntry(
      meal: template,
      consumedPortions: 1,
      mealType: MealType.defaultForDateTime(now()),
      now: now,
      nextEntryId: nextEntryId,
      loggedDay: loggedDay,
    )?.copyWith(
      bundleSourcePreparedMealId: null,
      bundleSourceTemplateId: template.id,
      withoutMeal: true,
    );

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
