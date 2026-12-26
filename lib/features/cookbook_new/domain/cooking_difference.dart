import 'dart:math' show max;

import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// The ids of the recipe lines that the cooking [run] of [recipe] started
/// without: those [recipe] itself ignores ([cookingIgnoredByRecipe]) and those
/// at the places [omitted] that "Wie letztes Mal" left out
/// (`LastTimeRecipe.omitted`), by place, since of two equal lines it may have
/// left out only one. The one rule for what the changes of a cooking and the
/// Fassung kept from it compare with.
Set<String> cookingStartedWithout(
  PreparedMeal recipe,
  CookRun run, {
  Set<int> omitted = const {},
}) => {
  ...cookingIgnoredByRecipe(recipe, run, omitted: omitted),
  for (final (place, line) in _recipeLines(run).indexed)
    if (omitted.contains(place)) line.id,
};

/// The ids of the recipe lines of [run] that [recipe] ignores, by text, except
/// those at the places [omitted]: the recipe of "Wie letztes Mal" ignores
/// these too, but the last cooking left them out, not the recipe.
Set<String> cookingIgnoredByRecipe(
  PreparedMeal recipe,
  CookRun run, {
  Set<int> omitted = const {},
}) {
  final ignored = recipe.ignoredRecipeIngredients.toSet();
  return {
    for (final (place, line) in _recipeLines(run).indexed)
      if (!omitted.contains(place) && ignored.contains(line.text)) line.id,
  };
}

List<CookRunLine> _recipeLines(CookRun run) => [
  for (final line in run.lines)
    if (line.origin == CookLineOrigin.recipe) line,
];

/// Whether [line] of [run] is out of the pot: "Weggelassen", not "nicht
/// gewogen". One the cooking [startedWithout] (see [cookingStartedWithout]) is
/// out too while it is open with no other food and no weight: the cook has not
/// taken it. A line [ignoredByRecipe] ([cookingIgnoredByRecipe]) is out while
/// ignored, also as "nicht gewogen": app 3.11.1 stored it so by itself. Shared
/// with the changes that "Als Fassung merken" compares.
bool cookingLineIsOut(
  CookRun run,
  CookRunLine line, {
  required bool startedWithout,
  required bool ignoredByRecipe,
}) => switch (line.settlement) {
  LineIgnored() => ignoredByRecipe || !run.isNotWeighed(line.id),
  LineOpen() =>
    startedWithout && run.swapOf(line.id) == null && line.weighed == null,
  LineAssigned() || LineShopping() => false,
};

/// What the cooking [run] changes against what it started with: its
/// portions, swaps, own amounts, lines left out, and added lines. [recipe] is
/// that of the cooking (`cookedRecipe`), and [omitted] as in
/// [cookingStartedWithout]. A line it started without that is no longer out
/// ([cookingLineIsOut]) is added. The recipe lines of [run] keep the texts the
/// cooking started with, so a deleted Fassung needs no other source.
RecipeDifference cookingDifference(
  PreparedMeal recipe,
  CookRun run, {
  Set<int> omitted = const {},
}) {
  final rests = {for (final line in run.lines) cookRestLineId(line.id)};
  final startedWithout = cookingStartedWithout(recipe, run, omitted: omitted);
  final ignoredByRecipe = cookingIgnoredByRecipe(recipe, run, omitted: omitted);
  bool startedWith(CookRunLine line) =>
      line.origin == CookLineOrigin.recipe && !startedWithout.contains(line.id);
  final basePortions = max(1, run.basePortions);
  return recipeDifference(
    original: recipe.copyWith(
      totalPortions: basePortions,
      recipeIngredients: [
        for (final line in run.lines)
          if (startedWith(line)) line.text,
      ],
      recipeInstructions: const [],
    ),
    portions: run.portions,
    lines: [
      for (final line in run.lines)
        if (!rests.contains(line.id) &&
            !cookingLineIsOut(
              run,
              line,
              startedWithout: startedWithout.contains(line.id),
              ignoredByRecipe: ignoredByRecipe.contains(line.id),
            ))
          if (line.origin == CookLineOrigin.recipe)
            RecipeDifferenceLine(
              text: scaleRecipeLine(line.text, run.portions / basePortions),
              original: startedWith(line) ? line.text : null,
              food: run.swapOf(line.id),
              // A line whose rest is bought takes less on purpose.
              amount: run.lineOf(cookRestLineId(line.id)) != null
                  ? null
                  : _ownAmount(run, line),
            )
          else
            RecipeDifferenceLine(text: line.text, original: null),
    ],
    steps: const [],
    tolerance: 0,
  );
}

({double quantity, TemplateIngredientUnit unit})? _ownAmount(
  CookRun run,
  CookRunLine line,
) {
  final amount = line.amountAt(run.portions);
  if (amount == null) return null;
  return (
    quantity: amount,
    unit:
        recipeLineAmount(line.text)?.unit ??
        line.amountUnit ??
        TemplateIngredientUnit.gram,
  );
}
