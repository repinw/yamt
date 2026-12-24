// The rules of what a generic food takes in the search: the plus in the diary
// (K23, S41) and in the Vorrat (K33, S22), the amount that replaces a food
// ("Produkt wechseln", GF9), and what saving and the Vorrat page make of it.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_generic_food.dart';

import '../acceptance/generic_scenario.dart';
import '../acceptance/search_hub_scenario.dart';

Matcher _measure(double value, InventoryAmountUnit unit) =>
    isA<CollectedMeasure>()
        .having((m) => m.value, 'value', value)
        .having((m) => m.unit, 'unit', unit);

Matcher _pieces(int count, double weight, InventoryAmountUnit unit) =>
    isA<CollectedPieces>()
        .having((p) => p.count, 'count', count)
        .having((p) => p.pieceWeight, 'pieceWeight', weight)
        .having((p) => p.unit, 'unit', unit);

Future<GenericFood> _food(Map<String, Object?> server) =>
    genericFoodFromServer(server);

InventoryItem _base() => InventoryItem.create(
  id: 'base',
  name: '',
  entryDate: DateTime.utc(2026, 12, 20),
  storeName: 'Manual',
  quantity: 1,
);

const InventoryReceiptManualProductAction _eat =
    InventoryReceiptManualProductAction.eatNow;

