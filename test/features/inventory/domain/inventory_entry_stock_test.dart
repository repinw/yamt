import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/inventory/domain/inventory_entry_stock.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

// The stock an entry names and the stock that really lay in the Vorrat:
// food made only to be eaten (neverStocked) never gets anything back and
// takes nothing again (AM6, K109).

InventoryItem _item(String id, {bool neverStocked = false}) =>
    InventoryItem.create(
      id: id,
      name: 'Food $id',
      entryDate: DateTime(2026, 11, 20),
      storeName: 'Manual',
      quantity: 1,
    ).copyWith(neverStocked: neverStocked);

CalorieEntry _single({String? itemId, int? amount}) => CalorieEntry.create(
  id: 'e1',
  userId: 'u1',
  name: 'Banane',
  mealType: MealType.lunch,
  consumedAmount: 130,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 89,
  per100Protein: 1,
  per100Carbs: 20,
  per100Fat: 0.3,
  loggedAt: DateTime(2026, 12, 12, 12),
  createdAt: DateTime(2026, 12, 12, 12),
  updatedAt: DateTime(2026, 12, 12, 12),
  sourceInventoryItemId: itemId,
  sourceInventoryAmountToRestore: amount,
);

CalorieEntryBundleComponent _part(String name, {String? itemId, int? amount}) =>
    CalorieEntryBundleComponent(
      name: name,
      amountLabel: '100 g',
      totalKcal: 100,
      totalProtein: 1,
      totalCarbs: 1,
      totalFat: 1,
      sourceInventoryItemId: itemId,
      sourceInventoryAmountToRestore: amount,
    );

CalorieEntry _combined(List<CalorieEntryBundleComponent> parts) =>
    CalorieEntry.bundle(
      id: 'e2',
      userId: 'u1',
      name: 'Skyr und Banane',
      mealType: MealType.lunch,
      totalKcal: 200,
      totalProtein: 2,
      totalCarbs: 2,
      totalFat: 2,
      bundleSourcePreparedMealId: '',
      bundleConsumedPortions: 1,
      bundleTotalPortions: 1,
      bundleComponents: parts,
      loggedAt: DateTime(2026, 12, 12, 12),
      createdAt: DateTime(2026, 12, 12, 12),
      updatedAt: DateTime(2026, 12, 12, 12),
    );

void main() {
  group('inventoryStockNamedBy', () {
    test('a single entry names its item with the amount to give back', () {
      expect(inventoryStockNamedBy(_single(itemId: ' skyr ', amount: 130)), {
        'skyr': 130,
      });
    });

    test('a single entry without a source item names nothing', () {
      expect(inventoryStockNamedBy(_single()), isEmpty);
      expect(
        inventoryStockNamedBy(_single(itemId: 'skyr', amount: 0)),
        isEmpty,
      );
    });

    test('a combined entry names one item per food that came from the '
        'Vorrat, and none for the others', () {
      final entry = _combined([
        _part('Skyr', itemId: 'skyr', amount: 150),
        _part('Banane'),
        _part('Mehl', itemId: 'mehl', amount: 0),
      ]);
      expect(inventoryStockNamedBy(entry), {'skyr': 150});
    });
  });

  group('inventoryStockInVorrat', () {
    test('keeps the items that lay in the Vorrat', () {
      expect(
        inventoryStockInVorrat({'a': 10, 'b': 20}, [_item('a'), _item('b')]),
        {'a': 10, 'b': 20},
      );
    });

    test('drops food made only to be eaten: nothing goes back to it', () {
      expect(
        inventoryStockInVorrat(
          {'a': 10, 'b': 20},
          [_item('a'), _item('b', neverStocked: true)],
        ),
        {'a': 10},
      );
    });

    test('an item that is gone stays: it is not known as never stocked', () {
      expect(inventoryStockInVorrat({'gone': 5}, [_item('a')]), {'gone': 5});
    });

    test('names nothing when everything was made only to be eaten', () {
      expect(
        inventoryStockInVorrat({'a': 10}, [_item('a', neverStocked: true)]),
        isEmpty,
      );
    });
  });
}
