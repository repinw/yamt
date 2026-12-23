import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';

/// One ingredient line after the cook's edit.
@immutable
class RecipeVersionLineEdit {
  /// Creates the line [text].
  const new({required this.text, this.baseIndex, this.factor});

  /// The line as it reads now.
  final String text;

  /// The index of the line it was before the edit; `null` for an added line.
  final int? baseIndex;

  /// The new amount divided by the old one, 1 for an unchanged line; for
  /// other portions the factor the line grew by, not one read from the
  /// rounded text. `null` for a line swapped for another food.
  final double? factor;
}

/// What a version holds after an edit, and what the AI has to be asked for it.
@immutable
class RecipeVersionContent {
  /// Creates the content.
  const new({
    required this.portions,
    required this.ingredients,
    required this.originals,
    required this.steps,
    required this.ignoredIngredients,
    required this.lineWeights,
    required this.amountConversions,
    required this.estimate,
    required this.assignment,
    required this.needsEstimate,
    required this.needsAssignment,
  });

  /// The portions the lines are written for.
  final int portions;

  /// The ingredient lines.
  final List<String> ingredients;

  /// The Original's line of each ingredient line (`RecipeVersion.originals`).
  final List<String?> originals;

  /// The preparation steps.
  final List<String> steps;

  /// The ingredient lines that are left out before cooking.
  final List<String> ignoredIngredients;

  /// The rough weight of each ingredient line, by line text.
  final Map<String, RecipeLineWeight> lineWeights;

  /// The amount conversions of the ingredient lines, by line text.
  final Map<String, RecipeIngredientAmountConversion> amountConversions;

  /// The estimate carried over or recomputed; `null` when there is none.
  final RecipeEstimate? estimate;

  /// The step assignment carried over; `null` when there is none.
  final RecipeAiAssignment? assignment;

  /// Whether the AI has to estimate the content.
  final bool needsEstimate;

  /// Whether the AI has to assign the lines to the steps.
  final bool needsAssignment;
}

/// The content of a version that the cook made of [base], a recipe or one of
/// its versions applied to it, with the lines [lines], the [steps], and
/// [portions]. It keeps what still fits of [base], so the AI is asked only
/// for new or swapped lines and changed steps, and for other amounts when the
/// estimate of [base] has no values per line. [baseOriginals] are the
/// `RecipeVersion.originals` of a [base] that is a version; `null` for the
/// recipe, whose lines are the Original's.
RecipeVersionContent recipeVersionContent({
  required PreparedMeal base,
  required List<RecipeVersionLineEdit> lines,
  required List<String> steps,
  required int portions,
  List<String?>? baseOriginals,
}) {
  final originals = baseOriginals ?? base.recipeIngredients;
  final ingredients = [for (final line in lines) line.text];
  // The lines that are still the food they were, with their place in [base].
  final kept = [
    for (final (index, line) in lines.indexed)
      if (line case RecipeVersionLineEdit(:final baseIndex?, :final factor?))
        (
          index: index,
          text: line.text,
          baseIndex: baseIndex,
          before: base.recipeIngredients[baseIndex],
          factor: factor,
        ),
  ];
  final foodsChanged = kept.length != lines.length;
  final estimate = foodsChanged
      ? null
      : _estimate(base, lines, ingredients, portions);
  final assignment = foodsChanged
      ? null
      : _assignment(base, ingredients, steps, {
          for (final line in kept) line.baseIndex: line.index,
        });
  return RecipeVersionContent(
    portions: portions,
    ingredients: ingredients,
    originals: [
      for (final RecipeVersionLineEdit(:baseIndex) in lines)
        if (baseIndex == null) null else originals[baseIndex],
    ],
    steps: steps,
    ignoredIngredients: {
      for (final line in kept)
        if (base.ignoredRecipeIngredients.contains(line.before)) line.text,
    }.toList(),
    lineWeights: recipeLineWeightsOf([
      for (final line in kept)
        RecipeEditorLine(
          text: line.text,
          saved: line.text,
          weight: _scaled(base.recipeLineWeights[line.before], line.factor),
        ),
    ]),
    amountConversions: {
      for (final line in kept)
        line.text.trim():
            ?base.recipeIngredientAmountConversions[line.before.trim()],
    },
    estimate: estimate,
    assignment: assignment,
    needsEstimate: estimate == null && ingredients.isNotEmpty,
    needsAssignment: assignment == null && steps.isNotEmpty,
  );
}

RecipeLineWeight? _scaled(RecipeLineWeight? weight, double factor) =>
    weight == null
    ? null
    : RecipeLineWeight(
        amount: max(1, (weight.amount * factor).round()),
        unit: weight.unit,
        source: weight.source,
      );

/// The estimate of [base] for lines of the same foods: as it is per portion
/// when every amount only grew with the portions, else added up from its
/// values per line. `null` when neither works.
RecipeEstimate? _estimate(
  PreparedMeal base,
  List<RecipeVersionLineEdit> lines,
  List<String> ingredients,
  int portions,
) {
  final old = base.fittingRecipeEstimate;
  if (old == null || ingredients.isEmpty) return null;
  final values = old.lines?.length == base.recipeIngredients.length
      ? old.lines
      : null;
  final growth = portions / max(1, base.totalPortions);
  final onlyPortions =
      lines.length == base.recipeIngredients.length &&
      lines.indexed.every(
        (entry) =>
            entry.$2.baseIndex == entry.$1 &&
            (entry.$2.factor! - growth).abs() < _sameFactor,
      );
  if (!onlyPortions && values == null) return null;
  final scaled = values == null
      ? null
      : [
          for (final line in lines)
            values[line.baseIndex!].scaled(line.factor!),
        ];
  double perPortion(double Function(RecipeLineNutrition) value) =>
      scaled!.map(value).sum / portions;
  return RecipeEstimate(
    kcal: onlyPortions ? old.kcal : perPortion((line) => line.kcal),
    protein: onlyPortions ? old.protein : perPortion((line) => line.protein),
    carbs: onlyPortions ? old.carbs : perPortion((line) => line.carbs),
    fat: onlyPortions ? old.fat : perPortion((line) => line.fat),
    portions: portions,
    linesKey: recipeLinesKey(ingredients),
    createdAt: old.createdAt,
    lines: scaled,
  );
}

/// The step assignment of [base] for the unchanged [steps], with the place
/// each line has now ([places], by its old place). A removed line leaves its
/// steps. `null` when the steps changed or [base] has no fitting assignment.
RecipeAiAssignment? _assignment(
  PreparedMeal base,
  List<String> ingredients,
  List<String> steps,
  Map<int, int> places,
) {
  final old = base.recipeAiAssignment;
  if (old == null ||
      steps.isEmpty ||
      !const ListEquality<String>().equals(steps, base.recipeInstructions) ||
      !old.isFor(base.recipeIngredients, base.recipeInstructions)) {
    return null;
  }
  return RecipeAiAssignment(
    key: recipeAssignmentKey(ingredients, steps),
    steps: [
      for (final step in old.steps)
        RecipeStepAssignment(
          lines: [
            for (final use in step.lines)
              if (places[use.line] case final place?)
                RecipeStepLine(line: place, mention: use.mention),
          ],
        ),
    ],
  );
}

const _sameFactor = 0.001;
