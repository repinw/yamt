import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/scanner/data/adapters/'
    'yamt_receipt_manual_product_picker.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';

void main() {
  group('YamtReceiptManualProductPicker', () {
    test('mapResultToCandidate maps inventory item and nutrition cleanly', () {
      final now = DateTime.now();
      final item = InventoryItem.create(
        id: 'inv-item-123',
        name: 'Hafermilch Barista',
        entryDate: now,
        storeName: 'Rewe',
        quantity: 1,
        brand: 'Oatly',
        barcode: '7394376616037',
        weight: '1000 ml',
        nutrition: const GlobalFoodNutrition(
          qualityStatus: GlobalFoodNutritionQualityStatus.verified,
          per100Kcal: 59,
          per100Fat: 3,
          per100Carbs: 6.6,
          per100Protein: 1,
        ),
      );

      final result = InventoryReceiptManualProductResult(
        item: item,
        action: InventoryReceiptManualProductAction.addToInventory,
        selectedGlobalFoodItemId: 'global-food-456',
      );

      final candidate = YamtReceiptManualProductPicker.mapResultToCandidate(
        result,
      );

      expect(candidate.id, 'global-food-456');
      expect(candidate.name, 'Hafermilch Barista');
      expect(candidate.brand, 'Oatly');
      expect(candidate.barcode, '7394376616037');
      expect(candidate.packageSize, '1000 ml');
      expect(candidate.source, CandidateSource.manualSearch);
      expect(candidate.hasNutrition, isTrue);
      expect(candidate.kcal, 59.0);
      expect(candidate.fat, 3.0);
      expect(candidate.carbs, 6.6);
      expect(candidate.protein, 1.0);
    });

    test('mapResultToCandidate keeps the weight of one piece', () {
      final item = InventoryItem.create(
        id: 'eggs',
        name: 'Eier',
        entryDate: DateTime(2026, 10, 7),
        storeName: 'Rewe',
        quantity: 1,
        weight: '10 Stück',
        servingQuantity: 60,
        servingQuantityUnit: 'g',
      );

      final candidate = YamtReceiptManualProductPicker.mapResultToCandidate(
        InventoryReceiptManualProductResult(
          item: item,
          action: InventoryReceiptManualProductAction.addToInventory,
        ),
      );

      expect(candidate.servingQuantity, 60);
      expect(candidate.servingQuantityUnit, 'g');
    });

    test('mapResultToCandidate handles null nutrition gracefully', () {
      final now = DateTime.now();
      final item = InventoryItem.create(
        id: 'inv-item-789',
        name: 'Apfel lose',
        entryDate: now,
        storeName: 'Aldi',
        quantity: 1,
      );

      final result = InventoryReceiptManualProductResult(
        item: item,
        action: InventoryReceiptManualProductAction.addToInventory,
      );

      final candidate = YamtReceiptManualProductPicker.mapResultToCandidate(
        result,
      );

      expect(candidate.id, 'inv-item-789');
      expect(candidate.name, 'Apfel lose');
      expect(candidate.hasNutrition, isFalse);
      expect(candidate.nutrition, isNull);
    });

    InventoryItem itemOf({
      String id = 'inv-1',
      String? barcode,
      bool aiEstimated = false,
    }) => InventoryItem.create(
      id: id,
      name: 'Booster Mate-Mango',
      entryDate: DateTime(2026, 12, 17),
      storeName: 'Rewe',
      quantity: 1,
      barcode: barcode,
      aiEstimated: aiEstimated,
    );

    ProductCandidate map(
      InventoryItem item, {
      String? catalogId,
      bool persist = true,
    }) => YamtReceiptManualProductPicker.mapResultToCandidate(
      InventoryReceiptManualProductResult(
        item: item,
        action: InventoryReceiptManualProductAction.addToInventory,
        selectedGlobalFoodItemId: catalogId,
        requiresGlobalPersistence: persist,
      ),
    );

    test('a product typed without a catalog id is created', () {
      final candidate = map(itemOf());

      expect(candidate.source, CandidateSource.created);
      expect(candidate.requiresPersistence, isTrue);
    });

    test('an AI estimate is an aiEstimate, also with a catalog id', () {
      expect(
        map(itemOf(aiEstimated: true), persist: false).source,
        CandidateSource.aiEstimate,
      );
      expect(
        map(itemOf(aiEstimated: true), catalogId: 'g1').source,
        CandidateSource.aiEstimate,
      );
    });

    test('a product with a catalog id is a manual search pick', () {
      final candidate = map(itemOf(), catalogId: 'g1', persist: false);

      expect(candidate.source, CandidateSource.manualSearch);
      expect(candidate.requiresPersistence, isFalse);
    });

    test('requiresPersistence follows the result', () {
      expect(map(itemOf(), catalogId: 'g1').requiresPersistence, isTrue);
      expect(
        map(itemOf(), catalogId: 'g1', persist: false).requiresPersistence,
        isFalse,
      );
    });

    test('without a catalog id and barcode the id is the item id', () {
      expect(map(itemOf(id: 'inv-77')).id, 'inv-77');
    });

    test('a catalog id wins over the barcode', () {
      expect(map(itemOf(barcode: '4260123456789'), catalogId: 'g1').id, 'g1');
    });

    test('with a barcode the id follows the barcode, not the item id', () {
      final a = map(itemOf(barcode: '4260123456789'));
      final b = map(itemOf(id: 'inv-2', barcode: '4260123456789'));
      final other = map(itemOf(barcode: '4260123456790'));

      expect(a.id, b.id);
      expect(a.id, isNot('inv-1'));
      expect(a.id, isNot(other.id));
    });
  });
}
