// ZS4: after a cooking with a line "Nicht wiegen" its values are estimated:
// "≈" on the recipe page, in the version menu and in the Kochbuch.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import 'acceptance_harness.dart';
import 'list_harness.dart'
    show ListAcceptance, expectValues, lastCookOf, listRecipe;
import 'shown_harness.dart' show ShownApp;
import 'shown_page.dart';
import 'version_fixtures.dart';

RecipeLastCook _cook(RecipeLastCookLineState state) => RecipeLastCook(
  recipeId: 'recipe-1',
  versionId: null,
  cookedAt: DateTime.utc(2026, 12, 22, 18),
  cookingId: 'c1',
  runPortions: 4,
  meals: [RecipeLastCookMeal(mealId: 'm1', portions: 4, inPieces: false)],
  total: const NutritionFacts(kcal: 1404, fat: 88, carbs: 68, protein: 88),
  lines: [RecipeLastCookLine(text: '1 TL Salz', index: 1, state: state)],
);

void main() {
  for (final (state, estimated) in [
    (RecipeLastCookLineState.taken, false),
    (RecipeLastCookLineState.omitted, false),
    (RecipeLastCookLineState.notWeighed, true),
  ]) {
    test('ZS4: the page after a cooking whose line was ${state.name}: '
        '"≈" $estimated', () async {
      final app = await ShownApp.open(
        recipes: [originalRecipe()],
        extraOverrides: [
          recipeLastCooksProvider.overrideWith(
            (ref) => Stream.value([_cook(state)]),
          ),
        ],
      );
      final portion = (await shownPortion(app))!;
      expect(portion.facts.kcal, 351);
      expect(portion.estimated, estimated);
    });
  }

  for (final (notWeighed, text) in [
    (false, '351 kcal'),
    (true, '≈ 351 kcal'),
  ]) {
    testWidgets('ZS4: the Kochbuch shows "$text"', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('r1', 'Shakshuka', kcal: 324)],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf(
          'r1',
          cookedAt: DateTime.utc(2026, 12, 22),
          kcal: 351,
          fat: 22,
          carbs: 17,
          protein: 22,
          notWeighed: notWeighed,
        ),
      ]);
      await app.start(tester);

      expectValues(
        tester,
        'r1',
        kcalText: text,
        fat: '22',
        carbs: '17',
        protein: '22',
      );
    });
  }
}
