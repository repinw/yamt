import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/domain/recipe_heaviest_lines.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../../support/prepared_meal_test_data.dart';

PreparedMeal _recipe(
  List<String> lines, {
  Map<String, RecipeLineWeight> weights = const {},
}) => preparedMealTestData().copyWith(
  recipeIngredients: lines,
  recipeLineWeights: weights,
);

RecipeLineWeight _estimated(int grams) => RecipeLineWeight(
  amount: grams,
  unit: RecipeLineWeightUnit.gram,
  source: RecipeLineWeightSource.ai,
);

TemplateIngredientRequirement _req(int amount, TemplateIngredientUnit unit) =>
    TemplateIngredientRequirement(amount: amount, unit: unit, name: 'x');

/// Reads a line as [amounts] says; a line without an entry is unreadable.
TemplateIngredientRequirement? Function(String) _reader(
  Map<String, TemplateIngredientRequirement> amounts,
) =>
    (line) => amounts[line];

const TemplateIngredientUnit _g = TemplateIngredientUnit.gram;
const TemplateIngredientUnit _ml = TemplateIngredientUnit.milliliter;
const TemplateIngredientUnit _piece = TemplateIngredientUnit.piece;

void main() {
  test('orders the lines by weight, heaviest first, in g and ml', () {
    final recipe = _recipe(['a', 'b', 'c']);

    final indexes = heaviestRecipeLines(
      recipe,
      read: _reader({
        'a': _req(100, _g),
        'b': _req(500, _ml),
        'c': _req(300, _g),
      }),
    );

    expect(indexes, [1, 2, 0]);
  });

  test('takes only the four heaviest of more lines', () {
    final recipe = _recipe(['a', 'b', 'c', 'd', 'e', 'f']);

    final indexes = heaviestRecipeLines(
      recipe,
      read: _reader({
        'a': _req(10, _g),
        'b': _req(60, _g),
        'c': _req(20, _g),
        'd': _req(50, _g),
        'e': _req(40, _g),
        'f': _req(30, _g),
      }),
    );

    expect(indexes, [1, 3, 4, 5]);
  });

  test('a unit that cannot be weighed takes the estimated weight of the '
      'recipe, and counts as nothing without one', () {
    final recipe = _recipe(
      ['1 Zwiebel', '2 Eier', '50 g Mehl'],
      weights: {'1 Zwiebel': _estimated(150)},
    );

    final indexes = heaviestRecipeLines(
      recipe,
      read: _reader({
        '1 Zwiebel': _req(1, _piece),
        '2 Eier': _req(2, _piece),
        '50 g Mehl': _req(50, _g),
      }),
    );

    expect(indexes, [0, 2, 1], reason: 'the egg has no weight: last');
  });

  test('a weighable amount wins over the estimated weight of its line', () {
    final recipe = _recipe(
      ['200 g Mehl', '100 g Zucker'],
      weights: {'200 g Mehl': _estimated(10)},
    );

    final indexes = heaviestRecipeLines(
      recipe,
      read: _reader({
        '200 g Mehl': _req(200, _g),
        '100 g Zucker': _req(100, _g),
      }),
    );

    expect(indexes, [0, 1]);
  });

  test('a line that cannot be read takes its estimated weight', () {
    final recipe = _recipe(
      ['etwas Brühe', '20 g Salz'],
      weights: {'etwas Brühe': _estimated(300)},
    );

    final indexes = heaviestRecipeLines(
      recipe,
      read: _reader({'20 g Salz': _req(20, _g)}),
    );

    expect(indexes, [0, 1]);
  });

  test('fewer than four lines give all of them', () {
    final recipe = _recipe(['a', 'b']);

    final indexes = heaviestRecipeLines(
      recipe,
      read: _reader({'a': _req(1, _g), 'b': _req(2, _g)}),
    );

    expect(indexes, [1, 0]);
  });

  test('a recipe without lines gives none', () {
    expect(heaviestRecipeLines(_recipe(const []), read: (_) => null), isEmpty);
  });

  test('lines of equal weight keep the order of the recipe', () {
    final recipe = _recipe(['a', 'b', 'c']);

    final indexes = heaviestRecipeLines(
      recipe,
      read: _reader({
        'a': _req(100, _g),
        'b': _req(100, _g),
        'c': _req(100, _g),
      }),
    );

    expect(indexes, [0, 1, 2]);
  });

  test('the same food twice gives two lines, each with its own place', () {
    final recipe = _recipe(['100 g Mehl', '300 g Mehl', '200 g Zucker']);

    final indexes = heaviestRecipeLines(
      recipe,
      read: _reader({
        '100 g Mehl': _req(100, _g),
        '300 g Mehl': _req(300, _g),
        '200 g Zucker': _req(200, _g),
      }),
    );

    expect(indexes, [1, 2, 0]);
  });

  test('two identical lines both stay, in the recipe order', () {
    final recipe = _recipe(['100 g Mehl', '100 g Mehl', '5 g Salz']);

    final indexes = heaviestRecipeLines(
      recipe,
      read: _reader({'100 g Mehl': _req(100, _g), '5 g Salz': _req(5, _g)}),
    );

    expect(indexes, [0, 1, 2]);
  });
}
