import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';

import '../support/generic_food_ways_support.dart';

Future<InventoryItem> _apfelInPieces() async => (await plainFoodResult(
  serverApfel,
  name: 'Apfel',
  amount: const GenericFoodPieces(6, 125),
)).item.copyWith(id: 'apfel-1');

InventoryItem _aiFood() {
  const per100 = GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
    per100Kcal: 160,
    per100Protein: 5,
    per100Carbs: 25,
    per100Fat: 4,
  );
  const estimate = FoodEstimate(
    name: 'Teller Nudeln',
    portionGrams: 400,
    kcalLean: 500,
    kcalRich: 900,
    per100: per100,
    ingredients: [],
  );
  final item = InventoryItem.create(
    id: 'ai-1',
    name: 'Teller Nudeln',
    entryDate: DateTime.now(),
    storeName: 'Manual',
    quantity: 1,
    weight: '400 g',
    nutrition: per100,
    aiEstimated: true,
  ).withDerivedAmount();
  return item.copyWith(
    productSnapshot: item.productSnapshot.copyWith(
      aiEstimate: const SavedFoodEstimate(
        estimate: estimate,
        level: FoodEstimateLevel.normal,
        description: '',
      ),
      icon: const ItemIcon.given('nudeln'),
    ),
  );
}

InventoryItem _only(HubRig rig) {
  expect(rig.app.vorrat.items, hasLength(1));
  return rig.app.vorrat.items.single;
}

void main() {
  for (final (label, start) in <(String, Future<InventoryItem> Function())>[
    ('a plain food', _apfelInPieces),
  ]) {
    testWidgets('GF9: "Produkt wechseln" on $label opens the search page '
        'with an item that is neither', (tester) async {
      final original = await start();
      final rig = await pumpVorratWithHub(
        tester,
        items: [original],
        openItemId: original.id,
      );

      await rig.swapTo(tester, null);

      final request = rig.request;
      expect(request, isNotNull, reason: 'the search page was opened');
      final item = request!.item;
      expect(item.genericFood, isNull, reason: 'no plain food');
      expect(item.aiEstimated, isFalse, reason: 'no AI mark');
      expect(item.productSnapshot.aiEstimate, isNull);
      expect(item.icon, isNull, reason: 'no old icon');
      expect(item.name, original.name);
      expect(item.brand, original.brand);
      expect(item.currentAmount, original.currentAmount);
      expect(item.servingQuantity, original.servingQuantity);
      expect(item.servingQuantityUnit, original.servingQuantityUnit);
    });

    testWidgets('GF9: a product typed with a barcode for $label is no plain '
        'food and is shared', (tester) async {
      final original = await start();
      final rig = await pumpVorratWithHub(
        tester,
        items: [original],
        openItemId: original.id,
      );
      rig.handOverFrom = (request) => InventoryReceiptManualProductResult(
        item: request.item.copyWith(
          name: 'Eigenes Produkt',
          barcode: '4000000000031',
        ),
        action: InventoryReceiptManualProductAction.addToInventory,
      );

      await rig.swapTo(tester, null);

      final item = _only(rig);
      expect(item.name, 'Eigenes Produkt');
      expect(item.genericFood, isNull);
      expect(item.aiEstimated, isFalse);
      expect(item.productSnapshot.aiEstimate, isNull);
      rig.others.expectBrandProductShared();
    });

    testWidgets('GF9: a product typed without a barcode for $label is no '
        'plain food and private', (tester) async {
      final original = await start();
      final rig = await pumpVorratWithHub(
        tester,
        items: [original],
        openItemId: original.id,
      );
      rig.handOverFrom = (request) => InventoryReceiptManualProductResult(
        item: request.item.copyWith(name: 'Eigenes Produkt'),
        action: InventoryReceiptManualProductAction.addToInventory,
      );

      await rig.swapTo(tester, null);

      final item = _only(rig);
      expect(item.name, 'Eigenes Produkt');
      expect(item.genericFood, isNull);
      expect(item.aiEstimated, isFalse);
      expect(item.productSnapshot.aiEstimate, isNull);
      rig.others.expectNothing();
    });
  }

  group('an AI food keeps its estimate and stays private', () {
    Future<HubRig> open(WidgetTester tester) {
      final ai = _aiFood();
      return pumpVorratWithHub(tester, items: [ai], openItemId: ai.id);
    }

    testWidgets('GF9: the request of "Produkt wechseln" keeps the AI item '
        'as it is', (tester) async {
      final original = _aiFood();
      final rig = await open(tester);

      await rig.swapTo(tester, null);

      final item = rig.request!.item;
      expect(item.aiEstimated, isTrue);
      expect(item.productSnapshot.aiEstimate, isNotNull);
      expect(item.genericFood, isNull);
      expect(item.name, original.name);
      expect(item.currentAmount, original.currentAmount);
    });

    for (final barcode in <String?>['4000000000031', null]) {
      testWidgets(
        'GF9: a product typed ${barcode == null ? 'without' : 'with'} '
        'a barcode on an AI food stays an AI estimate and shares '
        'nothing',
        (tester) async {
          final rig = await open(tester);
          rig.handOverFrom = (request) => InventoryReceiptManualProductResult(
            item: request.item.copyWith(
              name: 'Eigener Teller',
              barcode: barcode,
            ),
            action: InventoryReceiptManualProductAction.addToInventory,
          );

          await rig.swapTo(tester, null);

          final item = _only(rig);
          expect(item.name, 'Eigener Teller');
          expect(item.aiEstimated, isTrue);
          expect(item.productSnapshot.aiEstimate, isNotNull);
          expect(item.genericFood, isNull);
          rig.others.expectNothing();
        },
      );
    }

    testWidgets('GF9: a real product picked for an AI food ends the '
        'estimate and is shared as today', (tester) async {
      final rig = await open(tester);

      await rig.swapTo(tester, langkornreisFromSearch());

      final item = _only(rig);
      expect(item.name, 'Langkornreis');
      expect(item.aiEstimated, isFalse);
      expect(item.productSnapshot.aiEstimate, isNull);
      rig.others.expectBrandProductShared();
    });
  });
}
