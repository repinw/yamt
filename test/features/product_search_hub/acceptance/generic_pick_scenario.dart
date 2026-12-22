// Support of the acceptance tests of the ways in that hand a food back to
// their caller: Beleg and "Produkt wechseln" (mode selection). The page is
// pushed, and the test reads what it pops.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

/// What the page handed back, once the cook tapped a row; `closed` says
/// whether the page was left at all.
class Handed {
  /// Creates the record.
  new(this._routes) : _opened = _routes.pushed.length;

  final PushedRoutes _routes;
  final int _opened;

  /// How many routes the page pushed since it opened: a product editor, a
  /// page. None while the page hands the food back at once.
  int get pushed => _routes.pushed.length - _opened;

  /// Whether the page was left.
  bool closed = false;

  /// What it popped.
  Object? value;

  /// The food it popped, when it popped one.
  InventoryReceiptManualProductResult? get food =>
      value is InventoryReceiptManualProductResult
      ? value! as InventoryReceiptManualProductResult
      : null;
}

/// Opens the search for [args] and returns what the page will hand back.
Future<Handed> openToPick(
  WidgetTester tester,
  ProductSearchHubRouteArgs args, {
  List<InventoryItem> vorrat = const [],
  List<Map<String, Object?>> foods = const [],
}) async {
  final routes = PushedRoutes();
  await openCollecting(
    tester,
    args,
    vorrat: vorrat,
    routes: routes,
    off: await serverWith(eaten: foods, raw: foods, perWord: true),
  );
  final handed = Handed(routes);
  // The first route is the start page; the search page is the last one.
  unawaited(
    routes.pushed.last.popped.then((value) {
      handed
        ..closed = true
        ..value = value;
    }),
  );
  return handed;
}

/// A plain food that lies in the Vorrat with something left, as the Vorrat
/// holds one that was put there by the search: [amount] of it.
Future<InventoryItem> stockedGeneric(
  Map<String, Object?> server, {
  required String name,
  required GenericFoodAmount amount,
}) async {
  final result = genericFoodResult(
    baseItem: InventoryItem.create(
      id: 'stock-$name',
      name: '',
      entryDate: DateTime.utc(2026, 12, 20),
      storeName: 'Manual',
      quantity: 1,
    ),
    food: await genericFoodFromServer(server),
    name: name,
    amount: amount,
    action: InventoryReceiptManualProductAction.addToInventory,
  );
  return result.item.copyWith(origin: InventoryItemOrigin.manualAdd);
}

/// Taps the row of [name] and lets the page react.
Future<void> tapName(WidgetTester tester, String name) async {
  expect(rowOf(name), findsOneWidget, reason: 'the row $name stands there');
  await tester.tap(
    find.descendant(of: rowOf(name), matching: find.text(name)).first,
  );
  await settle(tester);
}
