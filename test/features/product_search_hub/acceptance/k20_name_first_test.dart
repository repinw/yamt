import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_scenario.dart';

OffProductSearchResult _hit(String name, {String? brand}) =>
    hit(name, brand: brand, nutrition: label(kcal: 100, fat: 1, carbs: 2));

/// Without a generic food: (typed, hits in the order of the search, the
/// names the rows show in the order the criteria give, the texts that mark
/// the rows of the recipe view in that order: its brand line, or its name).
final _tables =
    <
      String,
      (String, List<OffProductSearchResult>, List<String>, List<String>)
    >{
      '"Knoblauch"': (
        'Knoblauch',
        [_hit('White Tiger Garnelen'), _hit('Knoblauch', brand: 'Lidl')],
        ['Lidl', 'White Tiger Garnelen'],
        ['Lidl', 'White Tiger Garnelen'],
      ),
      '"Milch"': (
        'Milch',
        [
          _hit('Milch', brand: 'Weihenstephan'),
          _hit('alpina Milch Schokolade'),
          _hit('Milch', brand: 'Gut & Günstig'),
        ],
        ['Weihenstephan', 'Gut & Günstig', 'alpina Milch Schokolade'],
        ['Weihenstephan', 'Gut & Günstig', 'alpina Milch Schokolade'],
      ),
      '"milch" in lower case': (
        'milch',
        [
          _hit('Haltbare Milch', brand: 'Gut & Günstig'),
          _hit('Milch', brand: 'Weihenstephan'),
        ],
        ['Weihenstephan', 'Haltbare Milch Gut & Günstig'],
        ['Weihenstephan', 'Gut & Günstig'],
      ),
    };

/// The texts in [texts] that show, top to bottom.
List<String> rowsOrder(WidgetTester tester, List<String> texts) {
  final known =
      [
        for (final text in texts)
          if (find.text(text).evaluate().isNotEmpty) text,
      ]..sort(
        (a, b) => centerY(
          tester,
          find.text(a),
        ).compareTo(centerY(tester, find.text(b))),
      );
  return known;
}

void main() {
  for (final entry in _tables.entries) {
    final (typed, hits, shown, _) = entry.value;
    searchTest('K20: without a generic food, hits named like the typed word '
        'come first: ${entry.key}', (tester) async {
      await openSearch(tester, ways['Essen']!, hits: hits);
      await typeSearch(tester, typed);
      expect(rowOrder(tester, shown), shown);
    });
  }

  for (final entry in _tables.entries) {
    final (typed, hits, _, markers) = entry.value;
    searchTest('K20: the recipe search shows the same order: ${entry.key}', (
      tester,
    ) async {
      await openSearch(tester, rezept('250 g Haferflocken'), hits: hits);
      await typeSearch(tester, typed);
      expect(rowsOrder(tester, markers), markers);
    });
  }
}
