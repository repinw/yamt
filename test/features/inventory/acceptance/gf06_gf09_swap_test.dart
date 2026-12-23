import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';

import '../support/generic_food_ways_support.dart';
import 'acceptance_harness.dart';

Future<InventoryItem> _reisRoh() async => (await plainFoodResult(
  serverReisRoh,
  name: 'Reis, roh',
  amount: const GenericFoodMeasure(1000),
)).item.copyWith(id: 'reis-1');

Future<InventoryReceiptManualProductResult> _reisFromSearch() =>
    plainFoodResult(
      serverReisRoh,
      name: 'Reis, roh',
      amount: const GenericFoodMeasure(1000),
    );

InventoryItem _only(HubRig rig) {
  expect(rig.app.vorrat.items, hasLength(1), reason: 'one item in the Vorrat');
  return rig.app.vorrat.items.single;
}

void main() {
  testWidgets('GF6: "Produkt wechseln" on a Vorrat item, the plain food '
      'picked: the item is the plain food and nothing is shared', (
    tester,
  ) async {
    final rig = await pumpVorratWithHub(
      tester,
      items: [pack('b1', 500, name: 'Bananen')],
      openItemId: 'b1',
    );

    await rig.swapTo(tester, await _reisFromSearch());

    final item = _only(rig);
    expect(item.name, 'Reis, roh');
    expect(item.genericFood, isNotNull);
    expect(item.brand, isNull);
    expect(item.barcode, isNull);
    expect(item.icon, const ItemIcon.given('reis'));
    expect(find.byKey(barcodeQuestionKey), findsNothing);
    rig.others.expectNothing();
  });

  testWidgets('GF6: control, a brand product picked in the same swap is '
      'shared with its barcode', (tester) async {
    final rig = await pumpVorratWithHub(
      tester,
      items: [pack('b1', 500, name: 'Bananen')],
      openItemId: 'b1',
    );

    await rig.swapTo(tester, langkornreisFromSearch());

    expect(_only(rig).name, 'Langkornreis');
    rig.others.expectBrandProductShared();
  });

  testWidgets('GF9: Reis, roh swapped to "Langkornreis" of "Ja!" is that '
      'product, shared, no longer a plain food, amount stays 1000 g', (
    tester,
  ) async {
    final rig = await pumpVorratWithHub(
      tester,
      items: [await _reisRoh()],
      openItemId: 'reis-1',
    );

    await rig.swapTo(tester, langkornreisFromSearch());

    final item = _only(rig);
    expect(item.name, 'Langkornreis');
    expect(item.brand, 'Ja!');
    expect(item.nutrition?.per100Kcal, 349);
    expect(item.imageUrl, 'https://example.com/langkornreis.jpg');
    expect(item.genericFood, isNull);
    expect(item.staysPrivate, isFalse);
    expect(item.icon, isNot(const ItemIcon.given('reis')));
    expect(item.currentAmount, 1000);
    expect(item.amountUnit, InventoryAmountUnit.gram);
    rig.others.expectBrandProductShared();
    expect(
      rig.others.catalog.appendedItems.map((product) => product.name),
      contains('Langkornreis'),
    );
  });

  testWidgets('GF9: swapped back to the plain food, it is the plain food '
      'again, private, and the swap back shares nothing more', (tester) async {
    final rig = await pumpVorratWithHub(
      tester,
      items: [await _reisRoh()],
      openItemId: 'reis-1',
    );
    await rig.swapTo(tester, langkornreisFromSearch());
    final catalogBefore = rig.others.catalog.appendedItems.length;
    final barcodesBefore = rig.others.barcodes.calls.length;
    final sharedServingsBefore = rig.others.servings.shared.length;

    await rig.swapTo(tester, await _reisFromSearch());

    final item = _only(rig);
    expect(item.name, 'Reis, roh');
    expect(item.genericFood, isNotNull);
    expect(item.brand, isNull);
    expect(item.barcode, isNull);
    expect(item.imageUrl, isNull);
    expect(item.nutrition?.per100Kcal, 351);
    expect(item.icon, const ItemIcon.given('reis'));
    expect(item.staysPrivate, isTrue);
    expect(rig.others.catalog.appendedItems, hasLength(catalogBefore));
    expect(rig.others.barcodes.calls, hasLength(barcodesBefore));
    expect(rig.others.servings.shared, hasLength(sharedServingsBefore));
  });

  group('the swap tells the search page whether it leaves a plain food', () {
    testWidgets('GF9: an item that is a plain food: yes', (tester) async {
      final rig = await pumpVorratWithHub(
        tester,
        items: [await _reisRoh()],
        openItemId: 'reis-1',
      );

      await rig.swapTo(tester, null);

      expect(rig.request?.replacesPlainFood, isTrue);
    });

    testWidgets('GF9: an ordinary item: no', (tester) async {
      final rig = await pumpVorratWithHub(
        tester,
        items: [pack('b1', 500, name: 'Bananen')],
        openItemId: 'b1',
      );

      await rig.swapTo(tester, null);

      expect(rig.request, isNotNull, reason: 'the search page was opened');
      expect(rig.request?.replacesPlainFood, isFalse);
    });

    testWidgets('GF9: an AI estimate: no', (tester) async {
      final rig = await pumpVorratWithHub(
        tester,
        items: [
          pack('b1', 500, name: 'Teller Nudeln').copyWith(aiEstimated: true),
        ],
        openItemId: 'b1',
      );

      await rig.swapTo(tester, null);

      expect(rig.request, isNotNull, reason: 'the search page was opened');
      expect(rig.request?.replacesPlainFood, isFalse);
    });
  });
}
