import 'package:flutter/widgets.dart' show Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'a2_support.dart';
import 'search_hub_scenario.dart';

final _eaten = DateTime.utc(2026, 12, 21);

/// How the Vorrat holds "Skyr" after each story of K16, and what the search
/// "Skyr" shows: the stock text of its own pack.
final _stories = <String, (List<InventoryItem>, String)>{
  'a receipt scan, pack of 500 g, untouched': (
    [vorratFood('Skyr')],
    '500 g da',
  ),
  '"In den Vorrat" from this search, one pack of 500 g': (
    [vorratFood('Skyr', manual: true)],
    '500 g da',
  ),
  'collected here, 2 packs of 500 g, saved': (
    [vorratFood('Skyr', left: 1000, quantity: 2, manual: true)],
    '1 kg da',
  ),
  '150 g eaten from a new pack of 500 g, rest kept': (
    [vorratFood('Skyr', left: 350, initial: 500, lastConsumedAt: _eaten)],
    '350 g da',
  ),
  'a pack of 500 g, then 200 g eaten': (
    [vorratFood('Skyr', left: 300, initial: 500, lastConsumedAt: _eaten)],
    '300 g da',
  ),
  'a new pack for a recipe line, 100 g left after cooking': (
    [vorratFood('Skyr', left: 100, initial: 500, lastConsumedAt: _eaten)],
    '100 g da',
  ),
  'two packs of 500 g, one half eaten': (
    [
      vorratFood('Skyr'),
      vorratFood('Skyr', left: 250, initial: 500, lastConsumedAt: _eaten),
    ],
    '750 g da',
  ),
  '6 apples counted in pieces': (
    [vorratFood('Skyr', left: 6, unit: InventoryAmountUnit.piece)],
    '6 Stück da',
  ),
  'a drink, 600 ml left': (
    [vorratFood('Skyr', left: 600, unit: InventoryAmountUnit.milliliter)],
    '600 ml da',
  ),
};

/// Stories after which nothing of "Skyr" is left. Each one stands beside a
/// second food with stock, so that the test needs the new stock text.
final _nothingLeft = <String, List<InventoryItem>>{
  'picked, eaten straight, no rest kept': [
    vorratFood('Skyr', left: 0, neverStocked: true, lastConsumedAt: _eaten),
  ],
  'a pack eaten up completely': [
    vorratFood('Skyr', left: 0, initial: 500, lastConsumedAt: _eaten),
  ],
  'sorted out or deleted (not in the Vorrat any more)': const [],
};

/// The row whose title starts with [name], whatever stands behind it (a size,
/// K50, or nothing): the row finder by the whole text does not find "Skyr ·
/// 500 g".
Finder _rowStarting(String name) => find.ancestor(
  of: find.descendant(
    of: searchRows,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          plainSpaces(widget.data ?? widget.textSpan?.toPlainText() ?? '')
              .startsWith(name),
    ),
  ),
  matching: searchRows,
);

