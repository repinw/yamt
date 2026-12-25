import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';

part 'recipe_version.g.dart';

/// The cook's own version ("Fassung") of a recipe: its ingredient lines,
/// steps, and portions, and what belongs to them. The name and the photo of
/// the recipe hold for every version, so a version has neither.
@immutable
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RecipeVersion {
  /// Creates the version [id] of the recipe [recipeId].
  const new({
    required this.id,
    required this.recipeId,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.portions,
    required this.ingredients,
    required this.originals,
    required this.steps,
    required this.ignoredIngredients,
    required this.lineWeights,
    required this.amountConversions,
    this.estimate,
    this.assignment,
  });

  /// Creates a [RecipeVersion] from json.
  factory fromJson(Map<String, dynamic> json) => _$RecipeVersionFromJson(json);

  /// The id of the version.
  final String id;

  /// The id of the recipe it belongs to.
  final String recipeId;

  /// The name of the version, such as "Mit Hähnchenhack".
  final String name;

  /// When the version was made.
  final DateTime createdAt;

  /// When the cook last changed it.
  final DateTime updatedAt;

  /// The portions its lines are written for.
  final int portions;

  /// The ingredient lines.
  final List<String> ingredients;

  /// For each ingredient line the text of the Original's line it comes from,
  /// `null` for an added line. The text, not the index, because app 3.11.1 may
  /// still change the Original.
  final List<String?> originals;

  /// The preparation steps.
  final List<String> steps;

  /// The ingredient lines that are left out before cooking.
  final List<String> ignoredIngredients;

  /// The rough weight of each ingredient line, by line text.
  final Map<String, RecipeLineWeight> lineWeights;

  /// The amount conversions of the ingredient lines, by line text.
  final Map<String, RecipeIngredientAmountConversion> amountConversions;

  /// The AI's estimate of the version; `null` until there is one.
  @JsonKey(includeIfNull: false)
  final RecipeEstimate? estimate;

  /// The AI's step assignment of the version; `null` until there is one.
  @JsonKey(includeIfNull: false)
  final RecipeAiAssignment? assignment;

  /// [recipe] as this version has it: its name, photo, link, and line icons
  /// with the content of the version. A value the version lacks stays empty,
  /// also when [recipe] has one.
  PreparedMeal applyTo(PreparedMeal recipe) => recipe.copyWith(
    totalPortions: portions,
    remainingPortions: portions,
    recipeIngredients: ingredients,
    recipeInstructions: steps,
    ignoredRecipeIngredients: ignoredIngredients,
    recipeLineWeights: lineWeights,
    recipeIngredientAmountConversions: amountConversions,
    recipeEstimate: estimate,
    recipeAiAssignment: assignment,
  );

  /// The version with the [name], changed at [updatedAt].
  RecipeVersion renamed(String name, DateTime updatedAt) => RecipeVersion(
    id: id,
    recipeId: recipeId,
    name: name,
    createdAt: createdAt,
    updatedAt: updatedAt,
    portions: portions,
    ingredients: ingredients,
    originals: originals,
    steps: steps,
    ignoredIngredients: ignoredIngredients,
    lineWeights: lineWeights,
    amountConversions: amountConversions,
    estimate: estimate,
    assignment: assignment,
  );

  /// The version with what [change] makes of [recipe] as this version has
  /// it: the estimate, the line weights, and the assignment, which are what
  /// the AI answers. `null` when [change] changes nothing.
  RecipeVersion? withAiAnswers(
    PreparedMeal recipe,
    PreparedMeal? Function(PreparedMeal shown) change,
  ) {
    final answered = change(applyTo(recipe));
    return answered == null
        ? null
        : RecipeVersion(
            id: id,
            recipeId: recipeId,
            name: name,
            createdAt: createdAt,
            updatedAt: updatedAt,
            portions: portions,
            ingredients: ingredients,
            originals: originals,
            steps: steps,
            ignoredIngredients: ignoredIngredients,
            lineWeights: answered.recipeLineWeights,
            amountConversions: amountConversions,
            estimate: answered.recipeEstimate,
            assignment: answered.recipeAiAssignment,
          );
  }

  /// To json.
  Map<String, dynamic> toJson() => _$RecipeVersionToJson(this);

  List<Object?> get _props => [
    id,
    recipeId,
    name,
    createdAt,
    updatedAt,
    portions,
    ingredients,
    originals,
    steps,
    ignoredIngredients,
    lineWeights,
    amountConversions,
    estimate,
    assignment,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeVersion &&
          const DeepCollectionEquality().equals(other._props, _props);

  @override
  int get hashCode => const DeepCollectionEquality().hash(_props);
}

/// The versions of the recipe [recipeId] among [versions], the oldest first.
List<RecipeVersion> recipeVersionsOf(
  Iterable<RecipeVersion> versions,
  String recipeId,
) => versions.where((version) => version.recipeId == recipeId).sorted((a, b) {
  final byAge = a.createdAt.compareTo(b.createdAt);
  return byAge != 0 ? byAge : a.id.compareTo(b.id);
});

/// What [version] changes against its recipe [original]. The cook wrote its
/// amounts, so one counts as changed as soon as it differs.
RecipeDifference recipeVersionDifference(
  PreparedMeal original,
  RecipeVersion version,
) => recipeContentDifference(
  original,
  portions: version.portions,
  ingredients: version.ingredients,
  originals: version.originals,
  steps: version.steps,
);

/// What the content of a version changes against its recipe [original], as
/// [recipeVersionDifference] says it, also before it is saved.
RecipeDifference recipeContentDifference(
  PreparedMeal original, {
  required int portions,
  required List<String> ingredients,
  required List<String?> originals,
  required List<String> steps,
}) => recipeDifference(
  original: original,
  portions: portions,
  lines: [
    for (final (index, text) in ingredients.indexed)
      RecipeDifferenceLine(
        text: text,
        original: originals.elementAtOrNull(index),
      ),
  ],
  steps: steps,
  tolerance: 0,
);
