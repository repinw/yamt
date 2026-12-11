import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';

import '../../product_search_hub/support/fake_product_search_sources.dart';
import '../../scanner/acceptance/acceptance_harness.dart' as scanner;
import 'acceptance_harness.dart';

/// Key the builder must give the hint line inside the picker.
const hintKey = Key('inventory_swap_suggestions_unavailable');

const _hintText = 'Vorschläge konnten nicht geladen werden.';
const _manualEntry = 'Produkt suchen oder Barcode scannen';

typedef _Row = ({
  String label,
  bool catalogFails,
  bool searchFails,
  String? catalogHit,
  String? serverHit,
  bool hint,
});

Future<void> _openPicker(
  WidgetTester tester, {
  bool catalogFails = false,
  bool searchFails = false,
  String? catalogHit,
  String? serverHit,
  scanner.InMemoryAliasRepository? aliases,
}) async {
  final catalog = FakeGlobalFoodItemRepository(
    fails: catalogFails,
    results: [
      if (catalogHit != null)
        GlobalFoodItem.create(
          id: 'cat-1',
          name: catalogHit,
          storeName: 'Aldi',
          now: DateTime(2026, 11),
        ),
    ],
  );
  final search = FakeOffProductSearchRepository(
    fails: searchFails,
    results: [
      if (serverHit != null)
        OffProductSearchResult(code: '400000000011', name: serverHit, score: 1),
    ],
  );
  final bananen = pack('b1', 500, name: 'Bananen');
  await pumpVorrat(
    tester,
    items: [bananen],
    openItemId: 'b1',
    withRouter: true,
    extraOverrides: [
      globalFoodItemRepositoryProvider.overrideWithValue(catalog),
      offProductSearchRepositoryProvider.overrideWithValue(search),
      globalFoodReceiptAliasRepositoryProvider.overrideWithValue(
        aliases ?? scanner.InMemoryAliasRepository(),
      ),
    ],
  );
  await openReplacePicker(tester);
}

void _expectPickerOpen() {
  expect(
    find.text(_manualEntry),
    findsOneWidget,
    reason: 'the picker opens and keeps the manual entry',
  );
}

void _expectNoLoudError() {
  expect(find.byType(AlertDialog), findsNothing);
  expect(find.byType(SnackBar), findsNothing);
  expect(find.textContaining('StateError'), findsNothing);
  expect(find.textContaining('Exception'), findsNothing);
}

void main() {
  final rows = <_Row>[
    (
      label: 'catalog and search failed, no suggestion: hint',
      catalogFails: true,
      searchFails: true,
      catalogHit: null,
      serverHit: null,
      hint: true,
    ),
    (
      label: 'catalog failed, search answered, no suggestion: hint',
      catalogFails: true,
      searchFails: false,
      catalogHit: null,
      serverHit: null,
      hint: true,
    ),
    (
      label: 'catalog answered, search failed, no suggestion: hint',
      catalogFails: false,
      searchFails: true,
      catalogHit: null,
      serverHit: null,
      hint: true,
    ),
    (
      label: 'catalog failed, search gave "Bananen lose": no hint',
      catalogFails: true,
      searchFails: false,
      catalogHit: null,
      serverHit: 'Bananen lose',
      hint: false,
    ),
    (
      label: 'search failed, catalog gave "Bananen": no hint',
      catalogFails: false,
      searchFails: true,
      catalogHit: 'Bananen',
      serverHit: null,
      hint: false,
    ),
    (
      label: 'both answered with nothing: no hint',
      catalogFails: false,
      searchFails: false,
      catalogHit: null,
      serverHit: null,
      hint: false,
    ),
  ];

  for (final row in rows) {
    testWidgets('K15: ${row.label}', (tester) async {
      await _openPicker(
        tester,
        catalogFails: row.catalogFails,
        searchFails: row.searchFails,
        catalogHit: row.catalogHit,
        serverHit: row.serverHit,
      );

      _expectPickerOpen();
      expect(find.byKey(hintKey), row.hint ? findsOneWidget : findsNothing);
      if (row.hint) {
        expect(
          find.descendant(
            of: find.byKey(hintKey),
            matching: find.text(_hintText),
          ),
          findsOneWidget,
        );
      } else {
        expect(find.text(_hintText), findsNothing);
      }
      final suggestion = row.catalogHit ?? row.serverHit;
      if (suggestion != null) {
        // The item itself is called "Bananen" and shows in the picker header,
        // so that name counts at least twice: header and suggestion.
        expect(
          find.text(suggestion),
          suggestion == 'Bananen' ? findsAtLeastNWidgets(2) : findsOneWidget,
        );
      }
      _expectNoLoudError();
    });
  }

  testWidgets('K15: a learned assignment counts as a suggestion: no hint '
      'although catalog and search failed', (tester) async {
    final aliases = scanner.InMemoryAliasRepository()
      ..seed(
        store: 'Aldi',
        printedLine: 'Bananen',
        productId: 'alias-own',
        productName: 'Bananen gelernt',
        own: true,
      );
    await _openPicker(
      tester,
      catalogFails: true,
      searchFails: true,
      aliases: aliases,
    );

    _expectPickerOpen();
    expect(find.text('Bananen gelernt'), findsOneWidget);
    expect(find.byKey(hintKey), findsNothing);
    expect(find.text(_hintText), findsNothing);
  });

  testWidgets('K15: with both sources failed, the manual entry still works', (
    tester,
  ) async {
    await _openPicker(tester, catalogFails: true, searchFails: true);
    expect(find.byKey(hintKey), findsOneWidget);

    await tester.tap(find.text(_manualEntry));
    await settle(tester);

    expect(find.text('acceptance_product_search_hub'), findsOneWidget);
  });
}
