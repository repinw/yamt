import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/application/recipe_versions.dart';
import 'package:yamt/features/cookbook_new/domain/cooked_recipe.dart';
import 'package:yamt/features/cookbook_new/domain/cooking_difference.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';
import 'package:yamt/features/cookbook_new/domain/running_last_time.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_inventory_math.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/newest_last_cook.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'recipe_planned_nutrition.g.dart';

/// The energy and macros of one portion of a recipe.
typedef RecipePortionValues = ({
  double kcal,
  double protein,
  double carbs,
  double fat,
});

/// One portion of a recipe as the Kochbuch shows it: its `values`, and
/// whether an estimate is in them (`estimated`, shown with "≈").
typedef RecipePortion = ({RecipePortionValues values, bool estimated});

/// One portion of what the recipe page shows: its `facts`, where a nutrient
/// is `null` when one part of it is unknown, whether an estimate is in them
/// (`estimated`, shown with "≈"), and how many lines of the running cooking
/// are still open or wait for the shopping (`openLines`).
typedef ShownRecipePortion = ({
  NutritionFacts facts,
  bool estimated,
  int openLines,
});

/// One portion of what the recipe page shows of the recipe [recipeId]
/// ([shownRecipeProvider]). Before cooking, the values of the shown Fassung's
/// last cooking, else the AI's estimate. While cooking,
/// each line planned from the Vorrat brings its real values instead of its
/// estimate; once no line is open or waits on the shopping list, the portion
/// holds only real values and is no longer `estimated`, unless a line is
/// "nicht gewogen". `null` without an estimate while a line still needs one.
@riverpod
ShownRecipePortion? shownRecipePortion(Ref ref, String recipeId) {
  final shown = ref.watch(shownRecipeProvider(recipeId)).value;
  if (shown == null) return null;
  final run = shown.run;
  if (shown.lastCook case final last?) return _cooked(last);
  return _portion(
    shown.recipe,
    run,
    run == null ? const {} : _items(ref),
    omitted: shown.lastTime?.omitted ?? const {},
  );
}

/// One portion of the recipe [recipeId] as the Kochbuch card shows it: of
/// the running cooking as [shownRecipePortionProvider] has it, else of the
/// last cooking, whatever its Fassung, else the Original's estimate. A last
/// cooking that lacks one of the four values leaves the estimate of the
/// Fassung it cooked.
@riverpod
RecipePortion? recipePortion(Ref ref, String recipeId) {
  final meal = ref
      .watch(preparedMealTemplatesProvider)
      .value
      ?.firstWhereOrNull((template) => template.id == recipeId);
  if (meal == null) return null;
  final run = meal.recipeIngredients.isEmpty
      ? null
      : ref.watch(recipeCookRunProvider(recipeId)).value;
  final newest = meal.recipeIngredients.isEmpty
      ? null
      : newestLastCookPerRecipe(
          (ref.watch(recipeLastCooksProvider).value ?? const []).where(
            (last) => last.recipeId == recipeId,
          ),
        )[recipeId];
  if (run == null && newest != null) {
    if (newest.perPortion case NutritionFacts(
      :final kcal?,
      :final protein?,
      :final carbs?,
      :final fat?,
    )) {
      return (
        values: (kcal: kcal, protein: protein, carbs: carbs, fat: fat),
        estimated: false,
      );
    }
  }
  // The Fassung whose estimate shows: the running cooking's, else the last's.
  final versionId = run != null ? run.versionId : newest?.versionId;
  final lastTime = versionId != lastCookVersionId || newest == null
      ? null
      : run != null
      ? runningLastTime(meal, run, newest)
      : lastTimeRecipe(meal, newest);
  final version =
      lastTime?.version ??
      (versionId == null
          ? null
          : ref
                .watch(recipeVersionsProvider(recipeId))
                .value
                ?.firstWhereOrNull((version) => version.id == versionId));
  final recipe = run != null
      ? cookedRecipe(meal, run, version)
      : version?.applyTo(meal) ?? meal;
  final portion = _portion(
    recipe,
    run,
    run == null ? const {} : _items(ref),
    omitted: lastTime?.omitted ?? const {},
  );
  if (portion == null) return null;
  final NutritionFacts(:kcal, :protein, :carbs, :fat) = portion.facts;
  return (
    values: (kcal: kcal!, protein: protein!, carbs: carbs!, fat: fat!),
    estimated: portion.estimated,
  );
}

/// The values of one portion of [estimate].
RecipePortionValues estimateValues(RecipeEstimate estimate) => (
  kcal: estimate.kcal,
  protein: estimate.protein,
  carbs: estimate.carbs,
  fat: estimate.fat,
);

Map<String, InventoryItem> _items(Ref ref) => {
  for (final item
      in ref.watch(inventoryItemsProvider).value ?? const <InventoryItem>[])
    item.id: item,
};

