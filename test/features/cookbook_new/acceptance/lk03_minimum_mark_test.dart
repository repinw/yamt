// LK3 (changed 2026-12-26): a nutrient that some foods of the cooking give
// and others do not is kept as the sum of the foods that give it, marked as
// a minimum. The last cooking keeps the mark and the recipe page reads "mind."
// before that value; every food giving it is exact; no food giving it stays
// empty ("–"), never 0.
//
// Driven through the public entry that records a cooking
// (RecipeLastCookService.recordSavedMeal) and read on the recipe page's one
// nutrition table.
//
// Red for the right reason today: the record keeps no mark, so the second
// row reads "6 g" instead of "mind. 6 g".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../support/prepared_meal_test_data.dart';
import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

GlobalFoodNutrition _label({double? fiber}) => GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 100,
  per100Fat: 1,
  per100Carbs: 10,
  per100Protein: 5,
  per100Fiber: fiber,
);

/// What recording the cooking of 100 g of each food, as one portion, keeps.
Future<List<RecipeLastCook>> _record(
  WidgetTester tester,
  List<({String name, double? fiber})> foods,
) async {
  final records = await tester.runAsync(() async {
    final store = await VersionStore.open();
    final repository = RecipeLastCookRepository(scope: store.scope);
    final service = RecipeLastCookService(
      repository: repository,
      clock: () => DateTime.utc(2026, 12, 22, 18),
    );
    final meal = labeledMealTestData(
      ingredients: [
        for (final (index, food) in foods.indexed)
          labeledIngredientTestData(
            labeledFoodTestData(
              id: 'food-$index',
              name: food.name,
              grams: 500,
              label: _label(fiber: food.fiber),
            ),
            100,
          ),
      ],
    );
    await service.recordSavedMeal(recipe: pageOriginal(), meal: meal);
    return await repository.watchAll().first;
  });
  return records!;
}

void main() {
  setUpAll(loadRealFonts);

  Future<String?> fiberOf(
    WidgetTester tester,
    List<({String name, double? fiber})> foods,
  ) async {
    await openLastTimePage(tester, lastCooks: await _record(tester, foods));
    return tableRows(tester)['Ballaststoffe'];
  }

  testWidgets('LK3: every food gives its fibre (6 g and 2 g): "8 g", exact', (
    tester,
  ) async {
    expect(
      await fiberOf(tester, [
        (name: 'Linsen', fiber: 6),
        (name: 'Karotten', fiber: 2),
      ]),
      '8 g',
    );
  });

  testWidgets('LK3: Linsen give 6 g, Zwiebel gives none: "mind. 6 g"', (
    tester,
  ) async {
    expect(
      await fiberOf(tester, [
        (name: 'Linsen', fiber: 6),
        (name: 'Zwiebel', fiber: null),
      ]),
      'mind. 6 g',
    );
  });

  testWidgets('LK3: no food gives its fibre: empty, never "0"', (tester) async {
    expect(
      await fiberOf(tester, [
        (name: 'Linsen', fiber: null),
        (name: 'Zwiebel', fiber: null),
      ]),
      '–',
    );
  });

  testWidgets('LK3: a record written without a mark stays readable and '
      'exact', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [
        lastCook(
          perPortion: const NutritionFacts(
            kcal: 560,
            fat: 14,
            carbs: 62,
            fiber: 7,
            protein: 46,
          ),
        ),
      ],
    );

    expect(tableRows(tester)['Ballaststoffe'], '7 g');
  });
}
