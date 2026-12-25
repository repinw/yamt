// K29 (S51), way in Vorrat: the page of a generic food in pieces speaks of
// pieces, not of packages. A product with packages keeps "Packungen".
import 'package:flutter/widgets.dart' show Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_stock_add_page.dart';

import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

Future<CollectApp> _open(WidgetTester tester) async => await openCollecting(
  tester,
  ways['Vorrat']!,
  off: await serverWith(
    raw: [serverApfel, serverBirne],
    perWord: true,
    hits: [
      hit('Skyr', brand: 'Milbona', size: '500 g', nutrition: fullLabel(63)),
    ],
  ),
);

Future<void> _tapApfel(WidgetTester tester) async {
  await typeSearch(tester, 'Apfel');
  await tester.tap(
    find.descendant(of: rowOf('Apfel'), matching: find.text('Apfel')).first,
  );
  await settle(tester);
}

Future<void> _plus(WidgetTester tester) async {
  await tester.tap(find.byKey(InventoryStockAddPage.increaseKey));
  await settle(tester);
}

void main() {
  searchTest('K29 (S51): the page of Apfel says "Stück: 125 g", names its '
      'counter "Stück" and the button "In Vorrat (1 Stück)"', (tester) async {
    await _open(tester);
    await _tapApfel(tester);

    // The page keeps a number with its unit on one line (no-break space).
    expect(find.textContaining(RegExp(r'^Stück: 125\s?g$')), findsOneWidget);
    expect(find.text('Stück'), findsOneWidget, reason: 'the counter');
    expect(find.text('In Vorrat (1 Stück)'), findsOneWidget);
    expect(find.textContaining('Packung'), findsNothing);
    expect(find.textContaining('pc'), findsNothing);
  });

  searchTest('K29 (S51): the right column holds one piece: 73 kcal', (
    tester,
  ) async {
    await _open(tester);
    await _tapApfel(tester);

    expect(find.textContaining('73 kcal'), findsWidgets);
  });

  searchTest('K29 (S51): two taps on plus make the button "In Vorrat (3 '
      'Stück)", and confirming puts one Apfel with 3 Stück into the Vorrat', (
    tester,
  ) async {
    final app = await _open(tester);
    await _tapApfel(tester);
    await _plus(tester);
    await _plus(tester);

    expect(find.text('In Vorrat (3 Stück)'), findsOneWidget);
    await tester.tap(find.text('In Vorrat (3 Stück)'));
    await settle(tester);

    final apples = app.vorrat.items.single;
    expect(apples.name, 'Apfel');
    expect(apples.initialAmount / apples.amountScale, 3);
    expect(apples.servingQuantity, 125);
  });

  searchTest('K29 (S51): while collecting, 3 Stück from that page show '
      '"3 Stück" and "je 125 g" in the list', (tester) async {
    await _open(tester);
    await typeSearch(tester, 'Birne');
    await collect(tester, 'Birne');
    await _tapApfel(tester);
    await _plus(tester);
    await _plus(tester);
    await tester.tap(find.text('Hinzufügen'));
    await settle(tester);

    await openList(tester, 2);
    expect(find.text('3 Stück'), findsOneWidget);
    expect(find.text('je 125 g'), findsOneWidget);
  });

  searchTest('K29 (S51): a product with packages keeps "Packungen" and '
      '"In Vorrat (1 Packung)"', (tester) async {
    await _open(tester);
    await typeSearch(tester, 'Skyr');
    await tester.tap(
      find
          .descendant(of: rowWith('Milbona'), matching: find.byType(Text))
          .first,
    );
    await settle(tester);

    expect(find.text('Packungen'), findsOneWidget);
    expect(find.text('In Vorrat (1 Packung)'), findsOneWidget);
  });
}
