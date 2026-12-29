import 'dart:math';

import 'package:collection/collection.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/inventory/application/prepared_meal_inventory_math.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/domain/recipe_line_scaling.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// What one line adds to a cooking, for all its portions: its `facts`, and
/// whether they are a guess (`estimated`, shown with "≈").
typedef CookingLineValues = ({NutritionFacts facts, bool estimated});

/// What each line of [run] adds to it, by line id: the Vorrat food of [items]
/// it takes, or, while it is open or waits for the shopping, its part of the
/// [estimate] of the recipe. A line is missing where nothing is known of it: a
/// line left out, one without values per line in the estimate, such as one the
/// cooking added or swapped, a "nicht gewogen" line without its food, and one
/// whose food is gone or lacks energy or a macro.
Map<String, CookingLineValues> cookingLineValues(
  CookRun run, {
  required RecipeEstimate? estimate,
  required Map<String, InventoryItem> items,
}) => {
  for (final line in run.lines)
    line.id: ?switch (line.settlement) {
      LineOpen() || LineShopping() => _estimated(run, line, estimate),
      LineIgnored() => null,
      LineAssigned(:final takes) => _taken(run, line, takes, items),
    },
};

/// The part of the [estimate] that belongs to [line], for a line whose chosen
/// food lacks values. `null` for a swapped or added line, and while a rest of
/// the line waits for the shopping, which counts on its own.
NutritionFacts? cookingLineEstimate(
  CookRun run,
  CookRunLine line, {
  required RecipeEstimate? estimate,
}) => run.lineOf(cookRestLineId(line.id)) == null
    ? _estimated(run, line, estimate)?.facts
    : null;

/// What each row of [run] shows, by line id: as [cookingLineValues], where a
/// line whose rest waits for the shopping counts both, and the rest has no
/// row of its own.
Map<String, CookingLineValues> cookingRowValues(
  CookRun run, {
  required RecipeEstimate? estimate,
  required Map<String, InventoryItem> items,
}) {
  final values = cookingLineValues(run, estimate: estimate, items: items);
  final rests = {for (final line in run.lines) cookRestLineId(line.id)};
  return {
    for (final MapEntry(key: id, value: own) in values.entries)
      if (!rests.contains(id))
        id: ?switch (run.lineOf(cookRestLineId(id))) {
          null || CookRunLine(settlement: LineIgnored()) => own,
          final rest => _together(own, values[rest.id]),
        },
  };
}

CookingLineValues? _together(CookingLineValues own, CookingLineValues? rest) =>
    rest == null
    ? null
    : (
        facts: sumOfFacts([own.facts, rest.facts]),
        estimated: own.estimated || rest.estimated,
      );

CookingLineValues? _estimated(
  CookRun run,
  CookRunLine line,
  RecipeEstimate? estimate,
) {
  // What still waits for the shopping is a line of its own, a share of the
  // recipe line it belongs to.
  final whole = run.lines.firstWhereOrNull(
    (other) => cookRestLineId(other.id) == line.id,
  );
  // The estimate is for the recipe's own food, not for one in its place.
  if (run.swapOf((whole ?? line).id) != null) return null;
  // The estimate has its values per line in the order of the recipe lines.
  final index = run.lines
      .where((other) => other.origin == CookLineOrigin.recipe)
      .toList()
      .indexWhere((other) => other.id == (whole ?? line).id);
  final values = index < 0 ? null : estimate?.lines?.elementAtOrNull(index);
  final share = whole == null
      ? _ownShare(run, line)
      : _restShare(run, line, whole);
  if (values == null || share == null) return null;
  // A line's estimate is for the whole recipe of its portions.
  final RecipeLineNutrition(:kcal, :protein, :carbs, :fat) = values.scaled(
    share * run.portions / max(1, estimate!.portions),
  );
  return (
    facts: NutritionFacts(kcal: kcal, protein: protein, carbs: carbs, fat: fat),
    estimated: true,
  );
}

CookingLineValues? _taken(
  CookRun run,
  CookRunLine line,
  List<ItemTake> takes,
  Map<String, InventoryItem> items,
) {
  final foods = <NutritionFacts>[];
  // The food of a "nicht gewogen" line is only an estimate.
  var estimated = run.isNotWeighed(line.id);
  for (final take in takes) {
    if (take.amount <= 0) continue;
    final item = items[take.itemId];
    final nutrition = item?.nutrition;
    if (item == null || !hasCompleteNutrition(nutrition)) return null;
    estimated |= item.aiEstimated;
    foods.add(
      buildPreparedMealComponent(
        item: item,
        usedAmount: take.amount,
        usedUnit: resolveUsedUnit(item),
        nutrition: nutrition!,
      ).nutritionFacts,
    );
  }
  return foods.isEmpty
      ? null
      : (facts: sumOfFacts(foods), estimated: estimated);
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

// How much of the recipe line [whole] its [rest] is; `null` where the two
// amounts cannot be compared.
double? _restShare(CookRun run, CookRunLine rest, CookRunLine whole) {
  final left = recipeLineAmount(rest.text);
  final recipe = recipeLineAmount(whole.text);
  if (left == null ||
      recipe == null ||
      left.unit != recipe.unit ||
      recipe.quantity <= 0) {
    return null;
  }
  return left.quantity /
      (recipe.quantity * run.portions / max(1, run.basePortions));
}

/// The sum of [parts]. A nutrient that one of them lacks is unknown, never a
/// partial sum.
NutritionFacts sumOfFacts(Iterable<NutritionFacts> parts) =>
    NutritionFacts.fromNutrients(
      (nutrient) => parts.fold<double?>(0, (sum, part) {
        final value = nutrient.of(part);
        return sum == null || value == null ? null : sum + value;
      }),
    );
