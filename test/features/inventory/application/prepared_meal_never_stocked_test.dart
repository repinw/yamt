import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/prepared_meal_cooking_service.dart';
import 'package:yamt/features/inventory/application/prepared_meal_edit.dart';
import 'package:yamt/features/inventory/application/prepared_meal_edit_components.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_meal_stock_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/prepared_meal_edit_harness.dart';
import '../../../helpers/prepared_meal_service_fakes.dart';

// K60 (inventory CRITERIA): a food of a meal made only for the cooking
// (`InventoryItem.neverStocked`) never takes from and never gives to the
// Vorrat, whatever is changed; real stock keeps today's rules. So "Auflösen",
// discarding and every edit leave the Vorrat alone for such a food, also when
// its amount or the portions are raised.

InventoryItem _madeUp(int grams) =>
    gramItem('est', 'Paprikapulver', grams: grams).copyWith(neverStocked: true);

// One portion of 400 g of the made-up food.
PreparedMeal _meal() => mealOf([componentOf(_madeUp(400), 400)]);

// A pack of the same item id that is in the Vorrat now: [grams] of it.
InventoryItem _pack(int grams) =>
    gramItem('est', 'Paprikapulver', grams: grams);

// "Paprikapulver 6 g" in a meal of 4 portions with 2 eaten.
PreparedMeal _spice({int grams = 6}) =>
    mealOf([componentOf(_madeUp(grams), grams)])
        .copyWith(totalPortions: 4, remainingPortions: 2);

PreparedMealBuildResult _save(
  PreparedMeal meal,
  List<InventoryItem> items, {
  required int portions,
  required int grams,
}) => buildPreparedMealEditResult(
  currentMeal: meal,
  currentItems: items,
  now: editedAt,
  name: meal.name,
  imageChanged: false,
  imageAssetId: null,
  totalPortions: portions,
  inputs: [PreparedMealItemInput(itemId: 'est', usedAmount: grams)],
);

List<InventoryItem> _edit(List<InventoryItem> nextItems, int amount) {
  buildEditedComponents(
    nextItems: nextItems,
    currentMeal: _meal(),
    inputs: [PreparedMealItemInput(itemId: 'est', usedAmount: amount)],
    totalPortions: 1,
    remainingPortions: 1,
  );
  return nextItems;
}

void main() {
  group('buildEditedComponents with a never-stocked food', () {
    test('K60: kept at the same amount: nothing is taken from the Vorrat', () {
      expect(_edit([_pack(100)], 400).single.currentAmount, 100);
    });

    test('K60: set lower: nothing comes back, nothing is taken', () {
      expect(_edit([_pack(100)], 300).single.currentAmount, 100);
    });

    test('K60: raised with a pack of it in the Vorrat: nothing is taken', () {
      expect(_edit([_pack(100)], 450).single.currentAmount, 100);
    });

    test('K60: raised beyond a pack, or with none: saves, nothing is '
        'taken', () {
      expect(_edit([_pack(30)], 450).single.currentAmount, 30);
      expect(_edit(const [], 450), isEmpty);
    });
  });

  group(
    '"Bearbeiten" of a meal with Paprikapulver 6 g made for the cooking',
    () {
      test('K60: portions 4 → 6 with 2 eaten, with a pack: saved, nothing '
          'looked for or taken', () {
        final result = _save(_spice(), [_pack(100)], portions: 6, grams: 6);

        expect(result.preparedMeal.totalPortions, 6);
        expect(result.nextItems.single.currentAmount, 100);
      });

      test(
        'K60: portions 4 → 6 with 2 eaten, no pack in the Vorrat: saved',
        () {
          final result = _save(_spice(), const [], portions: 6, grams: 6);

          expect(result.preparedMeal.totalPortions, 6);
          expect(result.nextItems, isEmpty);
        },
      );

      for (final withPack in [true, false]) {
        test('K60: Paprikapulver 6 g → 10 g, ${withPack ? 'with' : 'without'} '
            'a pack of it: saved with 10 g and the values of 10 g, nothing '
            'taken', () {
          final before = _spice();
          final result = _save(
            before,
            withPack ? [_pack(100)] : const [],
            portions: 4,
            grams: 10,
          );

          final component = result.preparedMeal.components.single;
          expect(component.usedAmount, 10);
          expect(
            component.totalKcal,
            closeTo(before.components.single.totalKcal * 10 / 6, 0.01),
          );
          if (withPack) expect(result.nextItems.single.currentAmount, 100);
        });
      }
    },
  );

  test('K60: discarding a meal in the pot puts nothing of its never-stocked '
      'food into the Vorrat', () async {
    final meal = _meal().copyWith(inPot: true);
    final meals = FakePreparedMealRepository(meals: [meal]);
    final items = StoredInventoryItems([
      gramItem('real', 'Zwiebeln', grams: 300),
    ]);
    final service = PreparedMealCookingService(
      mealRepository: meals,
      inventoryRepository: items,
      stockRepository: FakeMealStockRepository(items: items, meals: meals),
      actor: const InventoryActivityActor(userId: 'cook', displayName: 'Cook'),
      clock: () => editedAt,
    );

    await service.discard(meal.id);

    expect(meals.meals, isEmpty);
    expect(items.items.map((item) => item.id), isNot(contains('est')));
    expect(items.items.single.currentAmount, 300);
  });
}
