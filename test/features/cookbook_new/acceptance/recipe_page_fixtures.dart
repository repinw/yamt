// Fixtures of the widget tests of the recipe page (#1028, step 4). The values
// are chosen so that every shown number is whole: per portion the Original
// has 400 kcal, 40 g protein, 20 g carbs, and 10 g fat (the macros are a
// tenth, a twentieth, and a fortieth of the kcal, as `estimateOf` makes them).
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import 'shown_harness.dart';

/// The kcal of the five lines of the Original, 1600 in all: 400 per portion.
const pageValues = [800.0, 480.0, 160.0, 120.0, 40.0];

/// The lines of "Mit Hähnchenhack": the Rinderhack swapped, the Kümmel gone.
const haehnchenLines = [
  '500 g Hähnchenhack',
  '800 g Spitzkohl',
  '200 g Möhren',
  '1 Zwiebel',
];

/// 800 kcal for 4 portions: 200 per portion, 20 g E, 10 g KH, 5 g F.
const haehnchenValues = [480.0, 200.0, 80.0, 40.0];

/// The Original with the estimate of [pageValues] (or none, or only per
/// portion).
PreparedMeal pageOriginal({
  bool hasEstimate = true,
  bool hasLineValues = true,
  int stepCount = 3,
  int portions = 4,
}) {
  final base = originalRecipe(
    hasEstimate: hasEstimate,
    stepCount: stepCount,
    portions: portions,
  );
  if (!hasEstimate) return base;
  return base.copyWith(
    recipeEstimate: estimateOf(
      originalLines,
      portions,
      values: hasLineValues ? pageValues : null,
      kcalPerPortion: hasLineValues ? null : 400,
    ),
  );
}

/// "Mit Hähnchenhack": the Original's steps, 4 portions, its own estimate.
RecipeVersion haehnchen({
  String id = 'v-haehnchen',
  DateTime? createdAt,
  bool estimated = true,
  List<String>? steps,
  List<String> lines = haehnchenLines,
  String name = 'Mit Hähnchenhack',
}) {
  final base = originalRecipe().copyWith(
    recipeIngredients: lines,
    recipeInstructions: steps ?? originalSteps,
    ignoredRecipeIngredients: const <String>[],
    recipeEstimate: estimated
        ? estimateOf(lines, 4, values: haehnchenValues)
        : null,
    recipeAiAssignment: null,
  );
  return versionOf(
    base,
    id: id,
    name: name,
    createdAt: createdAt,
    originals: [lineHack, lineKohl, lineMoehren, lineZwiebel],
  );
}

/// "Mit Reis" for 6 portions with the Original's steps; 283 kcal per portion.
RecipeVersion reis({DateTime? createdAt, List<String>? steps}) {
  final base = originalRecipe().copyWith(
    recipeIngredients: reisLines,
    recipeInstructions: steps ?? originalSteps,
    totalPortions: 6,
    remainingPortions: 6,
    ignoredRecipeIngredients: const <String>[],
    recipeEstimate: estimateOf(reisLines, 6, values: reisValues),
    recipeAiAssignment: null,
  );
  return versionOf(
    base,
    id: 'v-reis',
    name: 'Mit Reis',
    createdAt: createdAt,
    originals: [null, ...originalLines],
  );
}

/// A cooking of the Original in which every line is left out: nothing is open
/// and nothing is to assign.
CookRun settledRun({CookRunStep step = CookRunStep.assign}) => runOf(
  originalLines,
  settle: {
    for (var i = 0; i < originalLines.length; i++) i: const LineIgnored(),
  },
).copyWith(step: step);

/// [run] whose line [index] takes [amount] of its unit for the run's portions.
CookRun withOwnAmount(CookRun run, int index, int amount) => run.copyWith(
  lines: [
    for (final (i, line) in run.lines.indexed)
      if (i == index)
        CookRunLine(
          id: line.id,
          text: line.text,
          origin: line.origin,
          conversion: line.conversion,
          amount: amount,
          amountPortions: run.portions,
          amountUnit: null,
          settlement: line.settlement,
          weighed: line.weighed,
          potId: line.potId,
          addedItemIds: line.addedItemIds,
        )
      else
        line,
  ],
);
