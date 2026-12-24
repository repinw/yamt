// K17, K19: the sizes (K18, K60) of this file moved to k18_k60_sizes_test.dart
// and the missing values (K19) to k19_pencil_test.dart (round 3, K50, S87).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

void _expectInOrder(String text, List<String> parts) {
  var from = 0;
  for (final part in parts) {
    final at = text.indexOf(part, from);
    expect(at, greaterThanOrEqualTo(0), reason: '"$part" in order in: $text');
    from = at + part.length;
  }
}

Future<void> _search(
  WidgetTester tester,
  String typed,
  List<OffProductSearchResult> hits, {
  String way = 'Essen',
}) async {
  await openSearch(tester, ways[way]!, hits: hits);
  await typeSearch(tester, typed);
}

GlobalFoodNutrition get _apple =>
    label(kcal: 52, fat: 0.2, carbs: 11.4, protein: 0.3);

void main() {
  searchTest('K17 (A2): a brand hit shows kcal in the bar, F, KH, E in this '
      'order and, in the Vorrat way, its size at the right end of line 2', (
    tester,
  ) async {
    await _search(tester, 'Apfel', [
      hit('Apfel', brand: 'Vergro', size: '1 kg', nutrition: _apple),
    ], way: 'Vorrat');
    final text = rowText(tester, rowWith('Vergro'));
    expect(kcalOf(tester, rowWith('Vergro')), '52 kcal');
    _expectInOrder(text, ['F 0,2', 'KH 11,4', 'E 0,3']);
    expectTitle(tester, rowWith('Vergro'), [
      'Vergro',
      'Apfel',
    ], exact: 'Vergro');
    expect(endOf(tester, rowWith('Vergro'), ['Vergro', 'Apfel']), '1 kg');
    expect(find.text('Nährwerte verifiziert'), findsNothing);
  });

  final names = <String, (String, String?, String, String)>{
    // (typed, name, brand) -> shown
    'name equals the typed word: only the brand': (
      'Apfel',
      'Vergro',
      'Apfel',
      'Vergro',
    ),
    'name equals the typed word, no brand: "Ohne Marke"': (
      'Apfel',
      null,
      'Apfel',
      'Ohne Marke',
    ),
    'other name: name followed by brand': (
      'Brot',
      'Golden Toast',
      'Toastbrot',
      'Toastbrot Golden Toast',
    ),
    'other name, no brand: the name': ('Brot', null, 'Toastbrot', 'Toastbrot'),
  };
  for (final entry in names.entries) {
    searchTest('K17: brand hit, ${entry.key}', (tester) async {
      final (typed, brand, name, shown) = entry.value;
      await _search(tester, typed, [
        hit(name, brand: brand, nutrition: _apple),
      ]);
      expect(rowOf(shown), findsOneWidget);
      expect(searchRows, findsOneWidget);
    });
  }

  searchTest('K17/K50 (A2): a drink shows no package size in Essen and its '
      'size at the right end of line 2 in the Vorrat way, never "je 100 ml"', (
    tester,
  ) async {
    final drink = [
      hit(
        'Apfelsaft',
        brand: 'Rio',
        size: '0.2 l',
        nutrition: label(kcal: 46, fat: 0, carbs: 11, protein: 0),
      ),
    ];
    await _search(tester, 'Saft', drink);
    expect(rowText(tester, rowOf('Apfelsaft Rio')), isNot(contains('je 100')));
    expect(
      endOf(tester, rowOf('Apfelsaft Rio'), ['Apfelsaft Rio']),
      isNot('200 ml'),
      reason: 'no package size in Essen',
    );
    await _search(tester, 'Saft', drink, way: 'Vorrat');
    final text = rowText(tester, rowWith('Apfelsaft'));
    expectTitle(tester, rowWith('Apfelsaft'), [
      'Apfelsaft',
    ], exact: 'Apfelsaft Rio');
    expect(endOf(tester, rowWith('Apfelsaft'), ['Apfelsaft Rio']), '200 ml');
    expect(text, isNot(contains('je 100')));
  });

  final nutrition = label(kcal: 241, fat: 2.7, carbs: 45, protein: 7.5);
  searchTest('K17: identical brand hits show once', (tester) async {
    await _search(tester, 'Haferflocken', [
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: nutrition,
      ),
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: nutrition,
      ),
    ]);
    expect(rowOf('Gut & Günstig'), findsOneWidget);
  });

  for (final way in ['Vorrat', 'Kombinieren']) {
    searchTest('K17: the same, but one has 380 g, way $way: two rows', (
      tester,
    ) async {
      await _search(tester, 'Haferflocken', [
        hit(
          'Haferflocken',
          brand: 'Gut & Günstig',
          size: '500 g',
          nutrition: nutrition,
        ),
        hit(
          'Haferflocken',
          brand: 'Gut & Günstig',
          size: '380 g',
          nutrition: nutrition,
        ),
      ], way: way);
      expect(rowWith('Gut & Günstig'), findsNWidgets(2));
      for (final (row, size) in [(0, '500 g'), (1, '380 g')]) {
        expectTitle(tester, searchRows.at(row), [
          'Gut & Günstig',
        ], exact: 'Gut & Günstig');
        expect(endOf(tester, searchRows.at(row), ['Gut & Günstig']), size);
      }
    });
  }

  searchTest('K17/K50: the same, but one has 380 g, way Essen: one row, no '
      'size shows', (tester) async {
    await _search(tester, 'Haferflocken', [
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: nutrition,
      ),
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '380 g',
        nutrition: nutrition,
      ),
    ]);
    expect(rowOf('Gut & Günstig'), findsOneWidget);
    expectTitle(tester, rowOf('Gut & Günstig'), [
      'Gut & Günstig',
    ], exact: 'Gut & Günstig');
    expect(
      endOf(tester, rowOf('Gut & Günstig'), ['Gut & Günstig']),
      '100 g',
      reason: 'what the plus takes, never a pack size 380 g or 500 g (K50)',
    );
  });

  searchTest('K17: the same, but one has 229 kcal: two rows', (tester) async {
    await _search(tester, 'Haferflocken', [
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: nutrition,
      ),
      hit(
        'Haferflocken',
        brand: 'Gut & Günstig',
        size: '500 g',
        nutrition: label(kcal: 229, fat: 2.7, carbs: 45, protein: 7.5),
      ),
    ]);
    expect(rowOf('Gut & Günstig'), findsNWidgets(2));
  });
}
