import 'dart:math' show max;

import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/last_time_parts.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference_reading.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// "Wie letztes Mal" of [original] as the cooking [run] started with it. The
/// run's lines are what it cooks, so its lines, steps, and portions show and
/// no answer of the recipe page is needed. The [original] gives the line
/// weights, amount conversions, and step assignment by place, and [last], the
/// cooking it started from, the values of a portion, the lines it started
/// without, and the portions its step texts are written for.
LastTimeRecipe runningLastTime(
  PreparedMeal original,
  CookRun run,
  RecipeLastCook last,
) {
  final originals = original.recipeIngredients;
  final lines = [
    for (final line in run.lines)
      if (line.origin == CookLineOrigin.recipe) line,
  ];
  final texts = [for (final line in lines) line.text];
  final places = recipeOriginalPlaces([
    for (final line in lines) run.originalOf(line.id),
  ], originals);
  // A record of a meal saved into the Kochbuch names no line of a recipe.
  final recorded = last.lines.any((line) => line.index != null)
      ? last.lines
      : const <RecipeLastCookLine>[];
  // What the cooking started with is what [last] says, not what the cook has
  // decided since.
  Set<String> idsOf(RecipeLastCookLineState state) => {
    for (final (place, line) in recorded.indexed)
      if (line.state == state) cookRecipeLineId(place),
  };
  final leftLastTime = idsOf(RecipeLastCookLineState.omitted);
  final tookLastTime = idsOf(RecipeLastCookLineState.taken);
  final omitted = {
    for (final (index, line) in lines.indexed)
      if (leftLastTime.contains(line.id)) index,
  };
  final content = recipeVersionContent(
    base: original,
    lines: [
      for (final (index, text) in texts.indexed)
        RecipeVersionLineEdit(
          text: text,
          baseIndex: places[index],
          factor: lastTimeFactor(originals, places[index], text),
        ),
    ],
    steps: run.steps,
    portions: run.basePortions,
  );
  final ignored = original.ignoredRecipeIngredients.toSet();
  final textPortions = last.basePortions ?? max(1, original.totalPortions);
  return LastTimeRecipe(
    original: original,
    version: lastTimeVersion(
      original.id,
      last.cookedAt,
      content,
      estimate:
          lastTimeEstimate(last, content.ingredients, run.basePortions) ??
          content.estimate,
      ignored: lastTimeIgnored(
        texts,
        (index) =>
            omitted.contains(index) ||
            (!tookLastTime.contains(lines[index].id) &&
                places[index] != null &&
                ignored.contains(originals[places[index]!])),
      ),
    ),
    difference: recipeDifference(
      original: original,
      portions: run.basePortions,
      lines: [
        for (final (index, text) in texts.indexed)
          if (!omitted.contains(index))
            RecipeDifferenceLine(
              text: text,
              original: places[index] == null
                  ? null
                  : originals[places[index]!],
            ),
      ],
      steps: run.steps,
      tolerance: lastTimeTolerance,
    ),
    cookingId: last.cookingId,
    cookedPortions: last.runPortions ?? textPortions,
    textPortions: textPortions,
    omitted: omitted,
  );
}
