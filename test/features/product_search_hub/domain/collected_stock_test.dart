import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';

import '../acceptance/generic_pick_scenario.dart';
import '../acceptance/generic_scenario.dart';
import '../acceptance/search_hub_scenario.dart';

InventoryItem _food(String name) => InventoryItem.create(
  id: name,
  name: name,
  entryDate: DateTime.utc(2026, 12, 22),
  storeName: 'Aldi',
  quantity: 1,
);

final _lunch = InventoryItemEatRequest(
  inventoryAmount: 0,
  loggedAt: DateTime(2026, 12, 20, 12),
  mealType: MealType.lunch,
);

void main() {
  group('what the plus takes of an own pack (K23)', () {
    // (serving, left, plus takes)
    final table = <String, (double?, int, double)>{
      'serving 150 g, 500 g left': (150, 500, 150),
      'serving 150 g, 100 g left': (150, 100, 100),
      'no serving, 60 g left': (null, 60, 60),
    };
    for (final entry in table.entries) {
      test(entry.key, () {
        final (serving, left, takes) = entry.value;
        final plus = collectedStockPlus([
          vorratFood('Skyr', left: left, initial: 500, serving: serving),
        ])!;
        expect(plus.value, takes);
        expect(plus.unit, InventoryAmountUnit.gram);
      });
    }

    test('a pack that counts packages cannot be taken by weight', () {
      expect(collectedStockPlus([_food('Eier')]), isNull);
    });
  });

  group('the limit and the pack an amount comes from (S19, S21)', () {
    final small = vorratFood('Skyr', left: 100, initial: 500, id: 'small');
    final big = vorratFood('Skyr', id: 'big');

    test('an eat takes from one pack: the limit is the biggest', () {
      expect(collectedStockLimit([small, big]), 500);
    });

    test('the first pack that holds the amount is used, else the biggest', () {
      expect(collectedStockPack([small, big], 80).id, 'small');
      expect(collectedStockPack([small, big], 300).id, 'big');
      expect(collectedStockPack([small, big], 700).id, 'big');
    });

    test('6 pieces of 125 g are 750 g', () {
      final apples = vorratFood(
        'Apfel',
        unit: InventoryAmountUnit.piece,
        left: 6,
        serving: 125,
      );
      expect(collectedStockLeft(apples), 750);
      expect(collectedStockUnit(apples), InventoryAmountUnit.gram);
    });
  });

  group('the eat request of a collected own pack', () {
    test('by weight: the stock takes the grams, the diary the same', () {
      final request = collectedStockRequest(
        vorratFood('Skyr'),
        150,
        base: _lunch,
      );
      expect(request.inventoryAmount, 150);
      expect(request.calorieAmount, isNull);
      expect(request.mealType, MealType.lunch);
      expect(request.loggedAt, DateTime(2026, 12, 20, 12));
    });

    test('from pieces: whole pieces of stock, the grams to the diary', () {
      final request = collectedStockRequest(
        vorratFood(
          'Apfel',
          unit: InventoryAmountUnit.piece,
          left: 6,
          serving: 125,
        ),
        250,
        base: _lunch,
      );
      expect(request.inventoryAmount, 2000, reason: '2 pieces, scale 1000');
      expect(request.calorieAmount, 250);
      expect(request.calorieUnit, ConsumedUnit.grams);
    });

    test('the plan of a later day stays a plan', () {
      final request = collectedStockRequest(
        vorratFood('Skyr'),
        150,
        base: InventoryItemEatRequest(
          inventoryAmount: 0,
          loggedAt: DateTime(2026, 12, 25, 12),
          mealType: MealType.lunch,
          isPlan: true,
        ),
      );
      expect(request.isPlan, isTrue);
    });
  });

  group('what the plus takes in the Vorrat (K33)', () {
    const size500 = (
      count: null,
      value: 500.0,
      symbol: 'g',
      unit: InventoryAmountUnit.gram,
    );

    test('a pack of 500 g: one pack', () {
      final plus = collectedVorratPlus(_food('Skyr'), size500);
      expect(plus, isA<CollectedPacks>());
      expect((plus! as CollectedPacks).count, 1);
      expect((plus as CollectedPacks).size?.value, 500);
    });

    test('a generic food counted in pieces of 125 g: one piece', () async {
      final apple = await stockedGeneric(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(3, 125),
      );
      final plus = collectedVorratPlus(apple, null);
      expect(plus, isA<CollectedPieces>());
      expect((plus! as CollectedPieces).count, 1);
      expect((plus as CollectedPieces).pieceWeight, 125);
    });

    test('S60: a branded food counted in pieces takes the whole pack', () {
      final eggs = vorratFood(
        'Eier',
        brand: 'Gut Ei',
        unit: InventoryAmountUnit.piece,
        left: 10,
        serving: 60,
      );
      final plus = collectedVorratPlus(eggs, null);
      expect(plus, isA<CollectedPacks>());
      expect((plus! as CollectedPacks).count, 1);
    });

    test('a product without a package size: the cook is asked (K36)', () {
      expect(collectedVorratPlus(_food('Mehl'), null), isNull);
    });
  });

  group('what the Vorrat holds after "In den Vorrat" (K37)', () {
    test('Apfel, 6 pieces of 125 g: 6 pieces, each 125 g', () {
      final apple = collectedVorratItem(
        _food('Apfel'),
        const CollectedPieces(6, 125, InventoryAmountUnit.gram),
      );
      expect(apple.amountUnit, InventoryAmountUnit.piece);
      expect(apple.availableAmount / apple.amountScale, 6);
      expect(apple.servingQuantity, 125);
    });

    test('Magerquark, 2 packs of 250 g', () {
      final quark = collectedVorratItem(
        _food('Magerquark').copyWith(weight: '250 g'),
        const CollectedPacks(2),
      );
      expect(quark.quantity, 2);
      expect(quark.availableAmount, 500);
    });

    test('Mehl and a loose Apfel in grams: the grams', () {
      final flour = collectedVorratItem(
        _food('Mehl'),
        const CollectedMeasure(1000, InventoryAmountUnit.gram),
      );
      expect(flour.amountUnit, InventoryAmountUnit.gram);
      expect(flour.availableAmount, 1000);
      final apple = collectedVorratItem(
        _food('Apfel'),
        const CollectedMeasure(750, InventoryAmountUnit.gram),
      );
      expect(apple.amountUnit, InventoryAmountUnit.gram);
      expect(apple.availableAmount, 750);
    });
  });
}
