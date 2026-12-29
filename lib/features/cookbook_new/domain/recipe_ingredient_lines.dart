import 'package:meta/meta.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';

/// One line of a recipe in the editor: its text and the rough weight of an
/// ingredient line.
@immutable
class RecipeEditorLine {
  /// Creates a line with [text].
  const new({required this.text, this.weight});

  /// The line as it reads now.
  final String text;

  /// The rough weight of the whole ingredient line; `null` without one.
  final RecipeLineWeight? weight;
}

/// The estimate of a recipe and whether it fits the recipe's lines.
extension RecipeIngredientLines on PreparedMeal {
  /// The recipe with the AI's [estimate] and its [weights], one per
  /// ingredient line in order (`null` for a line it gave none). A weight the
  /// cook typed stays; every other line takes the AI's weight. Lines with the
  /// same text share one weight, since the recipe keeps them by text: the
  /// last answer for that text.
  PreparedMeal withRecipeEstimate(
    RecipeEstimate estimate,
    List<RecipeLineWeight?> weights,
  ) => copyWith(
    recipeEstimate: estimate,
    recipeLineWeights: {
      for (final (index, line) in recipeIngredients.indexed)
        line: ?switch (recipeLineWeights[line]) {
          final typed? when typed.isFromUser => typed,
          _ => weights.elementAtOrNull(index),
        },
    },
  );

  /// Whether the recipe has ingredient lines without an [recipeEstimate]
  /// made from them for its portions.
  bool get needsRecipeEstimate =>
      recipeIngredients.isNotEmpty && fittingRecipeEstimate == null;

  /// Whether the [fittingRecipeEstimate] has only the values of a portion and
  /// none per ingredient line, as one made up to app 3.11.1. It still counts
  /// until a new one takes its place.
  bool get lacksLineNutrition => switch (fittingRecipeEstimate) {
    final estimate? => estimate.lines == null,
    null => false,
  };

  /// What an estimate of the recipe is made for: its id, portions, and
  /// ingredient lines. A changed line or portion count is a new key.
  String get recipeEstimateKey =>
      '$id|$totalPortions|${recipeLinesKey(recipeIngredients)}';

  /// [recipeEstimateKey] of this recipe as the Fassung [versionId] has it,
  /// or as it is saved for `null`.
  String estimateKeyOf(String? versionId) =>
      [?versionId, recipeEstimateKey].join('|');

  /// The [recipeEstimate] while it fits the ingredient lines and portions;
  /// `null` before it comes and after they change.
  RecipeEstimate? get fittingRecipeEstimate => switch (recipeEstimate) {
    final estimate? when estimate.isFor(recipeIngredients, totalPortions) =>
      estimate,
    _ => null,
  };
}

/// The weights the recipe keeps for [lines], by line text. Lines with the
/// same text share one weight: the cook's over the AI's, else the last one.
Map<String, RecipeLineWeight> recipeLineWeightsOf(
  List<RecipeEditorLine> lines,
) {
  final weights = <String, RecipeLineWeight>{};
  for (final line in lines) {
    final kept = line.weight;
    if (kept != null &&
        (kept.isFromUser || !(weights[line.text]?.isFromUser ?? false))) {
      weights[line.text] = kept;
    }
  }
  return weights;
}
