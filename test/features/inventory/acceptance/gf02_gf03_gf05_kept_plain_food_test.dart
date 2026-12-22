import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';

import '../support/generic_food_server_examples.dart';

InventoryItem _base() => InventoryItem.create(
  id: 'item-1',
  name: '',
  entryDate: DateTime.utc(2026, 12, 22),
  storeName: '',
  quantity: 1,
);

Future<InventoryReceiptManualProductResult> _kept(
  Map<String, Object?> server, {
  required String name,
  required GenericFoodAmount amount,
  InventoryReceiptManualProductAction action =
      InventoryReceiptManualProductAction.addToInventory,
}) async => genericFoodResult(
  baseItem: _base(),
  food: await genericFoodFromServer(server),
  name: name,
  amount: amount,
  action: action,
);

InventoryItem _afterRestart(InventoryItem item) => InventoryItem.fromJson(
  jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>,
);

double _shown(InventoryItem item) => inventoryAmountToDisplayValue(
  amount: item.currentAmount,
  unit: item.amountUnit!,
  scale: item.amountScale,
);

void main() {
  group('GF2 the kept food has the name its search row showed', () {
    final rows = <(String, Map<String, Object?>, String)>[
      ('Apfel', serverApfel, 'Apfel'),
      ('Brot', serverToastbrot, 'Brot'),
      ('Reis, roh', serverReisRoh, 'Reis, roh'),
      ('Milch, 3,5 % Fett', serverMilch, 'Milch, 3,5 % Fett'),
    ];
    for (final (rowName, server, expected) in rows) {
      test(
        'GF2: "$rowName" is kept as "$expected", also after a restart',
        () async {
          final result = await _kept(
            server,
            name: rowName,
            amount: const GenericFoodMeasure(100),
          );

          expect(result.item.name, expected);
          expect(_afterRestart(result.item).name, expected);
        },
      );
    }
  });

  group(
    'GF3 the kept food has no brand, no barcode, no photo, a drawn icon',
    () {
      test(
        'GF3: Apfel keeps no brand, barcode or photo and its drawn icon',
        () async {
          final result = await _kept(
            serverApfel,
            name: 'Apfel',
            amount: const GenericFoodMeasure(90),
          );

          for (final item in [result.item, _afterRestart(result.item)]) {
            expect(item.brand, isNull);
            expect(item.barcode, isNull);
            expect(item.imageUrl, isNull);
            expect(item.icon, const ItemIcon.given('apfel'));
          }
        },
      );
    },
  );

  group('GF5 amounts are kept in pieces, grams or millilitres', () {
    test('GF5: 6 Stück of 125 g stay 6 Stück, also after a restart', () async {
      final result = await _kept(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(6, 125),
      );

      for (final item in [result.item, _afterRestart(result.item)]) {
        expect(item.name, 'Apfel');
        expect(item.amountUnit, InventoryAmountUnit.piece);
        expect(_shown(item), 6);
        expect(item.servingQuantity, 125);
        expect(item.initialAmount, item.currentAmount);
      }
    });

    test('GF5: 750 g stay 750 g, not Stück, also after a restart', () async {
      final result = await _kept(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodMeasure(750),
      );

      for (final item in [result.item, _afterRestart(result.item)]) {
        expect(item.amountUnit, InventoryAmountUnit.gram);
        expect(_shown(item), 750);
      }
    });

    test('GF5: Banane, 1 Stück of 120 g stays 1 Stück', () async {
      final result = await _kept(
        serverBanane,
        name: 'Banane',
        amount: const GenericFoodPieces(1, 120),
      );

      for (final item in [result.item, _afterRestart(result.item)]) {
        expect(item.amountUnit, InventoryAmountUnit.piece);
        expect(_shown(item), 1);
        expect(item.servingQuantity, 120);
      }
    });

    test('GF5: Mehl, 1000 g stays 1000 g', () async {
      final result = await _kept(
        serverMehl,
        name: 'Mehl',
        amount: const GenericFoodMeasure(1000),
      );

      for (final item in [result.item, _afterRestart(result.item)]) {
        expect(item.amountUnit, InventoryAmountUnit.gram);
        expect(_shown(item), 1000);
      }
    });

    test('GF5: Milch, 1000 ml stays 1000 ml, not g', () async {
      final result = await _kept(
        serverMilch,
        name: 'Milch, 3,5 % Fett',
        amount: const GenericFoodMeasure(1000),
      );

      for (final item in [result.item, _afterRestart(result.item)]) {
        expect(item.amountUnit, InventoryAmountUnit.milliliter);
        expect(_shown(item), 1000);
      }
    });
  });

  group('GF2/GF5 the values are those of the list, per 100 g or 100 ml', () {
    test('GF2: Apfel keeps its values per 100 g after a restart', () async {
      final result = await _kept(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodMeasure(90),
      );

      for (final item in [result.item, _afterRestart(result.item)]) {
        final nutrition = item.nutrition!;
        expect(nutrition.per100Kcal, 58);
        expect(nutrition.per100Fat, 0.5);
        expect(nutrition.per100Carbs, 11.7);
        expect(nutrition.per100Protein, 0.42);
      }
    });

    test('GF2: Reis, gekocht keeps 117 kcal per 100 g', () async {
      final result = await _kept(
        serverReisGekocht,
        name: 'Reis, gekocht',
        amount: const GenericFoodMeasure(160),
      );

      expect(result.item.nutrition!.per100Kcal, 117);
      expect(result.item.nutrition!.per100Fat, 0.35);
      expect(result.item.nutrition!.per100Carbs, 24.8);
      expect(result.item.nutrition!.per100Protein, 3.3);
    });
  });

  group('GF5 what the item keeps of the food, after a restart', () {
    test('GF5: id, unit and portions with the counted marks stay', () async {
      final apfel = await _kept(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(6, 125),
      );
      final reis = await _kept(
        serverReisRoh,
        name: 'Reis, roh',
        amount: const GenericFoodMeasure(1000),
      );
      final milch = await _kept(
        serverMilch,
        name: 'Milch, 3,5 % Fett',
        amount: const GenericFoodMeasure(1000),
      );

      final savedApfel = _afterRestart(apfel.item).genericFood!;
      expect(savedApfel.id, 'apfel');
      expect(savedApfel.unit, InventoryAmountUnit.gram);
      expect(portionSummary(savedApfel.portions), [
        ('small', '1 Stück, klein', 90.0, true),
        ('medium', '1 Stück, mittel', 125.0, true),
        ('large', '1 Stück, groß', 165.0, true),
      ]);
      final savedReis = _afterRestart(reis.item).genericFood!;
      expect(savedReis.id, 'reis_roh');
      expect(portionSummary(savedReis.portions), [
        ('portion', '1 Portion', 55.0, false),
      ]);
      final savedMilch = _afterRestart(milch.item).genericFood!;
      expect(savedMilch.unit, InventoryAmountUnit.milliliter);
      expect(portionSummary(savedMilch.portions), [
        ('glass_small', '1 Glas, klein', 150.0, false),
        ('glass', '1 Glas', 200.0, false),
      ]);
    });

    test('GF5: the whole item is the same after a restart', () async {
      final result = await _kept(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(6, 125),
      );

      expect(_afterRestart(result.item), result.item);
    });

    test('GF5: the stored product snapshot holds generic_food, an ordinary '
        'item holds none', () async {
      final result = await _kept(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodMeasure(90),
      );

      final stored = result.item.toJson()['product_snapshot'] as Map;
      expect(stored, contains('generic_food'));
      final ordinary = _base().toJson()['product_snapshot'] as Map;
      expect(ordinary, isNot(contains('generic_food')));
    });
  });

  group('GF5 the result shares nothing and asks for no barcode', () {
    for (final action in InventoryReceiptManualProductAction.values) {
      test('GF5: ${action.name} needs no catalog, no barcode prompt, no '
          'product', () async {
        final result = await _kept(
          serverApfel,
          name: 'Apfel',
          amount: const GenericFoodMeasure(90),
          action: action,
        );

        expect(result.action, action);
        expect(result.requiresGlobalPersistence, isFalse);
        expect(result.skipMissingBarcodePrompt, isTrue);
        expect(result.selectedProduct, isNull);
        expect(result.selectedGlobalFoodItemId, isNull);
        final sharing = FoodSharing.forNewItem(
          staysPrivate: result.item.staysPrivate,
          requiresGlobalPersistence: result.requiresGlobalPersistence,
          picksCatalogProduct: false,
          picksExternalProduct: false,
          hasBarcode: false,
        );
        expect(sharing.catalogProduct, isFalse);
        expect(sharing.barcodeCandidate, isFalse);
      });
    }
  });
}