void main() {
  group('collectedGenericPortion (K23, S41)', () {
    test('Apfel takes its smallest portion, 90 g', () async {
      expect(
        collectedGenericPortion(await _food(serverApfel)),
        _measure(90, InventoryAmountUnit.gram),
      );
    });

    test(
      'a portion under 5 g is ignored: Zimt with 1, 3 and 8 g takes 8 g',
      () async {
        expect(
          collectedGenericPortion(await _food(serverZimt)),
          _measure(8, InventoryAmountUnit.gram),
        );
      },
    );

    test('a portion of exactly 5 g counts: Knoblauch takes 5 g', () async {
      expect(
        collectedGenericPortion(await _food(serverKnoblauch)),
        _measure(5, InventoryAmountUnit.gram),
      );
    });

    test('a drink takes its smallest portion in ml: Milch, 150 ml', () async {
      expect(
        collectedGenericPortion(await _food(serverMilch)),
        _measure(150, InventoryAmountUnit.milliliter),
      );
    });

    test('a food whose portions are all under 5 g takes 100 g', () async {
      final food = await _food(
        serverFood(
          id: 'salz',
          name: 'Salz',
          note: null,
          icon: 'salz',
          kcal: 0,
          fat: 0,
          carbs: 0,
          protein: 0,
          portions: const [('pinch', '1 Prise', 1.0, false)],
        ),
      );
      expect(
        collectedGenericPortion(food),
        _measure(100, InventoryAmountUnit.gram),
      );
    });
  });

  group('collectedGenericPiece (K33, S22)', () {
    test('the medium size wins: Apfel is 1 piece of 125 g', () async {
      expect(
        collectedGenericPiece(await _food(serverApfel)),
        _pieces(1, 125, InventoryAmountUnit.gram),
      );
    });

    test(
      'without a medium size the smallest counted one: Birne, 145 g',
      () async {
        expect(
          collectedGenericPiece(await _food(serverBirne)),
          _pieces(1, 145, InventoryAmountUnit.gram),
        );
      },
    );

    test('one counted size: Banane, 120 g', () async {
      expect(
        collectedGenericPiece(await _food(serverBanane)),
        _pieces(1, 120, InventoryAmountUnit.gram),
      );
    });

    for (final (name, server) in [
      ('Brot', serverBrot),
      ('Reis, gekocht', serverReisGekocht),
      ('Mehl', serverMehl),
      ('Milch', serverMilch),
    ]) {
      test(
        '$name has no counted portion: no piece, the cook is asked',
        () async {
          expect(collectedGenericPiece(await _food(server)), isNull);
        },
      );
    }
  });

  group('genericReplacementAmount ("Produkt wechseln", GF9)', () {
    test('1000 g replaced by Apfel stays 1000 g', () async {
      expect(
        genericReplacementAmount(
          vorratFood('Reis', left: 1000),
          await _food(serverApfel),
        ),
        _measure(1000, InventoryAmountUnit.gram),
      );
    });

    test('a pack of 1 l replaced by Milch is 1000 ml, in the unit of the '
        'new food', () async {
      expect(
        genericReplacementAmount(
          vorratFood(
            'Saft',
            weight: '1 l',
            left: 1000,
            unit: InventoryAmountUnit.milliliter,
          ),
          await _food(serverMilch),
        ),
        _measure(1000, InventoryAmountUnit.milliliter),
      );
    });

    test('6 pieces replaced by Apfel stay 6 pieces of its 125 g', () async {
      expect(
        genericReplacementAmount(
          vorratFood('Birnen', left: 6, unit: InventoryAmountUnit.piece),
          await _food(serverApfel),
        ),
        _pieces(6, 125, InventoryAmountUnit.gram),
      );
    });

    test('4 pieces of 50 g replaced by Reis (no pieces) are 200 g', () async {
      expect(
        genericReplacementAmount(
          vorratFood(
            'Brötchen',
            left: 4,
            unit: InventoryAmountUnit.piece,
            serving: 50,
          ),
          await _food(serverReisRoh),
        ),
        _measure(200, InventoryAmountUnit.gram),
      );
    });

    test('a food that names no amount: no amount', () async {
      final item = InventoryItem.create(
        id: 'x',
        name: 'Etwas',
        entryDate: DateTime.utc(2026, 12, 20),
        storeName: 'Aldi',
        quantity: 1,
      );
      expect(genericReplacementAmount(item, await _food(serverApfel)), isNull);
    });
  });

  group('productSearchReplacementAmount (S58, K73)', () {
    InventoryItem noAmount() => InventoryItem.create(
      id: 'x',
      name: 'Etwas',
      entryDate: DateTime.utc(2026, 12, 20),
      storeName: 'Aldi',
      quantity: 1,
    );

    CollectedAmount? amount(
      GenericFood food, {
      InventoryItem? replaced,
      List<InventoryItem>? vorrat = const [],
      bool hasVorratError = false,
      bool replacesProduct = true,
      bool isReceiptLine = false,
    }) => productSearchReplacementAmount(
      replaced: replaced,
      food: food,
      vorrat: vorrat,
      hasVorratError: hasVorratError,
      replacesProduct: replacesProduct,
      isReceiptLine: isReceiptLine,
    );

    test('nothing replaced: the smallest portion', () async {
      expect(
        amount(await _food(serverApfel)),
        _measure(90, InventoryAmountUnit.gram),
      );
    });

    test('the replaced item names 1000 g: 1000 g of the new food', () async {
      final reis = vorratFood('Reis', left: 1000);
      expect(
        amount(await _food(serverApfel), replaced: reis, vorrat: [reis]),
        _measure(1000, InventoryAmountUnit.gram),
      );
    });

    test('"Produkt ersetzen", the Vorrat cannot be read, the item names no '
        'amount: no amount, the cook is asked', () async {
      expect(
        amount(
          await _food(serverApfel),
          replaced: noAmount(),
          vorrat: null,
          hasVorratError: true,
        ),
        isNull,
      );
    });

    test(
      'in the Vorrat without an amount: no amount, never a portion',
      () async {
        final item = noAmount();
        expect(
          amount(await _food(serverApfel), replaced: item, vorrat: [item]),
          isNull,
        );
      },
    );

    test('not in the Vorrat and no amount: the smallest portion', () async {
      expect(
        amount(await _food(serverApfel), replaced: noAmount()),
        _measure(90, InventoryAmountUnit.gram),
      );
    });

    test('a receipt line, the Vorrat cannot be read: the smallest portion, '
        'as the line is no stock', () async {
      expect(
        amount(
          await _food(serverApfel),
          replaced: noAmount(),
          vorrat: null,
          hasVorratError: true,
          replacesProduct: false,
          isReceiptLine: true,
        ),
        _measure(90, InventoryAmountUnit.gram),
      );
    });

    test('a replaced item that is not a receipt line, the Vorrat cannot be '
        'read and it is not "Produkt ersetzen": it may be stock, so no '
        'amount', () async {
      expect(
        amount(
          await _food(serverApfel),
          replaced: noAmount(),
          vorrat: null,
          hasVorratError: true,
          replacesProduct: false,
        ),
        isNull,
      );
    });
  });

  group('collectedGenericResult', () {
    test('pieces become pieces of the food in the Vorrat', () async {
      final result = collectedGenericResult(
        baseItem: _base(),
        food: await _food(serverApfel),
        name: 'Apfel',
        amount: const CollectedPieces(6, 125, InventoryAmountUnit.gram),
        action: _eat,
      );
      final item = result.item;
      expect(item.name, 'Apfel');
      expect(item.amountUnit, InventoryAmountUnit.piece);
      expect(item.initialAmount / item.amountScale, 6);
      expect(item.servingQuantity, 125);
      expect(item.genericFood?.id, 'apfel');
      expect(result.action, _eat);
    });

    test('grams become grams under the name of the row', () async {
      final result = collectedGenericResult(
        baseItem: _base(),
        food: await _food(serverReisGekocht),
        name: 'Reis, gekocht',
        amount: const CollectedMeasure(160, InventoryAmountUnit.gram),
        action: _eat,
      );
      expect(result.item.name, 'Reis, gekocht');
      expect(result.item.amountUnit, InventoryAmountUnit.gram);
      expect(result.item.initialAmount, 160);
      expect(result.item.genericFood?.id, 'reis_gekocht');
    });

    test('packs are no amount of a generic food', () async {
      final food = await _food(serverApfel);
      expect(
        () => collectedGenericResult(
          baseItem: _base(),
          food: food,
          name: 'Apfel',
          amount: const CollectedPacks(1),
          action: _eat,
        ),
        throwsArgumentError,
      );
    });
  });
}