// The one calculation of a portion of [recipe]. A cooking whose parts cannot
// all be told takes its whole estimate. [omitted] as in
// `cookingStartedWithout`.
ShownRecipePortion? _portion(
  PreparedMeal recipe,
  CookRun? run,
  Map<String, InventoryItem> items, {
  required Set<int> omitted,
}) {
  final estimate = recipe.fittingRecipeEstimate;
  final openLines = run == null ? 0 : _openLines(run);
  if (run != null) {
    final ignored = cookingIgnoredByRecipe(recipe, run, omitted: omitted);
    final parts = _runParts(run, estimate, items, ignored);
    if (parts != null) {
      // The food of a "nicht gewogen" line is only an estimate.
      final guessed = run.lines.any(
        (line) => line.settlement is LineAssigned && run.isNotWeighed(line.id),
      );
      return (
        facts: _sum(parts),
        estimated: openLines > 0 || guessed,
        openLines: openLines,
      );
    }
  }
  if (estimate == null) return null;
  final (:kcal, :protein, :carbs, :fat) = estimateValues(estimate);
  return (
    facts: NutritionFacts(kcal: kcal, protein: protein, carbs: carbs, fat: fat),
    estimated: true,
    openLines: openLines,
  );
}

// One portion of the finished cooking [last]: real values, where a nutrient
// that no food gave is unknown.
ShownRecipePortion _cooked(RecipeLastCook last) =>
    (facts: last.perPortion, estimated: false, openLines: 0);

// The lines of [run] that are open or wait for the shopping; a line whose
// rest waits there counts once.
int _openLines(CookRun run) {
  final lineOfRest = {
    for (final line in run.lines) cookRestLineId(line.id): line.id,
  };
  return {
    for (final line in run.lines)
      if (line.settlement is LineOpen || line.settlement is LineShopping)
        lineOfRest[line.id] ?? line.id,
  }.length;
}

// One portion of what [run] cooks, part by part: the Vorrat food its lines
// take and the estimate of each recipe line that takes none yet. `null` when
// that cannot be told: a food lacks energy or a macro, a waiting line has no
// estimate of its own, such as one the cooking added, or a "nicht gewogen"
// line has no food yet.
List<NutritionFacts>? _runParts(
  CookRun run,
  RecipeEstimate? estimate,
  Map<String, InventoryItem> items,
  Set<String> ignoredByRecipe,
) {
  // The estimate has its values per line in the order of the recipe lines.
  final recipeLines = [
    for (final line in run.lines)
      if (line.origin == CookLineOrigin.recipe) line.id,
  ];
  final parts = <NutritionFacts>[];
  for (final line in run.lines) {
    switch (line.settlement) {
      case LineOpen() || LineShopping():
        final index = recipeLines.indexOf(line.id);
        final values = index < 0
            ? null
            : estimate?.lines?.elementAtOrNull(index);
        if (values == null) return null;
        // A line's estimate is for the whole recipe of its portions, with
        // the recipe's amount.
        final share = _ownShare(run, line) / max(1, estimate!.portions);
        final RecipeLineNutrition(:kcal, :protein, :carbs, :fat) = values
            .scaled(share);
        parts.add(
          NutritionFacts(kcal: kcal, protein: protein, carbs: carbs, fat: fat),
        );
      case LineIgnored():
        // "Weggelassen" adds nothing. A "nicht gewogen" line without its food
        // is in the pot, unless the recipe itself leaves it out.
        if (run.isNotWeighed(line.id) && !ignoredByRecipe.contains(line.id)) {
          return null;
        }
      case LineAssigned(:final takes):
        for (final take in takes) {
          if (take.amount <= 0) continue;
          final item = items[take.itemId];
          final nutrition = item?.nutrition;
          if (item == null || !hasCompleteNutrition(nutrition)) return null;
          final food = buildPreparedMealComponent(
            item: item,
            usedAmount: take.amount,
            usedUnit: resolveUsedUnit(item),
            nutrition: nutrition!,
          ).nutritionFacts;
          parts.add(food.scaled(1 / max(1, run.portions)));
        }
    }
  }
  return parts;
}

// The cook's own amount of [line] as a share of the recipe's; 1 without one.
double _ownShare(CookRun run, CookRunLine line) {
  final (amount, portions) = (line.amount, line.amountPortions);
  final recipe = recipeLineAmount(line.text)?.quantity;
  if (amount == null || portions == null || recipe == null || recipe <= 0) {
    return 1;
  }
  return amount / (recipe * portions / max(1, run.basePortions));
}

// The sum of [parts]. A nutrient that one of them lacks is unknown, never a
// partial sum.
NutritionFacts _sum(List<NutritionFacts> parts) {
  double? of(Nutrient nutrient) => parts.fold<double?>(0, (sum, part) {
    final value = nutrient.of(part);
    return sum == null || value == null ? null : sum + value;
  });
  return NutritionFacts(
    kcal: of(Nutrient.kcal),
    fat: of(Nutrient.fat),
    saturatedFat: of(Nutrient.saturatedFat),
    polyunsaturatedFat: of(Nutrient.polyunsaturatedFat),
    carbs: of(Nutrient.carbs),
    sugar: of(Nutrient.sugar),
    fiber: of(Nutrient.fiber),
    protein: of(Nutrient.protein),
    salt: of(Nutrient.salt),
  );
}
