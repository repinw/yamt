import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';

import '../../../helpers/prepared_meal_edit_harness.dart';

void main() {
  test('undoing an edit after a later row fill keeps the stock whole '
      '(#903)', () async {
    final rice = gramItem('rice', 'Reis', grams: 850);
    final chicken = gramItem('chicken', 'Hähnchen', grams: 500);
    final before = mealOf(
      [componentOf(rice, 150)],
      open: const ['200 g Hähnchen'],
    );
    final world = EditWorld(meal: before, items: [rice, chicken]);

    expect(
      await world.service.updatePreparedMealDetails(
        mealId: 'pan',
        name: 'Pfanne',
        totalPortions: 1,
        items: const [PreparedMealItemInput(itemId: 'rice', usedAmount: 100)],
      ),
      isTrue,
    );
    expect(
      await world.service.fillPreparedMealPendingIngredient(
        mealId: 'pan',
        ingredient: '200 g Hähnchen',
        inventoryItemIds: const ['chicken'],
      ),
      isTrue,
    );
    expect(world.stock('chicken'), 300);

    expect(await world.service.restorePreparedMeal(before), isTrue);

    // The meal holds 150 g of rice and nothing else, as before the edit.
    expect(world.meal.components.map((c) => c.inventoryItemId), ['rice']);
    expect(world.meal.components.single.usedAmount, 150);
    expect(world.stock('rice'), 850);
    expect(world.stock('chicken'), 500);
  });
}
