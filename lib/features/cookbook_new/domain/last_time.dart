import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/cookbook_new/domain/last_time_parts.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference_reading.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// What the cook answered about the lines of "Wie letztes Mal" that ask when
/// the portions change, by their place: those that keep their amount, and
/// those that take the Original's.
typedef LastTimeAnswers = ({Set<int> kept, Set<int> original});

/// No answer yet.
const LastTimeAnswers noLastTimeAnswers = (kept: {}, original: {});

/// A line that asks "Letztes Mal 850 g bei 6 Portionen. So lassen?": its
/// amount then, and the Original's for the shown portions.
typedef LastTimeQuestion = ({String amount, String originalAmount});

/// "Wie letztes Mal": what the last cooking of a recipe gave, for the portions
/// asked for.
@immutable
class LastTimeRecipe {
  /// Creates it.
  const new({
    required this.original,
    required this.version,
    required this.difference,
    required this.cookingId,
    required this.cookedPortions,
    required this.textPortions,
    this.asCooked = true,
    this.omitted = const <int>{},
    this.questions = const <int, LastTimeQuestion>{},
  });

  /// The stored recipe, the Original.
  final PreparedMeal original;

  /// The lines, steps, and portions as a Fassung with the id
  /// [lastCookVersionId]. It is not stored and has no name.
  final RecipeVersion version;

  /// What it changes against the Original.
  final RecipeDifference difference;

  /// The id of the last cooking.
  final String cookingId;

  /// The portions of the last cooking.
  final int cookedPortions;

  /// The portions that the amounts in the step texts are written for.
  final int textPortions;

  /// Whether every line that counts takes per portion what it took in the last
  /// cooking, so that the cooking's values hold for a portion. It does not
  /// after "Original: 500 g", nor while a line keeps its amount at other
  /// portions than cooked.
  final bool asCooked;

  /// The places of the lines that the last cooking left out.
  final Set<int> omitted;

  /// The lines that ask what to take, by their place.
  final Map<int, LastTimeQuestion> questions;
}

/// "Wie letztes Mal" of [original] from its last cooking [last] for
/// [portions], the cooked ones for `null`. A line that took what the Original
/// takes is computed from the Original; one that took 10 % more or less keeps
/// its amount until [answers] says otherwise, and asks at other portions than
/// cooked. A record without any line of a recipe, such as of a meal saved
/// into the Kochbuch, reads as the Original.
LastTimeRecipe lastTimeRecipe(
  PreparedMeal original,
  RecipeLastCook last, {
  int? portions,
  LastTimeAnswers answers = noLastTimeAnswers,
}) {
  final originalPortions = max(1, original.totalPortions);
  final textPortions = last.basePortions ?? originalPortions;
  final cooked = last.runPortions ?? textPortions;
  final shown = portions ?? cooked;
  final lines = last.lines.any((line) => line.index != null)
      ? last.lines
      : const <RecipeLastCookLine>[];
  final originals = original.recipeIngredients;
  final places = lines.isEmpty
      ? [for (final (index, _) in originals.indexed) index]
      : lastTimePlaces(originals, lines);
  final texts = <String>[];
  final omitted = <int>{};
  final questions = <int, LastTimeQuestion>{};
  if (lines.isEmpty) {
    texts.addAll([
      for (final line in originals)
        scaleRecipeLine(line, shown / originalPortions),
    ]);
  }
  for (final (index, line) in lines.indexed) {
    final then = lastTimeLineText(line, cooked / textPortions);
    final place = places[index];
    final isOmitted = line.state == RecipeLastCookLineState.omitted;
    if (isOmitted) omitted.add(index);
    if (shown == cooked && !isOmitted) {
      texts.add(then);
      continue;
    }
    if (place == null) {
      texts.add(scaleRecipeLine(then, shown / cooked));
      continue;
    }
    String originalAt(int count) =>
        scaleRecipeLine(originals[place], count / originalPortions);
    final asOriginal = lastTimeOriginalLine(originalAt(shown), then);
    if (isOmitted ||
        answers.original.contains(index) ||
        !lastTimeDiffers(then, originalAt(cooked))) {
      texts.add(asOriginal);
      continue;
    }
    texts.add(then);
    final amount = readRecipeLineAmount(then)?.full;
    final originalAmount = readRecipeLineAmount(asOriginal)?.full;
    if (amount != null &&
        originalAmount != null &&
        !answers.kept.contains(index)) {
      questions[index] = (amount: amount, originalAmount: originalAmount);
    }
  }
  final steps = last.steps.isEmpty ? original.recipeInstructions : last.steps;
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
    steps: steps,
    portions: shown,
  );
  final ignored = original.ignoredRecipeIngredients.toSet();
  final left = [
    for (final (index, text) in texts.indexed)
      if (!omitted.contains(index)) (text: text, place: places[index]),
  ];
  final asCooked = lines.indexed.every(
    (entry) =>
        omitted.contains(entry.$1) ||
        entry.$2.state == RecipeLastCookLineState.notWeighed ||
        !lastTimeDiffers(
          texts[entry.$1],
          scaleRecipeLine(
            lastTimeLineText(entry.$2, cooked / textPortions),
            shown / cooked,
          ),
        ),
  );
  return LastTimeRecipe(
    original: original,
    version: lastTimeVersion(
      original.id,
      last.cookedAt,
      content,
      estimate:
          lastTimeEstimate(last, content.ingredients, shown) ??
          content.estimate,
      ignored: lastTimeIgnored(
        texts,
        (index) =>
            omitted.contains(index) ||
            (lines.elementAtOrNull(index)?.state !=
                    RecipeLastCookLineState.taken &&
                places[index] != null &&
                ignored.contains(originals[places[index]!])),
      ),
    ),
    difference: recipeDifference(
      original: original,
      portions: shown,
      lines: [
        for (final (:text, :place) in left)
          RecipeDifferenceLine(
            text: text,
            original: place == null ? null : originals[place],
          ),
      ],
      steps: steps,
      tolerance: lastTimeTolerance,
    ),
    cookingId: last.cookingId,
    cookedPortions: cooked,
    textPortions: textPortions,
    asCooked: asCooked,
    omitted: omitted,
    questions: questions,
  );
}

/// [content] as the version "Wie letztes Mal" of the recipe [recipeId], cooked
/// at [cookedAt].
RecipeVersion lastTimeVersion(
  String recipeId,
  DateTime cookedAt,
  RecipeVersionContent content, {
  required RecipeEstimate? estimate,
  List<String>? ignored,
}) => RecipeVersion(
  id: lastCookVersionId,
  recipeId: recipeId,
  name: '',
  createdAt: cookedAt,
  updatedAt: cookedAt,
  portions: content.portions,
  ingredients: content.ingredients,
  originals: content.originals,
  steps: content.steps,
  ignoredIngredients: ignored ?? content.ignoredIngredients,
  lineWeights: content.lineWeights,
  amountConversions: content.amountConversions,
  estimate: estimate,
  assignment: content.assignment,
);

/// The ignored texts of [lines] of which [isLeftOut] says which are left out.
/// A text that one of its lines cooks is none: a text cannot say which of two
/// equal lines is meant ([LastTimeRecipe.omitted] does).
List<String> lastTimeIgnored(
  List<String> lines,
  bool Function(int place) isLeftOut,
) {
  final cooked = {
    for (final (place, text) in lines.indexed)
      if (!isLeftOut(place)) text,
  };
  return [
    for (final (place, text) in lines.indexed)
      if (isLeftOut(place) && !cooked.contains(text)) text,
  ];
}
