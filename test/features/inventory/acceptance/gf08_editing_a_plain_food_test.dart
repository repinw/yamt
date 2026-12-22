import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_form_field.dart';

import '../support/generic_food_ways_support.dart';

/// "Apfel" in the Vorrat, 6 Stück of 125 g, as a plain food saved earlier.
Future<InventoryItem> _apfel() async => (await plainFoodResult(
  serverApfel,
  name: 'Apfel',
  amount: const GenericFoodPieces(6, 125),
)).item.copyWith(id: 'apfel-1');

InventoryItem _only(HubRig rig) {
  expect(rig.app.vorrat.items, hasLength(1), reason: 'one item in the Vorrat');
  return rig.app.vorrat.items.single;
}

void main() {
  testWidgets('GF8: the name changed to "Boskop": my own food "Boskop", '
      'private, with the values, portions and icon it had', (tester) async {
    final rig = await pumpVorratWithHub(
      tester,
      items: [await _apfel()],
      openItemId: 'apfel-1',
    );

    await rig.edit(tester, {ManualProductFormField.name: 'Boskop'});

    final item = _only(rig);
    expect(item.name, 'Boskop');
    expect(item.nutrition?.per100Kcal, 58);
    expect(item.nutrition?.per100Fat, 0.5);
    expect(item.nutrition?.per100Carbs, 11.7);
    expect(item.nutrition?.per100Protein, 0.42);
    expect(item.icon, const ItemIcon.given('apfel'));
    // The portions it had, "1 Stück, klein" and the others, with their
    // counted marks: they stay with the item.
    expect(portionSummary(item.genericFood?.portions ?? const []), [
      ('small', '1 Stück, klein', 90.0, true),
      ('medium', '1 Stück, mittel', 125.0, true),
      ('large', '1 Stück, groß', 165.0, true),
    ]);
    expect(item.brand, isNull);
    expect(item.barcode, isNull);
    rig.others.expectNothing();
  });

  testWidgets('GF8: the kcal changed to 52: my own food "Apfel", private, '
      '52 kcal per 100 g', (tester) async {
    final rig = await pumpVorratWithHub(
      tester,
      items: [await _apfel()],
      openItemId: 'apfel-1',
    );

    await rig.edit(tester, {ManualProductFormField.kcal: '52'});

    final item = _only(rig);
    expect(item.name, 'Apfel');
    expect(item.nutrition?.per100Kcal, 52);
    expect(item.brand, isNull);
    expect(item.barcode, isNull);
    rig.others.expectNothing();
  });

  testWidgets('GF8: the editor closed without a change leaves the plain food '
      'as it is', (tester) async {
    final rig = await pumpVorratWithHub(
      tester,
      items: [await _apfel()],
      openItemId: 'apfel-1',
    );

    // Same value as before: the editor says "Fertig" and writes nothing.
    await rig.edit(tester, {ManualProductFormField.kcal: '58'});

    final item = _only(rig);
    expect(item.name, 'Apfel');
    expect(item.genericFood, isNotNull);
    expect(item.staysPrivate, isTrue);
    expect(item.nutrition?.per100Kcal, 58);
    rig.others.expectNothing();
  });
}
