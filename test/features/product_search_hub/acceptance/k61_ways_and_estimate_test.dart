// K61 (S91): Kombinieren and the recipe search share a created product with a
// barcode once; Beleg and "Produkt wechseln" write nothing at "Erstellen"; an
// AI estimate is never written.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'round2_harness.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

const _code = '4012345678901';

Future<void> _fill(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump(const Duration(milliseconds: 200));
}

/// "Selbst eintragen" (in the recipe search the quiet last row) with a
/// barcode, the values filled in, "Erstellen".
Future<void> _createWithBarcode(WidgetTester tester, {Key? entry}) async {
  final start = find.byKey(entry ?? ownActionKey);
  await tester.ensureVisible(start);
  await tester.tap(start);
  await settle(tester);
  await _fill(tester, 'receipt_review_manual_name_field', 'Testdrink');
  await _fill(tester, 'receipt_review_manual_barcode_field', _code);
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

void _expectOneShared(Round3App app) {
  expect(app.catalog.appendedItems, hasLength(1), reason: 'one catalog entry');
  final product = app.catalog.appendedItems.single;
  expect(product.name, 'Testdrink');
  expect(product.barcode, _code);
  expect(app.barcodes.recorded, isNotEmpty);
  for (final assignment in app.barcodes.recorded) {
    expect(assignment, (barcode: _code, productId: product.id));
  }
}

void _expectNothingShared(Round3App app) {
  expect(app.catalog.appendedItems, isEmpty, reason: 'no catalog entry');
  expect(app.barcodes.recorded, isEmpty, reason: 'no barcode assigned');
}

void main() {
  for (final entry in {'Kombinieren': ways['Kombinieren']!}.entries) {
    searchTest('K61: ${entry.key}: "Erstellen" shares the product at once '
        'and the later save leaves one entry', (tester) async {
      final app = await openRound3(tester, entry.value);
      await _createWithBarcode(tester);
      _expectOneShared(app);

      await confirmMainButton(tester);
      _expectOneShared(app);
    });
  }

  searchTest('K61: Rezept: the own entry at the end, "Erstellen" shares the '
      'product at once and what follows leaves one entry', (tester) async {
    final app = await openRound3(tester, rezept('Testdrink'));
    await _createWithBarcode(
      tester,
      entry: const Key('product_search_hub_recipe_own_entry'),
    );
    _expectOneShared(app);

    // The recipe search has no page for the amount: the food goes back to the
    // recipe line, and nothing more is written.
    await settle(tester);
    _expectOneShared(app);
  });

  searchTest('K61: Beleg: "Erstellen" alone writes nothing', (tester) async {
    final app = await openRound3(tester, beleg('Testdrink'));
    await _createWithBarcode(tester);
    _expectNothingShared(app);
  });

  searchTest('K61: "Produkt wechseln": "Erstellen" alone writes nothing', (
    tester,
  ) async {
    final item = InventoryItem.create(
      id: 'line',
      name: 'Testdrink',
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 1,
    );
    final app = await openRound3(
      tester,
      ProductSearchHubRouteArgs.selection(item: item, replacesProduct: true),
    );
    await _createWithBarcode(tester);
    _expectNothingShared(app);
  });

  searchTest('K61: an AI estimate is never written to the catalog', (
    tester,
  ) async {
    final app = await openRound3(
      tester,
      essenSnack,
      hits: appleAndRice(),
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const FixedEstimates('Gemischter Salat'),
        ),
      ],
    );
    await typeAndCollect(tester, 'Apfel', 'Vergro');
    await askTheAi(tester, description: 'Gemischter Salat');
    await confirmMainButton(tester);
    await openList(tester, 2);
    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries.map((e) => e.name), contains('Gemischter Salat'));
    // Apfel, a hit of the search server, goes to the catalog as always; the
    // estimate never does.
    expect(
      app.catalog.appendedItems.where((p) => p.name == 'Gemischter Salat'),
      isEmpty,
      reason: 'an estimate is private',
    );
  });
}
