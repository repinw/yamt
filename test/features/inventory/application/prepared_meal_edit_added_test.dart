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
  _k159();
  final flour = gramItem('flour', 'Mehl', grams: 150);

  group('an added food of a removed one (#903, K26)', () {
    test('fills none of the rows its removed foods reopened', () {
      final meal = mealOf([
        componentOf(flour, 100, row: '100 g Mehl'),
        componentOf(flour, 50, row: '50 g Mehl'),
      ]);

      final result = _edit(
        meal,
        [flour],
        const [
          PreparedMealItemInput(
            itemId: 'flour',
            usedAmount: 50,
            isNewFood: true,
          ),
        ],
      );

      final components = result.preparedMeal.components;
      expect(result.preparedMeal.pendingRecipeIngredients, [
        '100 g Mehl',
        '50 g Mehl',
      ]);
      expect(components.map((c) => c.usedAmount), [50]);
      expect(components.single.pendingRecipeIngredient, isNull);
      // 150 left plus the 150 g of the meal, minus the added 50 g.
      expect(result.nextItems.single.currentAmount, 250);
    });

    test('K27: leaves a matching row that was open before the edit open', () {
      final meal = mealOf(
        [componentOf(flour, 100, row: '100 g Mehl')],
        open: const ['50 g Mehl'],
      );

      final result = _edit(
        meal,
        [flour],
        const [
          PreparedMealItemInput(
            itemId: 'flour',
            usedAmount: 50,
            isNewFood: true,
          ),
        ],
      );

      expect(
        result.preparedMeal.pendingRecipeIngredients,
        unorderedEquals(['100 g Mehl', '50 g Mehl']),
      );
      expect(
        result.preparedMeal.components.single.pendingRecipeIngredient,
        isNull,
      );
    });

    test('an unchanged input without isNewFood keeps its row link and '
        'reopens nothing', () {
      final meal = mealOf([componentOf(flour, 100, row: '100 g Mehl')]);

      final result = _edit(
        meal,
        [flour],
        const [PreparedMealItemInput(itemId: 'flour', usedAmount: 100)],
      );

      expect(result.preparedMeal.pendingRecipeIngredients, isEmpty);
      expect(
        result.preparedMeal.components.single.pendingRecipeIngredient,
        '100 g Mehl',
      );
    });
  });
}

void _k159() {
  group('the weight of a combined meal (#1062, K159)', () {
    final flour = gramItem('flour', 'Mehl', grams: 150);
    final egg = InventoryItem.create(
      id: 'egg',
      name: 'Ei',
      entryDate: DateTime.utc(2026, 10),
      storeName: 'Store',
      quantity: 1,
      initialAmount: 5 * inventoryPieceAmountScale,
      currentAmount: 5 * inventoryPieceAmountScale,
      amountUnit: InventoryAmountUnit.piece,
      amountScale: inventoryPieceAmountScale,
      nutrition: nutrition,
    );

    test('an added food in pieces leaves the meal without a weight', () {
      final meal = mealOf([componentOf(flour, 100)])
          .copyWith(finalNetWeight: 100);

      final result = _edit(
        meal,
        [flour, egg],
        const [
          PreparedMealItemInput(itemId: 'flour', usedAmount: 100),
          PreparedMealItemInput(
            itemId: 'egg',
            usedAmount: inventoryPieceAmountScale,
            isNewFood: true,
          ),
        ],
      );

      expect(result.preparedMeal.finalNetWeight, isNull);
    });

    test('a changed amount in grams moves the weight to the new sum', () {
      final meal = mealOf([componentOf(flour, 100)])
          .copyWith(finalNetWeight: 100);

      final result = _edit(
        meal,
        [flour],
        const [PreparedMealItemInput(itemId: 'flour', usedAmount: 130)],
      );

      expect(result.preparedMeal.finalNetWeight, 130);
    });

    test('a weighed meal keeps its weight', () {
      final meal = mealOf([componentOf(flour, 100)])
          .copyWith(finalNetWeight: 300, potTareWeight: 500);

      final result = _edit(
        meal,
        [flour],
        const [PreparedMealItemInput(itemId: 'flour', usedAmount: 130)],
      );

      expect(result.preparedMeal.finalNetWeight, 300);
    });
  });
}
