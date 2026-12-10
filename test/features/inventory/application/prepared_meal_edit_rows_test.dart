import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/prepared_meal_edit.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/prepared_meal_edit_harness.dart';

PreparedMealBuildResult _edit(
  PreparedMeal meal,
  List<InventoryItem> items,
  List<PreparedMealItemInput> inputs,
) => buildPreparedMealEditResult(
  currentMeal: meal,
  currentItems: items,
  now: editedAt,
  name: meal.name,
  imageChanged: false,
  imageAssetId: null,
  totalPortions: meal.totalPortions,
  inputs: inputs,
);

void main() {
  group('one Vorrat item fills two rows (#903)', () {
    final flour = gramItem('flour', 'Mehl', grams: 850);
    PreparedMeal twoRowMeal() => mealOf([
      componentOf(flour, 100, row: '100 g Mehl'),
      componentOf(flour, 50, row: '50 g Mehl'),
    ]);

    test('editing both amounts succeeds and keeps each row link', () async {
      final world = EditWorld(meal: twoRowMeal(), items: [flour]);

      final saved = await world.service.updatePreparedMealDetails(
        mealId: 'pan',
        name: 'Pfanne',
        totalPortions: 1,
        items: const [
          PreparedMealItemInput(itemId: 'flour', usedAmount: 100),
          PreparedMealItemInput(itemId: 'flour', usedAmount: 80),
        ],
      );

      expect(saved, isTrue);
      final meal = world.meal;
      expect(meal.components.map((c) => c.usedAmount), [100, 80]);
      expect(meal.components.map((c) => c.pendingRecipeIngredient), [
        '100 g Mehl',
        '50 g Mehl',
      ]);
      expect(meal.pendingRecipeIngredients, isEmpty);
      // 1000 g pack: 850 left plus the 150 g of the meal, minus 180 g.
      expect(world.stock('flour'), 820);
    });

    test('leaving one input out opens the row of the second food', () {
      final result = _edit(
        twoRowMeal(),
        [flour],
        const [PreparedMealItemInput(itemId: 'flour', usedAmount: 100)],
      );

      final meal = result.preparedMeal;
      expect(meal.components.map((c) => c.usedAmount), [100]);
      expect(meal.components.single.pendingRecipeIngredient, '100 g Mehl');
      expect(meal.pendingRecipeIngredients, ['50 g Mehl']);
      expect(result.nextItems.single.currentAmount, 900);
    });
  });

  group('rows in pieces against a food in grams (#903)', () {
    final reis = gramItem('rice', 'Reis', grams: 850);
    final onion = gramItem('onion', 'Zwiebel', grams: 500);
    const input = PreparedMealItemInput(itemId: 'onion', usedAmount: 160);
    final rice = componentOf(reis, 150);

    test('without a conversion grams never close a row in pieces (#860)', () {
      final meal = mealOf([rice], open: const ['2 Zwiebeln']);

      final result = _edit(
        meal,
        [reis, onion],
        const [PreparedMealItemInput(itemId: 'rice', usedAmount: 150), input],
      );

      expect(result.preparedMeal.pendingRecipeIngredients, ['2 Zwiebeln']);
    });
  });

  test('K28: raising an amount closes no other open row of the same food', () {
    final reis = gramItem('rice', 'Reis', grams: 700);
    final meal = mealOf(
      [componentOf(reis, 300, row: '300 g Reis')],
      open: const ['200 g Reis'],
    );

    final result = _edit(
      meal,
      [reis],
      const [PreparedMealItemInput(itemId: 'rice', usedAmount: 500)],
    );

    expect(result.preparedMeal.pendingRecipeIngredients, ['200 g Reis']);
  });

  group('manual nutrition on a food that fills a row (#903)', () {
    final pasta = gramItem('pasta', 'Nudeln', grams: 800);
    final meal = mealOf([
      componentOf(pasta, 200, row: 'Nudeln', addedForMeal: true),
    ]);
    const input = PreparedMealItemInput(
      itemId: 'pasta',
      usedAmount: 200,
      addedForMeal: true,
      manualNutrition: nutrition,
    );

    test('keeps the link to its row', () {
      final result = _edit(meal, [pasta], const [input]);

      expect(
        result.preparedMeal.components.single.pendingRecipeIngredient,
        'Nudeln',
      );
    });

    test('keeps the mark that the item was added for the meal', () {
      final result = _edit(meal, [pasta], const [input]);

      expect(result.preparedMeal.components.single.addedForMeal, isTrue);
    });
  });
}
