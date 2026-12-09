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
  final flour = gramItem('flour', 'Mehl', grams: 850);

  group('two foods of one Vorrat item (#903)', () {
    test('unchanged amounts close no open row', () {
      final meal = mealOf(
        [
          componentOf(flour, 100, row: '100 g Mehl'),
          componentOf(flour, 50, row: '50 g Mehl'),
        ],
        open: const ['50 g Mehl'],
      );

      final result = _edit(
        meal,
        [flour],
        const [
          PreparedMealItemInput(itemId: 'flour', usedAmount: 100),
          PreparedMealItemInput(itemId: 'flour', usedAmount: 50),
        ],
      );

      expect(result.preparedMeal.pendingRecipeIngredients, ['50 g Mehl']);
      expect(result.preparedMeal.components.map((c) => c.usedAmount), [
        100,
        50,
      ]);
    });

    test('raising the food without a row links that food to the open row', () {
      final meal = mealOf(
        [componentOf(flour, 100, row: '100 g Mehl'), componentOf(flour, 50)],
        open: const ['200 g Mehl'],
      );

      final result = _edit(
        meal,
        [flour],
        const [
          PreparedMealItemInput(itemId: 'flour', usedAmount: 100),
          PreparedMealItemInput(itemId: 'flour', usedAmount: 250),
        ],
      );

      final components = result.preparedMeal.components;
      expect(result.preparedMeal.pendingRecipeIngredients, isEmpty);
      expect(components.map((c) => c.usedAmount), [100, 250]);
      expect(components.map((c) => c.pendingRecipeIngredient), [
        '100 g Mehl',
        '200 g Mehl',
      ]);
    });
  });

  group('more inputs of an item than foods of it (#903)', () {
    final meal = mealOf([componentOf(flour, 100, row: '100 g Mehl')]);

    test('adds a food and reserves the summed stock', () {
      final result = _edit(
        meal,
        [flour],
        const [
          PreparedMealItemInput(itemId: 'flour', usedAmount: 100),
          PreparedMealItemInput(itemId: 'flour', usedAmount: 80),
        ],
      );

      final components = result.preparedMeal.components;
      expect(components.map((c) => c.usedAmount), [100, 80]);
      expect(components.first.pendingRecipeIngredient, '100 g Mehl');
      expect(components.last.pendingRecipeIngredient, isNull);
      // 850 left plus the 100 g of the meal, minus 180 g.
      expect(result.nextItems.single.currentAmount, 770);
    });

    test('fails with insufficientAmount when the sum exceeds the stock', () {
      // 850 left plus the 100 g of the meal is 950 g; 100 + 900 is 1000 g.
      expect(
        () => _edit(
          meal,
          [flour],
          const [
            PreparedMealItemInput(itemId: 'flour', usedAmount: 100),
            PreparedMealItemInput(itemId: 'flour', usedAmount: 900),
          ],
        ),
        throwsA(
          isA<PreparedMealBuildException>().having(
            (e) => e.reason,
            'reason',
            PreparedMealCreationFailureReason.insufficientAmount,
          ),
        ),
      );
    });
  });
}
