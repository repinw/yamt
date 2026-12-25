// The portions the step texts are written for (the hint "für 4") on the
// cooking page, by what the cooking started from.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';
import 'version_cooking_harness.dart';

// The recipe t1 is written for 4 portions, its step is 'Kochen'.
KochmodusTarget _fassung({required int portions}) => KochmodusTarget.recipe(
  recipeId: versionCookingRecipeId,
  versionId: 'v6',
  portions: portions,
);

void main() {
  late VersionCookingHarness household;

  setUp(() async {
    household = await VersionCookingHarness.open();
  });

  test(
    'a Fassung for 6 with the Original steps: the texts are for 4',
    () async {
      await household.save(
        cookVersion(id: 'v6', portions: 6, steps: const ['Kochen']),
      );
      final target = _fassung(portions: 6);
      await household.openPage(target);

      expect(household.view(target)!.textPortions, 4);
    },
  );

  test(
    'a Fassung for 6 with its own steps: no hint at 6, "für 6" at 8',
    () async {
      await household.save(
        cookVersion(id: 'v6', portions: 6, steps: const ['Anders kochen']),
      );
      final six = _fassung(portions: 6);
      await household.openPage(six);
      final view = household.view(six)!;
      expect(view.textPortions, view.run.portions);
      expect(view.textPortions, 6);

      final eight = _fassung(portions: 8);
      await household.openPage(eight);
      expect(household.view(eight)!.textPortions, 6);
    },
  );

  test(
    '"Wie letztes Mal" cooked for 6 with the Original steps: for 4',
    () async {
      await household.lastCooks.save(
        RecipeLastCook(
          recipeId: versionCookingRecipeId,
          versionId: lastCookVersionId,
          cookedAt: DateTime.utc(2026, 12, 22, 12),
          cookingId: 'cook-1',
          runPortions: 6,
          meals: [
            RecipeLastCookMeal(mealId: 'm', portions: 6, inPieces: false),
          ],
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
      const target = KochmodusTarget.recipe(
        recipeId: versionCookingRecipeId,
        versionId: lastCookVersionId,
      );
      await household.openPage(target);

      final view = household.view(target)!;
      expect(view.run.portions, 6);
      expect(view.textPortions, 4);
    },
  );

  group('a cooking of the Original that runs', () {
    test('the recipe has other portions now: the run keeps its base', () async {
      await household.cook.start(buildCookRun(steps: const ['Kochen']));
      household.cook.templates.templates = [
        VersionCookingHarness.recipe.copyWith(totalPortions: 5),
      ];
      const target = KochmodusTarget.run('recipe-t1');
      await household.openPage(target);

      expect(household.view(target)!.textPortions, 4);
    });

    test('the recipe is deleted: the run keeps its base', () async {
      await household.cook.start(buildCookRun(steps: const ['Kochen']));
      household.cook.templates.templates = [];
      const target = KochmodusTarget.run('recipe-t1');
      await household.openPage(target);

      expect(household.view(target)!.textPortions, 4);
    });

    test('its Fassung is gone: the run keeps its base', () async {
      await household.cook.start(
        cookRunWith(buildCookRun(steps: const ['Kochen']), versionId: 'gone'),
      );
      const target = KochmodusTarget.run('recipe-t1');
      await household.openPage(target);

      expect(household.view(target)!.textPortions, 4);
    });
  });
}
