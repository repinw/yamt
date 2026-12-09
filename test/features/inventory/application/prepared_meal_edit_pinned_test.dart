import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/prepared_meal_edit.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/prepared_meal_edit_harness.dart';

// One Vorrat item, flour, fills two rows of the meal (#903). The pack holds
// 850 g; the meal took the other 150 g.
final InventoryItem _flour = gramItem('flour', 'Mehl', grams: 850);

PreparedMeal _twoFlourMeal() => mealOf([
  componentOf(_flour, 100, row: '100 g Mehl'),
  componentOf(_flour, 50, row: '50 g Mehl'),
]);

void main() {
  test('an input pinned to the second flour keeps that food with its row and '
      'opens the row of the first', () {
    final meal = _twoFlourMeal();

    final result = buildPreparedMealEditResult(
      currentMeal: meal,
      currentItems: [_flour],
      now: editedAt,
      name: meal.name,
      imageChanged: false,
      imageAssetId: null,
      totalPortions: meal.totalPortions,
      inputs: const [
        PreparedMealItemInput(
          itemId: 'flour',
          usedAmount: 50,
          componentIndex: 1,
        ),
      ],
    );

    final built = result.preparedMeal;
    expect(built.components.map((c) => c.usedAmount), [50]);
    expect(built.components.single.pendingRecipeIngredient, '50 g Mehl');
    expect(built.pendingRecipeIngredients, ['100 g Mehl']);
    // 850 g left plus the 150 g of the meal, minus the 50 g that stay.
    expect(result.nextItems.single.currentAmount, 950);
  });

  test('undoing an edit of a meal that holds one item as two foods gives the '
      'foods, rows and stock back', () async {
    final before = _twoFlourMeal();
    final world = EditWorld(meal: before, items: [_flour]);

    expect(
      await world.service.updatePreparedMealDetails(
        mealId: 'pan',
        name: 'Pfanne',
        totalPortions: 1,
        items: const [
          PreparedMealItemInput(
            itemId: 'flour',
            usedAmount: 60,
            componentIndex: 1,
          ),
        ],
      ),
      isTrue,
    );
    expect(world.meal.components.map((c) => c.usedAmount), [60]);
    expect(world.meal.pendingRecipeIngredients, ['100 g Mehl']);
    expect(world.stock('flour'), 940);

    expect(await world.service.restorePreparedMeal(before), isTrue);

    expect(world.meal.components.map((c) => c.usedAmount), [100, 50]);
    expect(world.meal.components.map((c) => c.pendingRecipeIngredient), [
      '100 g Mehl',
      '50 g Mehl',
    ]);
    expect(world.meal.pendingRecipeIngredients, isEmpty);
    expect(world.stock('flour'), 850);
  });

  test('#903: taking the smaller first food out keeps its row open', () {
    final flour = gramItem('flour', 'Mehl', grams: 850);
    final meal = mealOf([
      componentOf(flour, 50, row: '50 g Mehl'),
      componentOf(flour, 100, row: '100 g Mehl'),
    ]);
    final built = buildPreparedMealEditResult(
      currentMeal: meal,
      currentItems: [flour],
      now: editedAt,
      name: meal.name,
      imageChanged: false,
      imageAssetId: null,
      totalPortions: meal.totalPortions,
      inputs: const [
        PreparedMealItemInput(
          itemId: 'flour',
          usedAmount: 100,
          componentIndex: 1,
        ),
      ],
    ).preparedMeal;
    expect(built.components.single.pendingRecipeIngredient, '100 g Mehl');
    expect(built.pendingRecipeIngredients, ['50 g Mehl']);
  });
}
