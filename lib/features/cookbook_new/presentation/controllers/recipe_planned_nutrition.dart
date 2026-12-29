import 'dart:math' show max;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/application/cooking_line_values.dart';
import 'package:yamt/features/cookbook_new/domain/cooking_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'recipe_planned_nutrition.g.dart';

/// The energy and macros of one portion of a recipe.
typedef RecipePortionValues = ({
  double kcal,
  double protein,
  double carbs,
  double fat,
});

/// One portion of a recipe with its estimate: its `values`, and whether an
/// estimate is in them (`estimated`, shown with "≈").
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
/// "nicht gewogen" or the AI estimated a chosen food. `null` without an
/// estimate while a line still needs one.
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

/// What each row of the running cooking of the recipe [recipeId] shows, by
/// line id ([cookingRowValues]); empty without a cooking.
@riverpod
Map<String, CookingLineValues> recipeRowValues(Ref ref, String recipeId) {
  final shown = ref.watch(shownRecipeProvider(recipeId)).value;
  return switch (shown?.run) {
    final run? => cookingRowValues(
      run,
      estimate: shown!.recipe.fittingRecipeEstimate,
      items: _items(ref),
    ),
    null => const {},
  };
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
      final guessed = run.lines.any(
        (line) =>
            run.isNotWeighed(line.id) &&
            (line.settlement is LineAssigned || !ignored.contains(line.id)),
      );
      return (
        facts: sumOfFacts(parts.facts).scaled(1 / max(1, run.portions)),
        estimated: openLines > 0 || guessed || parts.estimated,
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

// One portion of the finished cooking [last]: its values, where a nutrient
// that no food gave is unknown.
ShownRecipePortion _cooked(RecipeLastCook last) =>
    (facts: last.perPortion, estimated: last.isEstimated, openLines: 0);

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

// What a line of unknown values counts: nothing of the energy and macros, and
// its other nutrients make their sums unknown.
const _unknownPart = NutritionFacts(kcal: 0, fat: 0, carbs: 0, protein: 0);

// What [run] cooks, part by part, for all its portions, and whether a part is
// a guess: its row shows "≈", or the estimate stands in for a chosen food that
// lacks energy or a macro. `null`
// when it cannot be told: such a food has no estimate of its line, the
// estimate has no values per line, or no line has a known part.
({List<NutritionFacts> facts, bool estimated})? _runParts(
  CookRun run,
  RecipeEstimate? estimate,
  Map<String, InventoryItem> items,
  Set<String> ignoredByRecipe,
) {
  final values = cookingLineValues(run, estimate: estimate, items: items);
  final parts = <NutritionFacts>[];
  var unknown = 0;
  var estimated = false;
  for (final line in run.lines) {
    if (values[line.id] case (:final facts, estimated: final isGuess)) {
      parts.add(facts);
      estimated |= isGuess;
      continue;
    }
    switch (line.settlement) {
      case LineOpen() || LineShopping():
        if (line.origin == CookLineOrigin.recipe &&
            run.swapOf(line.id) == null) {
          return null;
        }
        unknown += 1;
      case LineIgnored():
        // "Weggelassen" adds nothing. A "nicht gewogen" line without its food
        // is in the pot, unless the recipe itself leaves it out.
        if (run.isNotWeighed(line.id) && !ignoredByRecipe.contains(line.id)) {
          unknown += 1;
        }
      case LineAssigned(:final takes):
        if (!takes.any((take) => take.amount > 0)) continue;
        final guess = cookingLineEstimate(run, line, estimate: estimate);
        if (guess == null) return null;
        parts.add(guess);
        estimated = true;
    }
  }
  if (parts.isEmpty && unknown > 0) return null;
  return (
    facts: [...parts, for (var i = 0; i < unknown; i += 1) _unknownPart],
    estimated: estimated,
  );
}
