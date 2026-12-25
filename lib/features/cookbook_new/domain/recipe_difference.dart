import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference_reading.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// One ingredient line of what is compared with the Original.
@immutable
class RecipeDifferenceLine {
  /// Creates the line [text] that comes from the Original's line [original].
  const new({
    required this.text,
    required this.original,
    this.food,
    this.amount,
  });

  /// The line, written for the portions that are compared.
  final String text;

  /// The text of the Original's line it comes from; `null` for an added line.
  final String? original;

  /// The food that took the place of the one in [text]; `null` without one.
  final String? food;

  /// What the line takes at the compared portions, in place of the amount in
  /// [text]; `null` without one.
  final ({double quantity, TemplateIngredientUnit unit})? amount;
}

/// One thing that differs from the Original.
@immutable
sealed class RecipeDifferencePart {
  const new();
}

/// [food] takes the place of [originalFood]. The amounts are `null` when they
/// are the same, and one is `null` when its line names none.
class RecipeFoodSwapped extends RecipeDifferencePart {
  /// Creates the swap.
  const new({
    required this.food,
    required this.originalFood,
    this.amount,
    this.originalAmount,
  });

  /// The food now.
  final String food;

  /// The food of the Original.
  final String originalFood;

  /// The amount now, with its unit.
  final String? amount;

  /// The amount of the Original, with its unit.
  final String? originalAmount;

  @override
  bool operator ==(Object other) =>
      other is RecipeFoodSwapped &&
      other.food == food &&
      other.originalFood == originalFood &&
      other.amount == amount &&
      other.originalAmount == originalAmount;

  @override
  int get hashCode => Object.hash(food, originalFood, amount, originalAmount);
}

/// The Original's [food] is left out.
class RecipeFoodRemoved extends RecipeDifferencePart {
  /// Creates the removal of [food].
  const new(this.food);

  /// The food left out.
  final String food;

  @override
  bool operator ==(Object other) =>
      other is RecipeFoodRemoved && other.food == food;

  @override
  int get hashCode => Object.hash(RecipeFoodRemoved, food);
}

/// [food] is new.
class RecipeFoodAdded extends RecipeDifferencePart {
  /// Creates the addition of [food].
  const new(this.food);

  /// The food added.
  final String food;

  @override
  bool operator ==(Object other) =>
      other is RecipeFoodAdded && other.food == food;

  @override
  int get hashCode => Object.hash(RecipeFoodAdded, food);
}

/// The same [food] with another amount.
class RecipeAmountChanged extends RecipeDifferencePart {
  /// Creates the change.
  const new({
    required this.food,
    required this.amount,
    required this.originalAmount,
    required this.unit,
  });

  /// The food.
  final String food;

  /// The amount now; with its unit while [unit] is `null`.
  final String amount;

  /// The amount of the Original; with its unit while [unit] is `null`.
  final String originalAmount;

  /// The unit both amounts have; `null` when they differ or there is none.
  final String? unit;

  @override
  bool operator ==(Object other) =>
      other is RecipeAmountChanged &&
      other.food == food &&
      other.amount == amount &&
      other.originalAmount == originalAmount &&
      other.unit == unit;

  @override
  int get hashCode => Object.hash(food, amount, originalAmount, unit);
}

/// What a recipe as cooked or saved changes against its Original.
@immutable
class RecipeDifference {
  /// Creates the difference.
  const new({
    required this.portions,
    required this.parts,
    required this.stepsChanged,
  });

  /// The portions, when they are not those of the Original.
  final int? portions;

  /// The changed ingredients, in the order of the Original, added ones last.
  final List<RecipeDifferencePart> parts;

  /// Whether the steps are not those of the Original.
  final bool stepsChanged;

  /// Whether nothing differs.
  bool get isEmpty => portions == null && parts.isEmpty && !stepsChanged;

  @override
  bool operator ==(Object other) =>
      other is RecipeDifference &&
      other.portions == portions &&
      const ListEquality<RecipeDifferencePart>().equals(other.parts, parts) &&
      other.stepsChanged == stepsChanged;

  @override
  int get hashCode =>
      Object.hash(portions, Object.hashAll(parts), stepsChanged);
}

/// What [lines] and [steps] for [portions] change against [original]. Each
/// line is compared with its line of the Original scaled to [portions]. An
/// amount of the same measure counts as changed once it is [tolerance] of the
/// Original's amount off, with 0 as soon as it differs.
RecipeDifference recipeDifference({
  required PreparedMeal original,
  required int portions,
  required List<RecipeDifferenceLine> lines,
  required List<String> steps,
  required double tolerance,
}) {
  final basePortions = max(1, original.totalPortions);
  final originals = original.recipeIngredients;
  final places = recipeOriginalPlaces([
    for (final line in lines) line.original,
  ], originals);
  return RecipeDifference(
    portions: portions == basePortions ? null : portions,
    parts: [
      for (final (index, originalLine) in originals.indexed)
        if (!places.contains(index))
          RecipeFoodRemoved(cookLineFoodName(originalLine))
        else
          for (final (at, line) in lines.indexed)
            if (places[at] == index)
              ?recipeLineDifference(
                line,
                scaleRecipeLine(originalLine, portions / basePortions),
                tolerance,
              ),
      for (final (at, line) in lines.indexed)
        if (places[at] == null)
          RecipeFoodAdded(line.food ?? cookLineFoodName(line.text)),
    ],
    stepsChanged: !const ListEquality<String>().equals(
      steps,
      original.recipeInstructions,
    ),
  );
}

/// How [line] differs from [original], the Original's line at its portions;
/// `null` when it does not.
RecipeDifferencePart? recipeLineDifference(
  RecipeDifferenceLine line,
  String original,
  double tolerance,
) {
  final compared = line.food ?? recipeLineComparedFood(line.text);
  final originalCompared = recipeLineComparedFood(original);
  var food = line.food ?? cookLineFoodName(line.text);
  var originalFood = cookLineFoodName(original);
  // "rote Linsen" and "grüne Linsen" have one short name.
  if (recipeLineSameWords(food, originalFood)) {
    food = compared;
    originalFood = originalCompared;
  }
  final amount = readRecipeLineAmount(line.text, line.amount);
  final before = readRecipeLineAmount(original);
  final changed = recipeLineAmountDiffers(amount, before, tolerance);
  // The same food that only gains or loses its amount reads as a swap.
  if (!recipeLineSameWords(compared, originalCompared) ||
      changed && (amount == null || before == null)) {
    return RecipeFoodSwapped(
      food: food,
      originalFood: originalFood,
      amount: changed ? amount?.full : null,
      originalAmount: changed ? before?.full : null,
    );
  }
  if (!changed || amount == null || before == null) return null;
  final shared = amount.unit == before.unit;
  return RecipeAmountChanged(
    food: food,
    amount: shared ? amount.number : amount.full,
    originalAmount: shared ? before.number : before.full,
    unit: shared ? before.unit : null,
  );
}
