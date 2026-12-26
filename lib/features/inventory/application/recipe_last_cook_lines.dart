import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:yamt/features/inventory/application/template_ingredient_unit_mapper.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/recipes/application/ingredient_exact_quantity.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_weight.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

typedef _Amount = ({int amount, TemplateIngredientUnit unit});

/// The lines of [run], which ended with [meals], as the last cooking keeps
/// them: the recipe's lines and what the cook added to them, each with what
/// became of it.
List<RecipeLastCookLine> recipeLastCookLines(
  CookRun run,
  List<PreparedMeal> meals,
) {
  final foods = {
    for (final meal in meals)
      for (final component in meal.components)
        component.inventoryItemId: component,
  };
  // The rest of a recipe line that waited for the shopping is no new line.
  final restIds = {for (final line in run.lines) cookRestLineId(line.id)};
  final lines = <RecipeLastCookLine>[];
  // A recipe line never leaves a run, so its place among them is its place
  // in the recipe.
  var index = 0;
  for (final line in run.lines) {
    if (line.origin == CookLineOrigin.recipe) {
      lines.add(_keptLine(run, line, foods, index: ++index));
    } else if (!restIds.contains(line.id) && _keepsAdded(run, line)) {
      lines.add(_keptLine(run, line, foods));
    }
  }
  return lines;
}

// An added line that was left out again, or still waits for the shopping, is
// no part of the cooking.
bool _keepsAdded(CookRun run, CookRunLine line) => switch (line.settlement) {
  LineAssigned() || LineOpen() => true,
  LineIgnored() => run.isNotWeighed(line.id),
  LineShopping() => false,
};

RecipeLastCookLine _keptLine(
  CookRun run,
  CookRunLine line,
  Map<String, PreparedMealComponent> foods, {
  int? index,
}) {
  // A food made only for the cooking, the estimate of a "nicht gewogen" line,
  // is nothing the cook took; a food such a line kept is.
  final notWeighed = run.isNotWeighed(line.id);
  final taken = [
    if (line.settlement case LineAssigned(:final takes))
      for (final take in takes)
        if (foods[take.itemId] case final food?
            when !(notWeighed && food.sourceItemSnapshot.neverStocked))
          food,
  ];
  final changed = line.settlement is LineIgnored
      ? null
      : _changedAmount(run, line, taken);
  return RecipeLastCookLine(
    text: line.text,
    index: index,
    amount: changed?.amount,
    unit: changed?.unit,
    food: taken.isEmpty
        ? null
        : {for (final food in taken) food.name}.join(', '),
    state: switch (line.settlement) {
      _ when notWeighed => RecipeLastCookLineState.notWeighed,
      LineAssigned() => RecipeLastCookLineState.taken,
      LineIgnored() => RecipeLastCookLineState.omitted,
      LineOpen() || LineShopping() => null,
    },
    original: run.originalOf(line.id),
    swappedTo: run.swapOf(line.id),
  );
}

// What the cook weighed or set for [line] where it differs from what its text
// says for this cooking: a recipe line for the run's portions, an added one as
// written. Grams and ml count 1:1.
_Amount? _changedAmount(
  CookRun run,
  CookRunLine line,
  List<PreparedMealComponent> taken,
) {
  final ofRecipe = line.origin == CookLineOrigin.recipe;
  final written = cookTextIsPinch(line.text)
      ? null
      : parseIngredientExactly(
          const TemplateIngredientParser(),
          line.text,
          selectedPortions: ofRecipe ? run.portions : 1,
          basePortions: ofRecipe ? run.basePortions : 1,
        );
  final weighed = cookWeightIsAmount(written?.unit)
      ? _weighedAmount(line, taken)
      : null;
  final used = weighed ?? _setAmount(run, line, written);
  if (used == null) return null;
  final asWritten =
      written != null &&
      used.amount == written.amount &&
      (used.unit == TemplateIngredientUnit.piece) ==
          (written.unit == TemplateIngredientUnit.piece);
  return asWritten ? null : used;
}

// The weight, when every food taken is kept in grams or ml, so the take
// followed it; a weight of pieces is only a record.
_Amount? _weighedAmount(CookRunLine line, List<PreparedMealComponent> taken) {
  final weighed = line.weighed;
  if (weighed == null || weighed < 1 || taken.isEmpty) return null;
  final units = [
    for (final food in taken)
      if (food.sourceItemSnapshot.usesAmountProgress)
        food.sourceItemSnapshot.amountUnit?.toTemplateIngredientUnit(),
  ];
  final first = units.firstOrNull;
  if (first == null ||
      units.length < taken.length ||
      units.contains(TemplateIngredientUnit.piece)) {
    return null;
  }
  return (amount: weighed, unit: first);
}

// The amount the cook set, at the run's portions.
_Amount? _setAmount(
  CookRun run,
  CookRunLine line,
  TemplateIngredientRequirement? written,
) {
  final amount = line.amountAt(run.portions);
  if (amount == null) return null;
  return (
    amount: amount > 0 ? max(1, amount.round()) : 0,
    unit: written?.unit ?? line.amountUnit ?? TemplateIngredientUnit.gram,
  );
}
