import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart'
    hide InventoryReceiptManualProductAction;
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_search_request.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';

import '../support/generic_food_ways_support.dart';

const _barcode = '4000000000031';

/// What the search page hands over when the cook types a product into the
/// editor that the request opened with, and saves it.
InventoryReceiptManualProductResult Function(
  InventoryManualProductSearchRequest,
)
_typed({
  required String name,
  required String weight,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
  String? barcode,
  String? pieceWeight,
}) => (request) {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  final controller =
      container.read(
          inventoryReceiptManualProductControllerProvider(
            InventoryReceiptManualProductConfig(
              item: request.item,
              replacesPlainFood: request.replacesPlainFood,
            ),
          ).notifier,
        )
        ..updateNameText(name)
        ..updateWeightAmount(weight)
        ..updateWeightUnit(unit);
  if (barcode == null) {
    controller.updateHasNoBarcode(value: true);
  } else {
    controller.updateBarcode(barcode);
  }
  if (pieceWeight != null) controller.updatePieceWeightText(pieceWeight);
  final payload = controller.buildSavePayload();
  expect(payload, isNotNull, reason: 'the editor saves "$name"');
  return InventoryReceiptManualProductResult(
    item: payload!.item,
    action: InventoryReceiptManualProductAction.addToInventory,
    selectedProduct: payload.selectedProduct,
    selectedGlobalFoodItemId: payload.selectedGlobalFoodItemId,
    requiresGlobalPersistence: payload.requiresGlobalPersistence,
    globalPackageWeight: payload.globalPackageWeight,
  );
};

/// What the search page hands over when the cook picks [product] from
/// "Zuletzt" in the editor that the request opened with.
InventoryReceiptManualProductResult Function(
  InventoryManualProductSearchRequest,
)
_pickedRecent(InventoryItem product) => (request) {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  final controller = container.read(
    inventoryReceiptManualProductControllerProvider(
      InventoryReceiptManualProductConfig(
        item: request.item,
        replacesPlainFood: request.replacesPlainFood,
      ),
    ).notifier,
  )..applyRecentItem(product);
  final payload = controller.buildSavePayload();
  expect(payload, isNotNull, reason: 'the editor saves "${product.name}"');
  return InventoryReceiptManualProductResult(
    item: payload!.item,
    action: InventoryReceiptManualProductAction.addToInventory,
    selectedProduct: payload.selectedProduct,
    selectedGlobalFoodItemId: payload.selectedGlobalFoodItemId,
    requiresGlobalPersistence: payload.requiresGlobalPersistence,
    globalPackageWeight: payload.globalPackageWeight,
  );
};

/// A product the cook ate or stocked before, counted in grams, with
/// [catalogId] of the shared catalog when it has one.
InventoryItem _recentProduct({String? catalogId, double? servingGrams}) =>
    InventoryItem.create(
      id: 'recent-1',
      name: 'Apfelmus Katalog',
      entryDate: DateTime.utc(2026, 12, 20),
      storeName: 'Manual',
      quantity: 1,
      weight: '710 g',
      globalFoodItemId: catalogId,
      servingSize: servingGrams == null ? null : '${servingGrams.round()} g',
      servingQuantity: servingGrams,
      servingQuantityUnit: servingGrams == null ? null : 'g',
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 70,
        per100Fat: 0.2,
        per100SaturatedFat: 0.1,
        per100Carbs: 16,
        per100Sugar: 15,
        per100Protein: 0.3,
        per100Salt: 0,
      ),
    );

typedef _Food = ({
  String label,
  Map<String, Object?> server,
  String name,
  double pieceWeight,
});

const _foods = <_Food>[
  (label: 'Apfel', server: serverApfel, name: 'Apfel', pieceWeight: 125),
  (label: 'Ei, roh', server: serverEi, name: 'Ei, roh', pieceWeight: 55),
];

