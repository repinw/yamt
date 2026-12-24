// K12 (D), G2: in "Zuletzt" a row shows its brand only when another row of
// "Zuletzt" has the same name.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_scenario.dart';

void main() {
  // rows in "Zuletzt" (name, brand) -> titles shown
  final cases = <String, (List<(String, String?)>, List<String>)>{
    'different names': (
      [('Birne', 'Babylove'), ('Apfel', 'Vergro')],
      ['Birne', 'Apfel'],
    ),
    'same name, two brands': (
      [('Birne', 'Babylove'), ('Birne', 'Dole')],
      ['Birne, Babylove', 'Birne, Dole'],
    ),
    'same name, one without a brand': (
      [('Birne', 'Babylove'), ('Birne', null)],
      ['Birne, Babylove', 'Birne'],
    ),
    'same name apart from case': (
      [('Birne', 'Babylove'), ('birne', 'Dole')],
      ['Birne, Babylove', 'birne, Dole'],
    ),
  };
  for (final entry in cases.entries) {
    searchTest('K12 (D): "Zuletzt", ${entry.key}', (tester) async {
      final (rows, titles) = entry.value;
      await openSearch(
        tester,
        ways['Essen']!,
        vorrat: [
          for (var i = 0; i < rows.length; i++)
            vorratFood(
              rows[i].$1,
              brand: rows[i].$2,
              left: 100 + i,
              manual: true,
              id: 'z$i',
            ),
        ],
      );
      expect(searchRows, findsNWidgets(rows.length));
      final shown = [
        for (var i = 0; i < rows.length; i++)
          tester
              .widgetList<Text>(
                find.descendant(
                  of: searchRows.at(i),
                  matching: find.byType(Text),
                ),
              )
              .map((t) => t.data ?? '')
              .where((t) => titles.contains(t))
              .toList(),
      ];
      expect(
        [for (final row in shown) ...row],
        unorderedEquals(titles),
        reason: 'titles of the rows',
      );
    });
  }

  searchTest(
    'K12 (D): the rule holds for packs counted in pieces and in grams',
    (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        vorrat: [
          vorratFood(
            'Eier',
            brand: 'Gut',
            left: 3,
            unit: InventoryAmountUnit.piece,
            manual: true,
            id: 'e1',
          ),
          vorratFood('Eier', brand: 'Bio', left: 200, manual: true, id: 'e2'),
        ],
      );
      expect(find.text('Eier, Gut'), findsOneWidget);
      expect(find.text('Eier, Bio'), findsOneWidget);
    },
  );
}
