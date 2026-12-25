import 'package:collection/collection.dart';
import 'package:yamt/features/cookbook_new/domain/cooking_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference_reading.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';
import 'package:yamt/features/cookbook_new/domain/running_last_time.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/domain/cooking_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// What a finished cooking can be kept as.
typedef CookingKeep = ({
  /// The Original.
  PreparedMeal recipe,

  /// What the cooking changed against what it started with.
  List<RecipeDifferencePart> changes,

  /// The new Fassung.
  RecipeVersionContent content,

  /// What the new Fassung changes against the Original.
  RecipeDifference difference,
});

/// What the finished [run] of [recipe] can be kept as, started with [version]
/// or, for "Wie letztes Mal", with [last]. `null` when it changed nothing, or
/// when the new Fassung would be the Original.
CookingKeep? cookingKeep({
  required CookRun run,
  required PreparedMeal recipe,
  required RecipeVersion? version,
  required RecipeLastCook? last,
}) {
  final lastTime = last == null ? null : runningLastTime(recipe, run, last);
  // A deleted Fassung leaves the lines the cooking started with.
  final started = lastTime?.version ?? version;
  final cooked = started?.applyTo(recipe) ?? recipe;
  final places = lastTime?.omitted ?? const <int>{};
  final leftOut = cookingStartedWithout(cooked, run, omitted: places);
  final recipeLines = [
    for (final line in run.lines)
      if (line.origin == CookLineOrigin.recipe) line,
  ];
  final omitted = {for (final place in places) recipeLines[place].id};
  final lines = cookingLines(
    run,
    leftOut: leftOut,
    ignoredByRecipe: cookingIgnoredByRecipe(cooked, run, omitted: places),
  );
  final changes = cookingParts(lines);
  if (changes.isEmpty) return null;
  // A line that the last cooking left out and that stays out is gone.
  final content = _content(run, recipe, cooked, lines, leftOut, omitted);
  final difference = recipeContentDifference(
    recipe,
    portions: content.portions,
    ingredients: content.ingredients,
    originals: content.originals,
    steps: content.steps,
  );
  if (difference.parts.isEmpty && !difference.stepsChanged) return null;
  return (
    recipe: recipe,
    changes: changes,
    content: content,
    difference: difference,
  );
}

// What the cooking started with, with its changes. The AI is never asked for
// its values, and for the steps only when a food changed.
RecipeVersionContent _content(
  CookRun run,
  PreparedMeal recipe,
  PreparedMeal cooked,
  List<CookingLine> lines,
  Set<String> leftOut,
  Set<String> omitted,
) {
  final started = [
    for (final line in run.lines)
      if (line.origin == CookLineOrigin.recipe) line,
  ];
  // Left out from the start and still not in the pot: it stays as it was.
  bool staysOut(CookingLine entry) =>
      entry.started == null &&
      entry.ended == null &&
      leftOut.contains(entry.line.id) &&
      !omitted.contains(entry.line.id);
  final base = cooked.copyWith(
    totalPortions: run.basePortions,
    recipeIngredients: [for (final line in started) line.text],
    recipeInstructions: run.steps,
    ignoredRecipeIngredients: [
      for (final entry in lines)
        if (staysOut(entry)) entry.line.text,
    ],
  );
  final edits = [
    for (final entry in lines)
      if (entry.ended ??
              (staysOut(entry) ? cookingLineAtPortions(run, entry.line) : null)
          case final text?)
        RecipeVersionLineEdit(
          text: text,
          baseIndex: _placeOf(started, entry.line),
          factor: entry.swap == null ? _factor(run, entry.line, text) : null,
        ),
  ];
  final content = recipeVersionContent(
    base: base,
    lines: edits,
    steps: run.steps,
    portions: run.portions,
    baseOriginals: [
      for (final line in started)
        lines.firstWhereOrNull((entry) => entry.line.id == line.id)?.original,
    ],
  );
  final foodsChanged = edits.any(
    (edit) => edit.baseIndex == null || edit.factor == null,
  );
  return RecipeVersionContent(
    portions: content.portions,
    ingredients: content.ingredients,
    originals: _withOriginals(content, recipe),
    steps: content.steps,
    ignoredIngredients: content.ignoredIngredients,
    lineWeights: content.lineWeights,
    amountConversions: content.amountConversions,
    estimate: content.estimate,
    assignment: content.assignment,
    needsEstimate: false,
    needsAssignment: content.needsAssignment && foodsChanged,
  );
}

int? _placeOf(List<CookRunLine> started, CookRunLine line) {
  final place = started.indexWhere((other) => other.id == line.id);
  return place < 0 ? null : place;
}

double _factor(CookRun run, CookRunLine line, String text) {
  final before = recipeLineAmount(line.text)?.quantity;
  final after = recipeLineAmount(text)?.quantity;
  return before == null || after == null || before == 0
      ? run.portions / run.basePortions
      : after / before;
}

// The added lines that are a food of the Original again, such as one a Fassung
// had left out, belong to the Original's line that no other line has.
List<String?> _withOriginals(
  RecipeVersionContent content,
  PreparedMeal recipe,
) {
  final originals = [...content.originals];
  for (final (at, original) in originals.indexed) {
    if (original != null) continue;
    final food = recipeLineComparedFood(content.ingredients[at]);
    originals[at] = recipe.recipeIngredients.firstWhereOrNull(
      (text) =>
          !originals.contains(text) &&
          recipeLineSameWords(recipeLineComparedFood(text), food),
    );
  }
  return originals;
}
