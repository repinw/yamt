// What saving a collected generic food writes and what the Vorrat page of one
// collects (K34, K37).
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
  group('collectedResultToSave', () {
    Future<InventoryReceiptManualProductResult> generic() async =>
        collectedGenericResult(
          baseItem: _base(),
          food: await _food(serverApfel),
          name: 'Apfel',
          amount: const CollectedMeasure(90, InventoryAmountUnit.gram),
          action: _eat,
        );

    test('a generic food is built again from the collected amount', () async {
      final saved = collectedResultToSave(
        await generic(),
        const CollectedMeasure(180, InventoryAmountUnit.gram),
      );
      expect(saved.item.name, 'Apfel');
      expect(saved.item.initialAmount, 180);
      expect(saved.item.genericFood?.id, 'apfel');
    });

    test('a generic food collected in pieces is saved in pieces', () async {
      final saved = collectedResultToSave(
        await generic(),
        const CollectedPieces(3, 125, InventoryAmountUnit.gram),
      );
      expect(saved.item.amountUnit, InventoryAmountUnit.piece);
      expect(saved.item.initialAmount / saved.item.amountScale, 3);
    });

    test('packs leave a generic food as it is', () async {
      final result = await generic();
      expect(collectedResultToSave(result, const CollectedPacks(2)), result);
    });

    test('every other product stays as it is', () {
      final product = InventoryReceiptManualProductResult(
        item: vorratFood('Skyr'),
        action: _eat,
      );
      expect(
        collectedResultToSave(
          product,
          const CollectedMeasure(300, InventoryAmountUnit.gram),
        ),
        same(product),
      );
    });
  });

  group('collectedPageAmount (K34)', () {
    test('a product counts its packs', () {
      final item = vorratFood('Skyr', quantity: 2);
      expect(
        collectedPageAmount(item, null),
        isA<CollectedPacks>().having((p) => p.count, 'count', 2),
      );
    });

    test('a generic food in pieces counts its pieces', () async {
      final item = collectedGenericResult(
        baseItem: _base(),
        food: await _food(serverApfel),
        name: 'Apfel',
        amount: const CollectedPieces(6, 125, InventoryAmountUnit.gram),
        action: _eat,
      ).item;
      expect(
        collectedPageAmount(item, null),
        _pieces(6, 125, InventoryAmountUnit.gram),
      );
    });

    test('a generic food in grams is one amount in grams', () async {
      final item = collectedGenericResult(
        baseItem: _base(),
        food: await _food(serverMehl),
        name: 'Mehl',
        amount: const CollectedMeasure(750, InventoryAmountUnit.gram),
        action: _eat,
      ).item;
      expect(
        collectedPageAmount(item, null),
        _measure(750, InventoryAmountUnit.gram),
      );
    });
  });
}
