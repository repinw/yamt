// GF9: after "Produkt wechseln" away from the plain food "Apfel" (6 Stück of
// 125 g), a product whose own serving happens to be 125 g keeps it. The
// results come from the real editor controller, as the search page builds
// them.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart'
    hide InventoryReceiptManualProductAction;
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_search_request.dart';
import 'package:yamt/features/product_nutrition/domain/'
    'nutrition_label_ocr_models.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';

import '../support/generic_food_ways_support.dart';

const _barcode = '4000000000031';

const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 70,
  per100Fat: 0.2,
  per100SaturatedFat: 0.1,
  per100Carbs: 16,
  per100Sugar: 15,
  per100Protein: 0.3,
  per100Salt: 0,
);

InventoryReceiptManualProductResult _resultOf(
  InventoryReceiptManualProductSavePayload payload,
) => InventoryReceiptManualProductResult(
  item: payload.item,
  action: InventoryReceiptManualProductAction.addToInventory,
  selectedProduct: payload.selectedProduct,
  selectedGlobalFoodItemId: payload.selectedGlobalFoodItemId,
  requiresGlobalPersistence: payload.requiresGlobalPersistence,
  globalPackageWeight: payload.globalPackageWeight,
);

InventoryReceiptManualProductController _editor(
  ProviderContainer container,
  InventoryManualProductSearchRequest request,
) => container.read(
  inventoryReceiptManualProductControllerProvider(
    InventoryReceiptManualProductConfig(
      item: request.item,
      replacesPlainFood: request.replacesPlainFood,
    ),
  ).notifier,
);

/// The result of picking [product] from "Zuletzt" in the editor.
InventoryReceiptManualProductResult Function(
  InventoryManualProductSearchRequest,
)
_pickedRecent(InventoryItem product) => (request) {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  final payload = (_editor(
    container,
    request,
  )..applyRecentItem(product)).buildSavePayload();
  expect(payload, isNotNull, reason: 'the editor saves "${product.name}"');
  return _resultOf(payload!);
};

InventoryItem _recent(
  String name, {
  required String weight,
  String? catalogId,
  double serving = 125,
}) => InventoryItem.create(
  id: 'recent-$name',
  name: name,
  entryDate: DateTime.utc(2026, 12, 20),
  storeName: 'Manual',
  quantity: 1,
  weight: weight,
  globalFoodItemId: catalogId,
  servingSize: '${serving.round()} g',
  servingQuantity: serving,
  servingQuantityUnit: 'g',
  nutrition: _nutrition,
).withDerivedAmount();

void main() {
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

  String saw(InventoryItem item) =>
      'saw ${item.servingQuantity} ${item.servingQuantityUnit}';

  for (final catalogId in <String?>['catalog-aepfel', null]) {
    final withId = catalogId == null ? 'without' : 'with';
    testWidgets('GF9: "Äpfel", 6 Stück, from "Zuletzt" $withId a catalog id, '
        'own 125 g per piece: 6 Stück of 125 g', (tester) async {
      final rig = await open(tester);
      rig.handOverFrom = _pickedRecent(
        _recent('Äpfel', weight: '6 Stück', catalogId: catalogId),
      );

      await rig.swapTo(tester, null);

      final item = rig.app.vorrat.items.single;
      expect(item.name, 'Äpfel');
      expect(item.amountUnit, InventoryAmountUnit.piece);
      expect(item.servingQuantity, 125, reason: saw(item));
      expect(item.genericFood, isNull);
    });

    testWidgets('GF9: "Joghurt Katalog", 500 g, from "Zuletzt" $withId a '
        'catalog id, own serving of 125 g: the 125 g stay', (tester) async {
      final rig = await open(tester);
      rig.handOverFrom = _pickedRecent(
        _recent('Joghurt Katalog', weight: '500 g', catalogId: catalogId),
      );

      await rig.swapTo(tester, null);

      final item = rig.app.vorrat.items.single;
      expect(item.name, 'Joghurt Katalog');
      expect(item.servingQuantity, 125, reason: saw(item));
      expect(item.genericFood, isNull);
    });
  }

  testWidgets('GF9: "Joghurt", 500 g, barcode, the label photo reads a '
      'portion of 125 g: the portion stays on the item and goes to the '
      'catalog', (tester) async {
    final rig = await open(tester);
    rig.handOverFrom = (request) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final editor = _editor(container, request)
        ..applyNutritionLabelDraft(
          const NutritionLabelOcrDraft(
            barcode: '',
            per100Kj: 293,
            per100Kcal: 70,
            per100Fat: 0.2,
            per100SaturatedFat: 0.1,
            per100Carbs: 16,
            per100Sugar: 15,
            per100Protein: 0.3,
            per100Salt: 0,
            servingSizeLabel: 'pro Portion (125 g)',
            servingQuantity: 125,
            servingUnit: 'g',
          ),
        )
        ..updateNameText('Joghurt')
        ..updateWeightAmount('500')
        ..updateWeightUnit(InventoryAmountUnit.gram)
        ..updateBarcode(_barcode);
      final payload = editor.buildSavePayload();
      expect(payload, isNotNull, reason: 'the editor saves "Joghurt"');
      return _resultOf(payload!);
    };

    await rig.swapTo(tester, null);

    final item = rig.app.vorrat.items.single;
    expect(item.name, 'Joghurt');
    expect(item.servingQuantity, 125, reason: saw(item));
    final shared = rig.others.catalog.appendedItems.where(
      (product) => product.name == 'Joghurt',
    );
    expect(shared, isNotEmpty, reason: 'the product reaches the catalog');
    expect(
      shared.single.servingQuantity,
      125,
      reason: 'saw ${shared.single.servingQuantity} in the catalog',
    );
  });
}
