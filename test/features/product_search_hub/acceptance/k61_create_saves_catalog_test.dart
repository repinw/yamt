// K61 (S91, round 3 of #940): "Erstellen" in the product editor saves a
// product with a barcode in the shared catalog at once and assigns the
// barcode to it, also when nothing is entered afterwards. Without a barcode
// the product stays private. Kept in its own file: the section can land as
// its own commit.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'round2_harness.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

const _code = '4012345678901';

Future<void> _fill(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump(const Duration(milliseconds: 200));
}

/// Fills the values of the form (the editor is open) and taps "Erstellen".
Future<void> _fillValuesAndCreate(WidgetTester tester) async {
  await _fill(tester, 'receipt_review_manual_weight_field', '330');
  await tester.tap(
    find.byKey(const Key('receipt_review_manual_weight_unit_field')),
  );
  await tester.pump();
  await _fill(tester, 'receipt_review_manual_kcal_field', '42');
  await _fill(tester, 'receipt_review_manual_fat_field', '0');
  await _fill(tester, 'receipt_review_manual_saturated_fat_field', '0');
  await _fill(tester, 'receipt_review_manual_carbs_field', '10');
  await _fill(tester, 'receipt_review_manual_sugar_field', '10');
  await _fill(tester, 'receipt_review_manual_protein_field', '0');
  await _fill(tester, 'receipt_review_manual_salt_field', '0.1');
  await tester.tap(find.byKey(const Key('receipt_review_manual_save_button')));
  await settle(tester);
}

/// "Selbst eintragen": the form with [name] and, when given, [barcode].
Future<void> _ownFood(
  WidgetTester tester,
  String name, {
  String? barcode,
}) async {
  await tester.tap(find.byKey(ownActionKey));
  await settle(tester);
  await _fill(tester, 'receipt_review_manual_name_field', name);
  if (barcode == null) {
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_no_barcode_checkbox')),
    );
    await tester.pump();
  } else {
    await _fill(tester, 'receipt_review_manual_barcode_field', barcode);
  }
  await _fillValuesAndCreate(tester);
}

/// Expects exactly one catalog entry, with [barcode] and [name], and the
/// barcode assigned to that entry.
void _expectSharedOnce(Round3App app, String name, String barcode) {
  expect(
    app.catalog.appendedItems,
    hasLength(1),
    reason: 'exactly one catalog entry for "$name"',
  );
  final product = app.catalog.appendedItems.single;
  expect(product.name, name);
  expect(product.barcode, barcode, reason: 'the catalog entry has the code');
  expect(
    app.barcodes.recorded,
    isNotEmpty,
    reason: 'the barcode is assigned to the product',
  );
  for (final assignment in app.barcodes.recorded) {
    expect(assignment, (barcode: barcode, productId: product.id));
  }
}

void main() {
  searchTest('K61: "Selbst eintragen", "Testdrink", barcode scanned in the '
      'form: "Erstellen" puts it in the catalog at once; entering it later '
      'leaves one catalog entry', (tester) async {
    final app = await openRound3(tester, essenSnack);
    await _ownFood(tester, 'Testdrink', barcode: _code);
    _expectSharedOnce(app, 'Testdrink', _code);

    await confirmMainButton(tester);
    _expectSharedOnce(app, 'Testdrink', _code);
    expect(app.diary.entries.map((e) => e.name), ['Testdrink']);
  });

  searchTest('K61: a hit without values ("Energydrink", barcode) completed '
      'in the form: in the catalog with the code assigned; entering it '
      'leaves one entry', (tester) async {
    final app = await openRound3(
      tester,
      essenSnack,
      hits: [
        hit('Energydrink', brand: 'Bullo', code: _code, nutrition: label()),
      ],
    );
    await typeSearch(tester, 'Energydrink');
    await tester.tap(
      find.descendant(of: rowOf('Bullo'), matching: find.text('Bullo')),
    );
    await settle(tester);
    await _fillValuesAndCreate(tester);
    _expectSharedOnce(app, 'Energydrink', _code);

    await confirmMainButton(tester);
    _expectSharedOnce(app, 'Energydrink', _code);
  });

  searchTest('K61: the form after an unknown barcode (code typed in the '
      'barcode field), filled in: in the catalog, the code assigned; '
      'entering it leaves one entry', (tester) async {
    final app = await openRound3(tester, essenSnack);
    await _ownFood(tester, 'Unbekannt', barcode: _code);
    _expectSharedOnce(app, 'Unbekannt', _code);
    await confirmMainButton(tester);
    _expectSharedOnce(app, 'Unbekannt', _code);
  });

  searchTest('K61: "Erstellen", page closed, the form again (K55), '
      '"Erstellen" again: still one catalog entry', (tester) async {
    final app = await openRound3(tester, essenSnack);
    await _ownFood(tester, 'Testdrink', barcode: _code);
    _expectSharedOnce(app, 'Testdrink', _code);
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_close_button')),
    );
    await settle(tester);
    expect(
      find.byKey(const Key('receipt_review_manual_save_button')),
      findsOneWidget,
      reason: 'the form opens again (K55)',
    );
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_save_button')),
    );
    await settle(tester);
    _expectSharedOnce(app, 'Testdrink', _code);
  });

  searchTest('K61: "Selbst eintragen" in the way in Vorrat, with a barcode: '
      'in the catalog after "Erstellen"', (tester) async {
    final app = await openRound3(
      tester,
      const ProductSearchHubRouteArgs.inventory(),
    );
    await _ownFood(tester, 'Testdrink', barcode: _code);
    _expectSharedOnce(app, 'Testdrink', _code);
  });

  searchTest('K61: while collecting, with a barcode, then the collection '
      'discarded: the product stays in the catalog', (tester) async {
    final app = await openRound3(tester, essenSnack, hits: appleAndRice());
    await typeAndCollect(tester, 'Apfel', 'Vergro');
    await _ownFood(tester, 'Testdrink', barcode: _code);
    _expectSharedOnce(app, 'Testdrink', _code);

    await confirmMainButton(tester);
    await tester.tap(find.bySemanticsLabel('Zurück').first);
    await settle(tester);
    await tester.tap(find.text('Verwerfen'));
    await settle(tester);

    _expectSharedOnce(app, 'Testdrink', _code);
    expect(app.diary.entries, isEmpty, reason: 'nothing entered');
  });

  searchTest('K61: "Selbst eintragen", "Testbrot", no barcode: not in the '
      'shared catalog, neither after "Erstellen" nor after entering', (
    tester,
  ) async {
    final app = await openRound3(tester, essenSnack);
    await _ownFood(tester, 'Testbrot');
    expect(app.catalog.appendedItems, isEmpty, reason: 'private');
    expect(app.barcodes.recorded, isEmpty);

    await confirmMainButton(tester);
    expect(app.catalog.appendedItems, isEmpty, reason: 'still private');
    expect(app.diary.entries.map((e) => e.name), ['Testbrot']);
  });
}
