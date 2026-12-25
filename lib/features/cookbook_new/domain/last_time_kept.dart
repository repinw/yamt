import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/last_time_parts.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference_reading.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';

/// What of "Wie letztes Mal" becomes a Fassung: its lines without those left
/// out.
extension LastTimeKept on LastTimeRecipe {
  /// The Fassung "Bearbeiten" starts from.
  RecipeVersion get withoutOmitted {
    final content = keptContent;
    return lastTimeVersion(
      version.recipeId,
      version.createdAt,
      content,
      estimate: content.estimate,
    );
  }

  /// What "Als Fassung merken" keeps. As cooked ([LastTimeRecipe.asCooked]) it
  /// holds the values of the cooking, so the AI is never asked for them, and
  /// for the steps only when a food is new. Else a portion of it was never
  /// cooked, and it is estimated like any new Fassung.
  RecipeVersionContent get keptContent =>
      asCooked ? _asCooked() : _asEstimated();

  List<int> get _kept => [
    for (var index = 0; index < version.ingredients.length; index++)
      if (!omitted.contains(index)) index,
  ];

  RecipeVersionContent _asEstimated() {
    final places = recipeOriginalPlaces(
      version.originals,
      original.recipeIngredients,
    );
    return recipeVersionContent(
      base: original,
      lines: [
        for (final index in _kept)
          RecipeVersionLineEdit(
            text: version.ingredients[index],
            baseIndex: places[index],
            factor: lastTimeFactor(
              original.recipeIngredients,
              places[index],
              version.ingredients[index],
            ),
          ),
      ],
      steps: version.steps,
      portions: version.portions,
    );
  }

  RecipeVersionContent _asCooked() {
    final content = recipeVersionContent(
      base: version.applyTo(original),
      baseOriginals: version.originals,
      lines: [
        for (final index in _kept)
          RecipeVersionLineEdit(
            text: version.ingredients[index],
            baseIndex: index,
            factor: 1,
          ),
      ],
      steps: version.steps,
      portions: version.portions,
    );
    final foodsChanged = content.originals.indexed.any(
      (line) =>
          line.$2 == null ||
          !recipeLineSameWords(
            recipeLineComparedFood(line.$2!),
            recipeLineComparedFood(content.ingredients[line.$1]),
          ),
    );
    return RecipeVersionContent(
      portions: content.portions,
      ingredients: content.ingredients,
      originals: content.originals,
      steps: content.steps,
      ignoredIngredients: content.ignoredIngredients,
      lineWeights: content.lineWeights,
      amountConversions: content.amountConversions,
      estimate: _estimateFor(
        version.estimate,
        content.ingredients,
        content.portions,
      ),
      assignment: content.assignment,
      needsEstimate: false,
      needsAssignment: content.needsAssignment && foodsChanged,
    );
  }
}

// [estimate] with the key of [lines] and [portions].
RecipeEstimate? _estimateFor(
  RecipeEstimate? estimate,
  List<String> lines,
  int portions,
) => estimate == null
    ? null
    : RecipeEstimate(
        kcal: estimate.kcal,
        protein: estimate.protein,
        carbs: estimate.carbs,
        fat: estimate.fat,
        portions: portions,
        linesKey: recipeLinesKey(lines),
        createdAt: estimate.createdAt,
      );
