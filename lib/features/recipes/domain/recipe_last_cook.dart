import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

part 'recipe_last_cook.g.dart';

/// What became of a recipe line in a cooking.
enum RecipeLastCookLineState {
  /// A food of the Vorrat was taken for it, weighed or not.
  taken,

  /// Left out of the cooking.
  omitted,

  /// "Zählt nicht mit", such as salt: it went into the food, but it takes
  /// nothing and is not weighed.
  @JsonValue('not_weighed')
  notWeighed,
}

/// One meal that a cooking made.
@immutable
@JsonSerializable(
  fieldRename: FieldRename.snake,
  disallowUnrecognizedKeys: true,
)
class RecipeLastCookMeal {
  /// Creates the meal. Throws an [ArgumentError] for [portions] below 1.
  new({required this.mealId, required this.portions, required this.inPieces}) {
    if (portions < 1) {
      throw ArgumentError.value(portions, 'portions', 'must be at least 1');
    }
  }

  /// Reads a meal.
  factory fromJson(Map<String, dynamic> json) =>
      _$RecipeLastCookMealFromJson(json);

  /// The meal in the Vorrat.
  @JsonKey(required: true)
  final String mealId;

  /// Its portions, or its pieces when [inPieces].
  @JsonKey(required: true)
  final int portions;

  /// Whether it is eaten in pieces.
  @JsonKey(required: true)
  final bool inPieces;

  /// The stored form.
  Map<String, dynamic> toJson() => _$RecipeLastCookMealToJson(this);
}

/// One line of a cooking. A line that the cook added to the recipe has no
/// [index].
@immutable
@JsonSerializable(
  fieldRename: FieldRename.snake,
  disallowUnrecognizedKeys: true,
  includeIfNull: false,
)
class RecipeLastCookLine {
  /// Creates the line.
  const new({
    required this.text,
    this.index,
    this.amount,
    this.unit,
    this.food,
    this.state,
    this.original,
    this.swappedTo,
  });

  /// Reads a line. Throws a [FormatException] when only one of [amount] and
  /// [unit] is set.
  factory fromJson(Map<String, dynamic> json) {
    final line = _$RecipeLastCookLineFromJson(json);
    if ((line.amount == null) != (line.unit == null)) {
      throw FormatException('Line has amount ${line.amount} ${line.unit}.');
    }
    return line;
  }

  /// The line as it was written.
  @JsonKey(required: true)
  final String text;

  /// The place of a recipe line in the recipe, from 1.
  final int? index;

  /// The amount taken, only when it differs from the recipe's.
  final int? amount;

  /// The unit of [amount].
  @JsonKey(fromJson: _readUnit, toJson: _writeUnit)
  final TemplateIngredientUnit? unit;

  /// The name of the food taken for the line.
  final String? food;

  /// What became of the line; `null` while it was not settled.
  final RecipeLastCookLineState? state;

  /// The line of the Original recipe that this line belongs to; `null` when
  /// the Original has none.
  final String? original;

  /// The new name of the ingredient after "Austauschen"; `null` when nothing
  /// was swapped.
  final String? swappedTo;

  /// The stored form.
  Map<String, dynamic> toJson() => _$RecipeLastCookLineToJson(this);
}

/// What the last cooking of one version of a recipe gave.
@immutable
@JsonSerializable(
  fieldRename: FieldRename.snake,
  explicitToJson: true,
  disallowUnrecognizedKeys: true,
)
class RecipeLastCook {
  /// Creates the record. Throws an [ArgumentError] without [meals] or for
  /// [runPortions] or [basePortions] below 1.
  new({
    required this.recipeId,
    required this.versionId,
    required this.cookedAt,
    required this.cookingId,
    required this.runPortions,
    required this.meals,
    required this.total,
    required this.lines,
    this.steps = const <String>[],
    this.basePortions,
  }) {
    if (meals.isEmpty) {
      throw ArgumentError.value(meals, 'meals', 'must not be empty');
    }
    if (runPortions case final portions? when portions < 1) {
      throw ArgumentError.value(portions, 'runPortions', 'must be at least 1');
    }
    if (basePortions case final portions? when portions < 1) {
      throw ArgumentError.value(portions, 'basePortions', 'must be at least 1');
    }
  }

  /// Reads a record. Anything unknown in it is an error.
  factory fromJson(Map<String, dynamic> json) => _$RecipeLastCookFromJson(json);

  /// The recipe.
  @JsonKey(required: true)
  final String recipeId;

  /// The version cooked; `null` is the original.
  @JsonKey(includeIfNull: false)
  final String? versionId;

  /// When the cooking ended.
  @JsonKey(required: true)
  final DateTime cookedAt;