void main() {
  for (final food in _foods) {
    Future<HubRig> open(WidgetTester tester) async {
      final plain = (await plainFoodResult(
        food.server,
        name: food.name,
        amount: GenericFoodPieces(6, food.pieceWeight),
      )).item.copyWith(id: 'plain-1');
      return await pumpVorratWithHub(
        tester,
        items: [plain],
        openItemId: 'plain-1',
      );
    }

    InventoryItem only(HubRig rig) {
      expect(rig.app.vorrat.items, hasLength(1));
      return rig.app.vorrat.items.single;
    }

    void expectNoPiece(InventoryItem item) {
      expect(item.genericFood, isNull, reason: 'no portion "1 Stück"');
      expect(
        item.servingQuantity,
        isNot(food.pieceWeight),
        reason: 'no "Gramm pro Stück" of the plain food',
      );
    }

    testWidgets('GF9: ${food.label} -> "Apfelmus", 710 g, with a barcode: '
        'no piece, shared without it', (tester) async {
      final rig = await open(tester);
      rig.handOverFrom = _typed(
        name: 'Apfelmus',
        weight: '710',
        barcode: _barcode,
      );

      await rig.swapTo(tester, null);

      final item = only(rig);
      expect(item.name, 'Apfelmus');
      expectNoPiece(item);
      final shared = rig.others.catalog.appendedItems;
      expect(shared.map((product) => product.name), contains('Apfelmus'));
      for (final product in shared) {
        expect(product.servingQuantity, isNot(food.pieceWeight));
      }
      expect(rig.others.barcodes.calls.map((call) => call.barcode), [_barcode]);
    });

    testWidgets('GF9: ${food.label} -> "Apfelmus", 710 g, no barcode: no '
        'piece, nothing shared', (tester) async {
      final rig = await open(tester);
      rig.handOverFrom = _typed(name: 'Apfelmus', weight: '710');

      await rig.swapTo(tester, null);

      final item = only(rig);
      expect(item.name, 'Apfelmus');
      expectNoPiece(item);
      rig.others.expectNothing();
    });

    for (final (typedWeight, expected) in <(String?, double)>[
      (null, food.pieceWeight),
      ('150', 150),
    ]) {
      testWidgets('GF9: ${food.label} -> "Äpfel Braeburn", 6 Stück, '
          'barcode, "Gramm pro Stück" ${typedWeight ?? 'left'}: 6 Stück of '
          '${expected.round()} g, shared with it', (tester) async {
        final rig = await open(tester);
        rig.handOverFrom = _typed(
          name: 'Äpfel Braeburn',
          weight: '6',
          unit: InventoryAmountUnit.piece,
          barcode: _barcode,
          pieceWeight: typedWeight,
        );

        await rig.swapTo(tester, null);

        final item = only(rig);
        expect(item.name, 'Äpfel Braeburn');
        expect(item.amountUnit, InventoryAmountUnit.piece);
        expect(
          inventoryAmountToDisplayValue(
            amount: item.currentAmount,
            unit: item.amountUnit!,
            scale: item.amountScale,
          ),
          6,
        );
        expect(item.servingQuantity, expected);
        expect(item.genericFood, isNull);
        final shared = rig.others.catalog.appendedItems.where(
          (product) => product.name == 'Äpfel Braeburn',
        );
        expect(shared, isNotEmpty);
        expect(shared.single.servingQuantity, expected);
      });
    }
  }

  group('a product of the shared catalog picked for a plain food', () {
    Future<HubRig> open(WidgetTester tester) async {
      final plain = (await plainFoodResult(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(6, 125),
      )).item.copyWith(id: 'plain-1');
      return await pumpVorratWithHub(
        tester,
        items: [plain],
        openItemId: 'plain-1',
      );
    }

    for (final catalogId in <String?>['catalog-apfelmus', null]) {
      testWidgets(
        'GF9: a recent product ${catalogId == null ? 'without' : 'with'} '
        'a catalog id, counted in g, no serving of its own: no piece of '
        '125 g on the item',
        (tester) async {
          final rig = await open(tester);
          rig.handOverFrom = _pickedRecent(
            _recentProduct(catalogId: catalogId),
          );

          await rig.swapTo(tester, null);

          final item = rig.app.vorrat.items.single;
          expect(item.name, 'Apfelmus Katalog');
          expect(item.genericFood, isNull);
          expect(
            item.servingQuantity,
            isNot(125),
            reason: 'saw ${item.servingQuantity} ${item.servingQuantityUnit}',
          );
        },
      );
    }

    testWidgets('GF9: control, a recent product with a catalog id and a '
        'serving of its own of 30 g: the 30 g stay', (tester) async {
      final rig = await open(tester);
      rig.handOverFrom = _pickedRecent(
        _recentProduct(catalogId: 'catalog-apfelmus', servingGrams: 30),
      );

      await rig.swapTo(tester, null);

      final item = rig.app.vorrat.items.single;
      expect(item.name, 'Apfelmus Katalog');
      expect(item.servingQuantity, 30);
    });

    testWidgets('GF9: "Eier", 10 Stück, from "Zuletzt" with a catalog id and '
        'no weight per piece: no 125 g on the item, none shared', (
      tester,
    ) async {
      final rig = await open(tester);
      final eier = InventoryItem.create(
        id: 'recent-eier',
        name: 'Eier',
        entryDate: DateTime.utc(2026, 12, 20),
        storeName: 'Manual',
        quantity: 1,
        weight: '10 Stück',
        globalFoodItemId: 'catalog-eier',
        nutrition: _recentProduct().nutrition,
      ).withDerivedAmount();
      rig.handOverFrom = _pickedRecent(eier);

      await rig.swapTo(tester, null);

      final item = rig.app.vorrat.items.single;
      expect(item.name, 'Eier');
      expect(item.amountUnit, InventoryAmountUnit.piece);
      expect(
        item.servingQuantity,
        isNot(125),
        reason: 'saw ${item.servingQuantity} ${item.servingQuantityUnit}',
      );
      for (final product in rig.others.catalog.appendedItems) {
        expect(product.servingQuantity, isNot(125));
      }
    });
  });
}
