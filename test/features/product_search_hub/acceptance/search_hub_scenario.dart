import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart' show isTest;
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'search_hub_harness.dart';

/// The key of the search field (it exists today).
const searchFieldKey = Key('product_search_hub_search_field');

/// The ways into the search, as the criteria name them.
final Map<String, ProductSearchHubRouteArgs> ways = {
  'Essen': const ProductSearchHubRouteArgs.diary(),
  'Vorrat': const ProductSearchHubRouteArgs.inventory(),
  'Kombinieren': const ProductSearchHubRouteArgs(
    mode: ProductSearchHubMode.mealFood,
  ),
};

/// The way in "Beleg" for the receipt line [line].
ProductSearchHubRouteArgs beleg(String line) =>
    ProductSearchHubRouteArgs.selection(
      item: InventoryItem.create(
        id: 'line',
        name: line,
        ocrName: line,
        entryDate: DateTime.utc(2026, 11),
        storeName: 'Aldi',
        quantity: 1,
      ),
    );

/// The way in "Rezept" for the recipe line [line].
ProductSearchHubRouteArgs rezept(String line) => ProductSearchHubRouteArgs(
  mode: ProductSearchHubMode.mealFood,
  ingredient: line,
);

/// A food in the Vorrat with [left] of [unit] in stock, counted in grams
/// unless [unit] says otherwise. [manual] puts it into "Zuletzt".
InventoryItem vorratFood(
  String name, {
  String? brand,
  int left = 500,
  int? initial,
  int quantity = 1,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
  bool manual = false,
  bool neverStocked = false,
  DateTime? lastConsumedAt,
  String? weight,
  GlobalFoodNutrition? nutrition,
  String? id,
  double? serving,
  String? barcode,
}) {
  final scale = unit == InventoryAmountUnit.piece ? 1000 : 1;
  return InventoryItem.create(
    id: id ?? 'vorrat-$name-${brand ?? ''}-$left',
    name: name,
    brand: brand,
    barcode: barcode,
    entryDate: DateTime.utc(2026, 12, 20),
    storeName: 'Aldi',
    quantity: quantity,
    initialQuantity: quantity,
    weight: weight,
    initialAmount: (initial ?? left) * scale,
    currentAmount: left * scale,
    amountScale: scale,
    amountUnit: unit,
    lastConsumedAt: lastConsumedAt,
    servingSize: serving == null ? null : '${serving.round()} g',
    servingQuantity: serving,
    servingQuantityUnit: serving == null ? null : 'g',
    origin: manual
        ? InventoryItemOrigin.manualAdd
        : InventoryItemOrigin.standard,
    nutrition: nutrition ?? label(kcal: 60, fat: 1, carbs: 10, protein: 5),
  ).copyWith(neverStocked: neverStocked);
}

/// A label with all four values the plus needs (S38): [kcal] and made-up
/// fat, carbs and protein.
GlobalFoodNutrition fullLabel(double kcal) =>
    label(kcal: kcal, fat: 1, carbs: 2, protein: 3);

var _hitCount = 0;

/// A search hit of Open Food Facts or the catalog. Every hit gets a code of
/// its own, so that no two hits count as one product.
OffProductSearchResult hit(
  String name, {
  String? brand,
  String? size,
  GlobalFoodNutrition? nutrition,
  String? code,
  double? serving,
}) {
  return OffProductSearchResult(
    code: code ?? 'hit-${_hitCount++}',
    name: name,
    brand: brand,
    servingSize: serving == null ? null : '${serving.round()} g',
    servingQuantity: serving,
    servingQuantityUnit: serving == null ? null : 'g',
    packageWeight: size,
    score: 1,
    nutrition: nutrition,
  );
}

/// Opens the search in German. [hits] are what Open
/// Food Facts finds for every word; the catalog finds nothing and no generic
/// food list exists.
Future<void> openSearch(
  WidgetTester tester,
  ProductSearchHubRouteArgs args, {
  List<InventoryItem> vorrat = const <InventoryItem>[],
  List<OffProductSearchResult> hits = const <OffProductSearchResult>[],
  ThemeData? theme,
  double width = 411,
  double textScale = 1,
  PushedRoutes? routes,
  bool pushed = false,
  FakeOffProductSearchRepository? off,
}) {
  return openSearchHub(
    tester,
    args,
    catalog: FakeGlobalFoodItemRepository(),
    off: off ?? FakeOffProductSearchRepository(results: hits),
    vorrat: vorrat,
    theme: theme,
    width: width,
    textScale: textScale,
    routes: routes,
    pushed: pushed,
  );
}

/// A widget test with the screen reader tree on, so that the tests find
/// buttons by their screen reader label.
@isTest
void searchTest(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await body(tester);
    } finally {
      handle.dispose();
    }
  });
}

/// Types [text] into the search field and lets the search finish.
Future<void> typeSearch(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(searchFieldKey), text);
  await tester.pump(const Duration(milliseconds: 300));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The rows of foods that the page lists (own packs, hits, "Zuletzt").
///
/// Builder: put `ValueKey('search_row_<unique id>')` on every such row.
final Finder searchRows = find.byWidgetPredicate((widget) {
  final key = widget.key;
  return key is ValueKey<String> && key.value.startsWith('search_row_');
}, description: 'a food row (key search_row_*)');

/// The row that shows [name].
Finder rowOf(String name) => find.ancestor(
  of: find.descendant(of: searchRows, matching: find.text(name)),
  matching: searchRows,
);

/// Everything the text of [row] says, in reading order, one space between.
String rowText(WidgetTester tester, Finder row) {
  expect(row, findsOneWidget, reason: 'the row exists');
  final texts = find.descendant(of: row, matching: find.byType(Text));
  final parts = <(double, double, String)>[];
  for (var i = 0; i < texts.evaluate().length; i++) {
    final widget = tester.widget<Text>(texts.at(i));
    final at = tester.getTopLeft(texts.at(i));
    parts.add((
      (at.dy / 6).roundToDouble(),
      at.dx,
      widget.data ?? widget.textSpan?.toPlainText() ?? '',
    ));
  }
  parts.sort((a, b) {
    final line = a.$1.compareTo(b.$1);
    return line != 0 ? line : a.$2.compareTo(b.$2);
  });
  return parts.map((part) => part.$3).join(' ');
}

/// The vertical middle of the first widget [finder] finds.
double centerY(WidgetTester tester, Finder finder) =>
    tester.getCenter(finder.first).dy;

/// The names of all rows on the page, top to bottom.
List<String> rowOrder(WidgetTester tester, List<String> names) {
  final known =
      [
        for (final name in names)
          if (rowOf(name).evaluate().isNotEmpty) name,
      ]..sort(
        (a, b) =>
            centerY(tester, rowOf(a)).compareTo(centerY(tester, rowOf(b))),
      );
  return known;
}

/// Whether the plus of [name] shows, found by its screen reader label.
Finder plusOf(String name) => find.bySemanticsLabel('$name dazunehmen');
