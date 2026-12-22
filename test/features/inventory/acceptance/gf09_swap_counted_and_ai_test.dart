import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';

import '../support/generic_food_ways_support.dart';
import 'acceptance_harness.dart';

InventoryReceiptManualProductResult _aiEstimate() {
  const estimate = FoodEstimate(
    name: 'Teller Nudeln',
    portionGrams: 400,
    kcalLean: 500,
    kcalRich: 900,
    per100: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 160,
      per100Protein: 5,
      per100Carbs: 25,
      per100Fat: 4,
    ),
    ingredients: [],
  );
  final item = InventoryItem.create(
    id: 'ai-1',
    name: 'Teller Nudeln',
    entryDate: DateTime.now(),
    storeName: 'Manual',
    quantity: 1,
    initialAmount: 400,
    currentAmount: 400,
    amountUnit: InventoryAmountUnit.gram,
    weight: '400 g',
    nutrition: estimate.per100,
    aiEstimated: true,
  );
  return InventoryReceiptManualProductResult(
    item: item.copyWith(
      productSnapshot: item.productSnapshot.copyWith(
        aiEstimate: const SavedFoodEstimate(
          estimate: estimate,
          level: FoodEstimateLevel.normal,
          description: '',
        ),
      ),
    ),
    action: InventoryReceiptManualProductAction.addToInventory,
    requiresGlobalPersistence: false,
    skipMissingBarcodePrompt: true,
  );
}

InventoryItem _only(HubRig rig) {
  expect(rig.app.vorrat.items, hasLength(1));
  return rig.app.vorrat.items.single;
}

void main() {
  testWidgets('GF9: a swap to a counted plain food keeps the weight of one '
      'piece', (tester) async {
    final rig = await pumpVorratWithHub(
      tester,
      items: [pack('b1', 500, name: 'Bananen')],
      openItemId: 'b1',
    );

    await rig.swapTo(
      tester,
      await plainFoodResult(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(6, 125),
      ),
    );

    final item = _only(rig);
    expect(item.name, 'Apfel');
    expect(item.genericFood, isNotNull);
    expect(item.servingQuantity, 125);
    expect(item.servingQuantityUnit, 'g');
  });

  testWidgets('GF9: plain food to an AI estimate and back leaves nothing of '
      'the other one', (tester) async {
    final rig = await pumpVorratWithHub(
      tester,
      items: [
        (await plainFoodResult(
          serverReisRoh,
          name: 'Reis, roh',
          amount: const GenericFoodMeasure(1000),
        )).item.copyWith(id: 'reis-1'),
      ],
      openItemId: 'reis-1',
    );

    await rig.swapTo(tester, _aiEstimate());

    var item = _only(rig);
    expect(item.name, 'Teller Nudeln');
    expect(item.aiEstimated, isTrue);
    expect(item.productSnapshot.aiEstimate, isNotNull);
    expect(item.genericFood, isNull, reason: 'nothing of the plain food');
    expect(item.icon, isNot(const ItemIcon.given('reis')));
    expect(item.nutrition?.per100Kcal, 160);

    await rig.swapTo(
      tester,
      await plainFoodResult(
        serverReisRoh,
        name: 'Reis, roh',
        amount: const GenericFoodMeasure(1000),
      ),
    );

    item = _only(rig);
    expect(item.name, 'Reis, roh');
    expect(item.genericFood, isNotNull);
    expect(item.aiEstimated, isFalse, reason: 'nothing of the estimate');
    expect(item.productSnapshot.aiEstimate, isNull);
    expect(item.nutrition?.per100Kcal, 351);
    expect(item.icon, const ItemIcon.given('reis'));
    rig.others.expectNothing();
  });
}