  /// The cooking.
  @JsonKey(required: true)
  final String cookingId;

  /// The portions cooked for; `null` without a planned number, as in free
  /// cooking.
  @JsonKey(includeIfNull: false)
  final int? runPortions;

  /// The meals the cooking made.
  @JsonKey(required: true)
  final List<RecipeLastCookMeal> meals;

  /// The nutrients of the whole cooking; unknown ones are `null`.
  @JsonKey(required: true, fromJson: _readNutrition, toJson: _writeNutrition)
  final NutritionFacts total;

  /// The lines of the cooking.
  @JsonKey(required: true)
  final List<RecipeLastCookLine> lines;

  /// The instructions cooked by; empty without any, as in free cooking.
  @JsonKey(required: true, disallowNullValue: true)
  final List<String> steps;

  /// The portions that the amounts in the texts of the recipe lines are
  /// written for; an added line reads as written. In free cooking the portions
  /// its meals make. `null` when the record names none.
  @JsonKey(includeIfNull: false)
  final int? basePortions;

  /// The stored form.
  Map<String, dynamic> toJson() => _$RecipeLastCookToJson(this);

  /// The nutrients of one portion of the recipe: a single meal in portions
  /// divides by its own, anything else by the portions cooked for. Without
  /// those it divides like the recipe saved from it, by the meals' portions.
  NutritionFacts get perPortion {
    final portions = switch (meals) {
      [final only] when !only.inPieces || runPortions == null => only.portions,
      _ => runPortions ?? meals.map((meal) => meal.portions).sum,
    };
    return total.scaled(1 / portions);
  }

  /// This record as that of the version [versionId], which was kept from the
  /// cooking: the same cooking with the same meals, values, and time.
  RecipeLastCook keptAs(String versionId) =>
      _copy(versionId: versionId, meals: meals);

  RecipeLastCook _copy({
    required String? versionId,
    required List<RecipeLastCookMeal> meals,
  }) => RecipeLastCook(
    recipeId: recipeId,
    versionId: versionId,
    cookedAt: cookedAt,
    cookingId: cookingId,
    runPortions: runPortions,
    meals: meals,
    total: total,
    lines: lines,
    steps: steps,
    basePortions: basePortions,
  );

  /// This record after the meal [mealId] was shared anew into [portions];
  /// `null` when it is not the only meal of the cooking.
  RecipeLastCook? sharedInto({required String mealId, required int portions}) {
    if (meals case [final only] when only.mealId == mealId) {
      return _copy(
        versionId: versionId,
        meals: [
          RecipeLastCookMeal(
            mealId: mealId,
            portions: portions,
            inPieces: only.inPieces,
          ),
        ],
      );
    }
    return null;
  }
}

/// The `CookRun.versionId` of a cooking that started from "Wie letztes Mal".
const lastCookVersionId = 'last-cook';

TemplateIngredientUnit? _readUnit(String? code) => code == null
    ? null
    : TemplateIngredientUnit.values.firstWhere(
        (unit) => unit.code == code,
        orElse: () => throw FormatException('Unknown unit: $code'),
      );

String? _writeUnit(TemplateIngredientUnit? unit) => unit?.code;

const Map<Nutrient, String> _nutrientKeys = {
  Nutrient.kcal: 'kcal',
  Nutrient.fat: 'fat',
  Nutrient.saturatedFat: 'saturated_fat',
  Nutrient.polyunsaturatedFat: 'polyunsaturated_fat',
  Nutrient.carbs: 'carbs',
  Nutrient.sugar: 'sugar',
  Nutrient.fiber: 'fiber',
  Nutrient.protein: 'protein',
  Nutrient.salt: 'salt',
};

NutritionFacts _readNutrition(Map<String, dynamic> json) {
  if (json.keys.any((key) => !_nutrientKeys.containsValue(key))) {
    throw FormatException('Unknown nutrient: ${json.keys.join(', ')}');
  }
  double? read(Nutrient nutrient) =>
      (json[_nutrientKeys[nutrient]] as num?)?.toDouble();
  return NutritionFacts(
    kcal: read(Nutrient.kcal),
    fat: read(Nutrient.fat),
    saturatedFat: read(Nutrient.saturatedFat),
    polyunsaturatedFat: read(Nutrient.polyunsaturatedFat),
    carbs: read(Nutrient.carbs),
    sugar: read(Nutrient.sugar),
    fiber: read(Nutrient.fiber),
    protein: read(Nutrient.protein),
    salt: read(Nutrient.salt),
  );
}

Map<String, dynamic> _writeNutrition(NutritionFacts facts) => {
  for (final MapEntry(key: nutrient, value: key) in _nutrientKeys.entries)
    key: ?nutrient.of(facts),
};
