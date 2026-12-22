import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../support/fake_product_search_sources.dart';
import 'search_hub_harness.dart';

const _searchField = Key('product_search_hub_search_field');
const _failed = 'Produktsuche fehlgeschlagen.';
const _retry = 'Erneut versuchen';
const _empty = 'Keine passenden Produkte gefunden.';
const _offline =
    'Ohne Verbindung keine Suche. Sobald du online bist, wird erneut gesucht.';

/// The ways into the text search.
final _entries = <String, ProductSearchHubRouteArgs>{
  'Suche': const ProductSearchHubRouteArgs.inventory(),
  'Bon-Zeile suchen': ProductSearchHubRouteArgs.selection(
    item: InventoryItem.create(
      id: 'line',
      name: 'Milch',
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 1,
    ),
  ),
  'Lebensmittel wählen': const ProductSearchHubRouteArgs(
    mode: ProductSearchHubMode.mealFood,
    ingredient: '250 g Mehl',
  ),
};

OffProductSearchResult _offProduct(String code, String name) =>
    OffProductSearchResult(code: code, name: name, score: 1);

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(_searchField), query);
  await tester.pump(const Duration(milliseconds: 300));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _expectFailedWithRetry() {
  expect(find.text(_failed), findsOneWidget);
  expect(find.text(_retry), findsOneWidget);
  expect(find.text(_empty), findsNothing);
  expect(find.textContaining('StateError'), findsNothing);
  expect(find.textContaining('Exception'), findsNothing);
}

void main() {
  for (final entry in _entries.entries) {
    final way = entry.key;
    final args = entry.value;

    testWidgets('K3: catalog failed, OFF nothing found shows error ($way)', (
      tester,
    ) async {
      await openSearchHub(
        tester,
        args,
        catalog: FakeGlobalFoodItemRepository(fails: true),
        off: FakeOffProductSearchRepository(),
      );
      await _search(tester, 'xyzqq');
      _expectFailedWithRetry();
    });

    testWidgets('K3: catalog nothing found, OFF failed shows error ($way)', (
      tester,
    ) async {
      await openSearchHub(
        tester,
        args,
        catalog: FakeGlobalFoodItemRepository(),
        off: FakeOffProductSearchRepository(fails: true),
      );
      await _search(tester, 'xyzqq');
      _expectFailedWithRetry();
    });

    testWidgets('K3: both sources failed shows error ($way)', (tester) async {
      await openSearchHub(
        tester,
        args,
        catalog: FakeGlobalFoodItemRepository(fails: true),
        off: FakeOffProductSearchRepository(fails: true),
      );
      await _search(tester, 'xyzqq');
      _expectFailedWithRetry();
    });

    testWidgets('K3: retry searches again in both sources ($way)', (
      tester,
    ) async {
      final catalog = FakeGlobalFoodItemRepository(fails: true);
      final off = FakeOffProductSearchRepository(fails: true);
      await openSearchHub(tester, args, catalog: catalog, off: off);
      await _search(tester, 'xyzqq');
      _expectFailedWithRetry();
      final catalogCalls = catalog.searchCount;
      final offCalls = off.searchedQueries.length;

      catalog.fails = false;
      off.fails = false;
      await tester.tap(find.text(_retry));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(catalog.searchCount, greaterThan(catalogCalls));
      expect(off.searchedQueries.length, greaterThan(offCalls));
      expect(off.searchedQueries.last, 'xyzqq');
      expect(find.text(_failed), findsNothing);
      expect(find.text(_empty), findsOneWidget);
    });

    testWidgets('K3: offline shows the offline text, unchanged ($way)', (
      tester,
    ) async {
      await openSearchHub(
        tester,
        args,
        catalog: FakeGlobalFoodItemRepository(fails: true),
        off: FakeOffProductSearchRepository(fails: true),
        offline: true,
      );
      await _search(tester, 'xyzqq');
      expect(find.text(_offline), findsOneWidget);
      expect(find.text(_failed), findsNothing);
    });

    testWidgets('K4: catalog failed, OFF found 1 product ($way)', (
      tester,
    ) async {
      await openSearchHub(
        tester,
        args,
        catalog: FakeGlobalFoodItemRepository(fails: true),
        off: FakeOffProductSearchRepository(
          results: [_offProduct('4000001', 'Hafermilch Bio')],
        ),
      );
      await _search(tester, 'hafermilch');
      expect(find.text('Hafermilch Bio'), findsOneWidget);
      expect(find.text(_failed), findsNothing);
      expect(find.text(_retry), findsNothing);
      expect(find.text(_empty), findsNothing);
    });

    testWidgets('K4: catalog found 2 products, OFF failed ($way)', (
      tester,
    ) async {
      await openSearchHub(
        tester,
        args,
        catalog: FakeGlobalFoodItemRepository(
          results: [
            catalogFood(id: 'c1', name: 'Sojamilch Natur'),
            catalogFood(id: 'c2', name: 'Sojamilch Vanille'),
          ],
        ),
        off: FakeOffProductSearchRepository(fails: true),
      );
      await _search(tester, 'sojamilch');
      expect(find.text('Sojamilch Natur'), findsOneWidget);
      expect(find.text('Sojamilch Vanille'), findsOneWidget);
      expect(find.text(_failed), findsNothing);
      expect(find.text(_retry), findsNothing);
    });

    testWidgets('K5: both sources answered with nothing ($way)', (
      tester,
    ) async {
      await openSearchHub(
        tester,
        args,
        catalog: FakeGlobalFoodItemRepository(),
        off: FakeOffProductSearchRepository(),
      );
      await _search(tester, 'xyzqq');
      expect(find.text(_empty), findsOneWidget);
      expect(find.text(_failed), findsNothing);
      // Changed by #940 (K13): the create action is "Selbst eintragen" at
      // the bottom. The recipe search ("Lebensmittel wählen") has its own
      // view, which K13 does not cover.
      if (way != 'Lebensmittel wählen') {
        expect(find.text('Selbst eintragen'), findsOneWidget);
        expect(find.text('Mit KI schätzen'), findsOneWidget);
        expect(find.text('Erstellen'), findsNothing);
        // They stand under the text, also while the keyboard is open.
        tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
        addTearDown(tester.view.resetViewInsets);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Selbst eintragen'), findsOneWidget);
        expect(find.text('Mit KI schätzen'), findsOneWidget);
        expect(
          tester.getCenter(find.text('Selbst eintragen')).dy,
          greaterThan(tester.getCenter(find.text(_empty)).dy),
        );
      }
    });
  }
}
