// K52: a page that only collects says "Hinzufügen" and has no "Planen". That
// holds for the page of an own pack opened by a row tap while collecting, and
// for a page that the plus opens while nothing is collected yet (an own pack
// that cannot be weighed, S59, K23).
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

void _expectOnlyCollects() {
  expect(
    find.byKey(const Key('eat_page_amount_field')),
    findsOneWidget,
    reason: 'the page of the food is open',
  );
  expect(find.text('Hinzufügen'), findsOneWidget, reason: 'the main button');
  expect(find.text('Ins Tagebuch'), findsNothing);
  expect(find.textContaining('In Vorrat'), findsNothing);
  expect(find.text('Planen'), findsNothing);
  expect(find.text('Einplanen'), findsNothing);
  // Round 5, A3: a page that the plus or an own pack's row opens only
  // collects; "Noch etwas" is for the first food that has no plus.
  expect(find.text('Noch etwas'), findsNothing);
}

void main() {
  searchTest('K52: Essen, Apfel collected, a tap on the row of the own pack '
      '"Skyr": the page says "Hinzufügen", without "Planen"', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Skyr', serving: 150)],
      hits: [
        foodHit(
          'Apfel',
          brand: 'Vergro',
          serving: 90,
          nutrition: fullLabel(58),
        ),
      ],
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'Skyr');
    final row = rowOf('Skyr');
    expect(row, findsOneWidget, reason: 'the own pack stands there');
    await tester.tap(row);
    await settle(tester);

    _expectOnlyCollects();
  });

  searchTest('K52: Essen, nothing collected, the plus on the own pack '
      '"Brötchen", 4 Stück da, no piece weight: its page says "Hinzufügen", '
      'without "Planen"', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [
        vorratFood('Brötchen', left: 4, unit: InventoryAmountUnit.piece),
      ],
    );
    await typeSearch(tester, 'Brötchen');
    await tester.tap(plusOf('Brötchen'));
    await settle(tester);

    _expectOnlyCollects();
  });

  searchTest('K52: Essen, nothing collected, a tap on the row of the own '
      'pack "Brötchen": the page says "Ins Tagebuch"', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [
        vorratFood('Brötchen', left: 4, unit: InventoryAmountUnit.piece),
      ],
    );
    await typeSearch(tester, 'Brötchen');
    await tester.tap(rowOf('Brötchen'));
    await settle(tester);

    expect(find.text('Ins Tagebuch'), findsOneWidget);
    expect(find.text('Hinzufügen'), findsNothing);
  });
}
