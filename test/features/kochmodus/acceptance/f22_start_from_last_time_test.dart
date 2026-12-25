// F22, P34 (cookbook_new, kochmodus): a cooking started from "Wie letztes
// Mal" has the lines the page shows, written for the shown portions, the
// Kümmel-like line left out stays left out, and it remembers "last-cook".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/domain/cooking_difference.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import 'version_cooking_harness.dart';

const _lastTime = KochmodusTarget.recipe(
  recipeId: versionCookingRecipeId,
  versionId: lastCookVersionId,
);

// "Wie letztes Mal": for 6 (the recipe is written for 4), 350 g Reis (the
// Original makes 300 g for 6, 17 % less), the Salz left out.
RecipeLastCook _record() => RecipeLastCook(
  recipeId: versionCookingRecipeId,
  versionId: lastCookVersionId,
  cookedAt: DateTime.utc(2026, 12, 22, 12),
  cookingId: 'cook-1',
  runPortions: 6,
  meals: [
    RecipeLastCookMeal(mealId: 'cook-1-pan', portions: 6, inPieces: false),
  ],
  total: const NutritionFacts(kcal: 3000, fat: 60, carbs: 400, protein: 120),
  lines: const [
    RecipeLastCookLine(
      text: '200 g Reis',
      index: 1,
      amount: 350,
      unit: TemplateIngredientUnit.gram,
      state: RecipeLastCookLineState.taken,
    ),
    RecipeLastCookLine(
      text: 'Salz',
      index: 2,
      state: RecipeLastCookLineState.omitted,
    ),
  ],
  steps: const ['Kochen'],
  basePortions: 4,
);

void main() {
  late VersionCookingHarness household;

  setUp(() async {
    household = await VersionCookingHarness.open();
    household.cook.templates.templates = [
      VersionCookingHarness.recipe.copyWith(
        recipeLineWeights: const {
          'Salz': RecipeLineWeight(
            amount: 3,
            unit: RecipeLineWeightUnit.gram,
            source: RecipeLineWeightSource.user,
          ),
        },
      ),
    ];
    await household.lastCooks.save(_record());
  });

  test('F22: the cooking has the lines of the last time for its 6 portions, '
      'written for 6, and remembers "last-cook"', () async {
    await household.openPage(_lastTime);

    final run = household.view(_lastTime)!.run;
    expect(run.lines.map((line) => line.text), ['350 g Reis', 'Salz']);
    expect(run.basePortions, 6);
    expect(run.portions, 6);
    expect(run.steps, ['Kochen']);
    expect(run.versionId, lastCookVersionId);
    expect(run.originals, {'line-0': '200 g Reis', 'line-1': 'Salz'});
  });

  test('F22: a line left out last time starts ignored, the other open, and '
      'the Vorrat chooses nothing', () async {
    await household.openPage(_lastTime);

    final run = household.view(_lastTime)!.run;
    expect(run.lineOf('line-0')!.settlement, const LineOpen());
    expect(run.lineOf('line-1')!.settlement, const LineIgnored());
    expect(run.reservations, isEmpty);
  });

  test('F22: the last time is not read as a Fassung that is gone: the '
      "recipe's line weights are taken", () async {
    await household.openPage(_lastTime);

    final run = household.view(_lastTime)!.run;
    expect(run.lineOf('line-1')!.roughWeight, isNotNull);
  });

  test('F22: the start changes no record and no Fassung', () async {
    await household.openPage(_lastTime);
    await household.settle();

    final records = await household.lastCooks.watchAll().first;
    expect(records.map((record) => record.cookingId), ['cook-1']);
    expect(await household.versions.readAll(), isEmpty);
  });

  test('F22: the next cooking from "Wie letztes Mal": Salz stays out and is '
      'no "+" of the cooking', () async {
    await household.openPage(_lastTime);

    final run = household.view(_lastTime)!.run;
    expect(run.lineOf('line-1')!.settlement, const LineIgnored());
    final recipe = VersionCookingHarness.recipe;
    expect(cookingDifference(recipe, run, omitted: {1}).isEmpty, isTrue);
  });
}
