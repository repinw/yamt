// Which portions the amounts in the step texts are written for: the hint
// "für 4" on the cooking page names them.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/step_text_portions.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../support/prepared_meal_test_data.dart';
import '../../kochmodus/acceptance/version_cooking_harness.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';

final PreparedMeal _original =
    preparedMealTestData(id: 't1', name: 'Eintopf', totalPortions: 4).copyWith(
      recipeIngredients: const ['200 g Reis'],
      recipeInstructions: const ['Kochen'],
    );

void main() {
  test('a Fassung for 6 with the Original steps: written for 4', () {
    final version = cookVersion(id: 'v', portions: 6, steps: const ['Kochen']);
    expect(
      stepTextPortions(
        original: _original,
        steps: const ['Kochen'],
        version: version,
      ),
      4,
    );
  });

  test('a Fassung for 6 with its own steps: written for 6', () {
    final version = cookVersion(id: 'v', portions: 6, steps: const ['Anders']);
    expect(
      stepTextPortions(
        original: _original,
        steps: const ['Anders'],
        version: version,
      ),
      6,
    );
  });

  test('"Wie letztes Mal" cooked for 6 with the Original steps: 4', () {
    final last = lastTimeRecipe(
      _original,
      RecipeLastCook(
        recipeId: 't1',
        versionId: null,
        cookedAt: DateTime.utc(2026, 12, 22, 12),
        cookingId: 'cook-1',
        runPortions: 6,
        meals: [RecipeLastCookMeal(mealId: 'm', portions: 6, inPieces: false)],
        total: const NutritionFacts(
          kcal: 3000,
          fat: 60,
          carbs: 400,
          protein: 120,
        ),
        lines: const [],
        steps: const ['Kochen'],
        basePortions: 4,
      ),
    );
    expect(
      stepTextPortions(
        original: _original,
        steps: const ['Kochen'],
        lastTime: last,
      ),
      4,
    );
  });

  test('a cooking of the Original keeps what it started with, also when the '
      'recipe has other portions now', () {
    final run = cookRunWith(buildCookRun(portions: 6, steps: const ['Kochen']));
    expect(run.basePortions, 4);
    expect(
      stepTextPortions(
        original: _original.copyWith(totalPortions: 5),
        steps: const ['Kochen'],
        run: run,
      ),
      4,
    );
  });
}