void main() {
  for (final entry in _stories.entries) {
    searchTest('K16: ${entry.key}: stock text and own pack', (tester) async {
      final (vorrat, stock) = entry.value;
      await openSearch(tester, ways['Essen']!, vorrat: vorrat);
      await typeSearch(tester, 'Skyr');
      expect(rowOf('Skyr'), findsOneWidget, reason: 'one own pack row');
      expect(rowText(tester, rowOf('Skyr')), contains(stock));
      expect(searchRows, findsOneWidget);
    });
  }

  for (final entry in _nothingLeft.entries) {
    searchTest('K16: ${entry.key}: no stock text, no own pack', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        vorrat: [...entry.value, vorratFood('Skyr Vanille', left: 200)],
      );
      await typeSearch(tester, 'Skyr');
      expect(rowText(tester, rowOf('Skyr Vanille')), contains('200 g da'));
      expect(rowOf('Skyr'), findsNothing);
      expect(find.textContaining(' da'), findsOneWidget);
    });
  }

  searchTest('K16/K50 (Zeile K2): Vorrat, an own pack of 500 g with 300 g '
      'left shows the stock text at the right end of line 1 and its size at '
      'the right end of line 2', (tester) async {
    await openSearch(
      tester,
      ways['Vorrat']!,
      vorrat: [vorratFood('Skyr', left: 300, initial: 500, weight: '500 g')],
    );
    await typeSearch(tester, 'Skyr');

    expect(titleOf(tester, _rowStarting('Skyr'), ['Skyr']), 'Skyr');
    expect(stockOf(tester, _rowStarting('Skyr'), ['Skyr']), '300 g da');
    expect(endOf(tester, _rowStarting('Skyr'), ['Skyr']), '500 g');
  });

  searchTest('K16/K50 (Zeile K2): Essen, the same own pack shows the stock '
      'text and no size', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [vorratFood('Skyr', left: 300, initial: 500, weight: '500 g')],
    );
    await typeSearch(tester, 'Skyr');

    expectTitle(tester, rowOf('Skyr'), ['Skyr'], exact: 'Skyr');
    expect(stockOf(tester, rowOf('Skyr'), ['Skyr']), '300 g da');
    expect(
      endOf(tester, rowOf('Skyr'), ['Skyr']),
      '100 g',
      reason: 'what the plus takes, never the pack size 500 g (K50)',
    );
  });

  searchTest('K16/K50 (Zeile K2): Beleg, the same own pack: "300 g da" '
      'in line 1 and "500 g" in line 2', (tester) async {
    await openSearch(
      tester,
      beleg('SKYR'),
      vorrat: [vorratFood('Skyr', left: 300, initial: 500, weight: '500 g')],
    );
    await typeSearch(tester, 'Skyr');

    expect(titleOf(tester, _rowStarting('Skyr'), ['Skyr']), 'Skyr');
    expect(stockOf(tester, _rowStarting('Skyr'), ['Skyr']), '300 g da');
    expect(endOf(tester, _rowStarting('Skyr'), ['Skyr']), '500 g');
  });

  searchTest('K16/K50 (Zeile K2): Vorrat, a drink of 1 l with 231 ml left: '
      '"231 ml da" in line 1 and "1 l" in line 2', (tester) async {
    await openSearch(
      tester,
      ways['Vorrat']!,
      vorrat: [
        vorratFood(
          'Milch',
          left: 231,
          initial: 1000,
          unit: InventoryAmountUnit.milliliter,
          weight: '1 l',
        ),
      ],
    );
    await typeSearch(tester, 'Milch');

    expect(titleOf(tester, _rowStarting('Milch'), ['Milch']), 'Milch');
    expect(stockOf(tester, _rowStarting('Milch'), ['Milch']), '231 ml da');
    expect(endOf(tester, _rowStarting('Milch'), ['Milch']), '1 l');
  });

  searchTest('K16/K50 (round 5, A5): Vorrat, an own pack in pieces without a '
      'pack ("Apfel", 3 Stück) shows no size', (tester) async {
    await openSearch(
      tester,
      ways['Vorrat']!,
      vorrat: [vorratFood('Apfel', left: 3, unit: InventoryAmountUnit.piece)],
    );
    await typeSearch(tester, 'Apfel');

    expectTitle(tester, rowOf('Apfel'), ['Apfel'], exact: 'Apfel');
    expect(stockOf(tester, rowOf('Apfel'), ['Apfel']), '3 Stück da');
  });

  searchTest('K16: "Zuletzt" shows the stock text of a food in stock only', (
    tester,
  ) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [
        vorratFood('Haferflocken', left: 450, manual: true),
        vorratFood('Reis', left: 0, initial: 500, manual: true),
      ],
    );
    expect(rowText(tester, rowOf('Haferflocken')), contains('450 g da'));
    expect(rowText(tester, rowOf('Reis')), isNot(contains(' da')));
  });
}
