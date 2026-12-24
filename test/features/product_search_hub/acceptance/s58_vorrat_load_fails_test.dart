// K14, K29 (S58): the Vorrat cannot be loaded. The search says so in one
// quiet line, shows the other hits, the plus collects a brand hit as a new
// food, and "Produkt ersetzen" asks for the amount of an item that names
// none, never taking a portion as its stock.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'collect_scenario.dart';
import 'generic_pick_scenario.dart';
import 'generic_scenario.dart';
import 'replace_sheet_support.dart' show tapErsetzen;
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _line = 'Den Vorrat konnten wir nicht laden.';

/// A Vorrat that cannot be read, like a Firestore that is not reachable.
class _UnreadableVorrat extends FlakyVorrat {
  new() : super(const <InventoryItem>[]);

  @override
  Future<List<InventoryItem>> readAll() async {
    await Future<void>.delayed(Duration.zero);
    throw StateError('vorrat read failed');
  }

  @override
  Future<List<InventoryItem>> readRecentManualItems({
    required int limit,
  }) async {
    await Future<void>.delayed(Duration.zero);
    throw StateError('vorrat read failed');
  }

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    await Future<void>.delayed(Duration.zero);
    throw StateError('vorrat watch failed');
  }
}

void main() {
  searchTest('K14 (S58): Essen: the quiet line, the generic food and the '
      'brand hit show', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorratOverride: _UnreadableVorrat(),
      off: await serverWith(
        eaten: [serverApfel],
        perWord: true,
        hits: [hit('Apfel', brand: 'Vergro', nutrition: fullLabel(58))],
      ),
    );
    await typeSearch(tester, 'Apfel');

    expect(find.text(_line), findsOneWidget);
    expect(rowOf('Apfel'), findsOneWidget, reason: 'the generic food');
    expect(rowOf('Vergro'), findsOneWidget, reason: 'the brand hit');
    expect(find.text('Keine passenden Produkte gefunden.'), findsNothing);
  });

  searchTest('K14 (S58): a readable Vorrat shows no such line', (tester) async {
    await openCollecting(
      tester,
      essen,
      hits: [hit('Apfel', brand: 'Vergro', nutrition: fullLabel(58))],
    );
    await typeSearch(tester, 'Apfel');
    expect(find.text(_line), findsNothing);
  });

  searchTest('K22 (S58): the plus on a brand hit still collects it, as a '
      'new food', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorratOverride: _UnreadableVorrat(),
      hits: [hit('Apfel', brand: 'Vergro', nutrition: fullLabel(58))],
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');

    expect(barOf(1), findsWidgets);
    expect(find.text('Vergro, 100 g'), findsOneWidget, reason: 'the bar');
  });

  searchTest('K29 (S58): "Produkt ersetzen" for an item without an amount '
      'asks "Wie viel Apfel?" and takes no piece as its stock', (tester) async {
    final replaced = InventoryItem.create(
      id: 'ohne-menge',
      name: 'Etwas',
      entryDate: DateTime.utc(2026, 12, 20),
      storeName: 'Aldi',
      quantity: 1,
    );
    final routes = PushedRoutes();
    await openCollecting(
      tester,
      ProductSearchHubRouteArgs.selection(
        item: replaced,
        replacesProduct: true,
      ),
      vorratOverride: _UnreadableVorrat(),
      routes: routes,
      off: await serverWith(eaten: [serverApfel], raw: [serverApfel]),
    );
    final handed = Handed(routes);
    unawaited(
      routes.pushed.last.popped.then((value) {
        handed
          ..closed = true
          ..value = value;
      }),
    );
    await typeSearch(tester, 'Apfel');
    await tapName(tester, 'Apfel');
    await tapErsetzen(tester);

    expect(find.text('Wie viel Apfel?'), findsOneWidget);
    expect(handed.closed, isFalse, reason: 'it waits for the answer');
  });
}
