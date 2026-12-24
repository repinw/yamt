// K50 (S81, S87, Fund F7, F11; Zeile K2, 2026-12-24): what stands at the
// right ends of a row's two lines: the stock text at the end of the first
// line ("1,5 kg da"), what the plus takes at the end of the second line, in
// bold ("100 g", "500 g", "1 Stück"). One rule for "Zuletzt", the own packs
// and "Bestimmte Marke". The kcal stand in the bar below the picture, no
// size stands behind the name. The heading over "Zuletzt" and "Bestimmte
// Marke" reads "je 100 g/ml" (K12, K14); no row says "je 100 ml" or
// "· je 100 ml" without a typed amount (K16, K17).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'k33_server_hit_support.dart';
import 'k62_a1_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// One row of the table of K50: the stock text (first line, both ways), the
/// right end of the second line in Essen and in the Vorrat (null: not
/// asserted, the criteria's table does not say).
typedef _Case = ({
  List<InventoryItem> vorrat,
  List<OffProductSearchResult> hits,
  String typed,
  List<String> names,
  String stock,
  String essen,
  String? vorratWay,
});

final Map<String, _Case> _table = {
  '"Zuletzt" "Milch", 231 ml left in the Vorrat': (
    vorrat: [
      vorratFood(
        'Milch',
        brand: 'Weihenstephan',
        left: 231,
        initial: 1000,
        unit: InventoryAmountUnit.milliliter,
        manual: true,
        weight: '1 l',
        nutrition: label(kcal: 64, fat: 3.5, carbs: 4.8, protein: 3.4),
      ),
    ],
    hits: const [],
    typed: '',
    names: ['Milch', 'Weihenstephan'],
    stock: '231 ml da',
    essen: '100 ml',
    vorratWay: '1 l',
  ),
  'own pack "Skyr", pack 500 g, 300 g left': (
    vorrat: [vorratFood('Skyr', left: 300, initial: 500, weight: '500 g')],
    hits: const [],
    typed: 'Skyr',
    names: ['Skyr'],
    stock: '300 g da',
    essen: '100 g',
    vorratWay: '500 g',
  ),
  'brand hit "Lasagne Bolognese", Betty Bossi, size "1pcs", no weight': (
    vorrat: const [],
    hits: [
      // The server's own text, read by the parser (K33, round 5, A4).
      serverHit(
        name: 'Lasagne Bolognese',
        brand: 'Betty Bossi',
        weight: '1pcs',
      ),
    ],
    typed: 'Lasagne',
    names: ['Betty Bossi', 'Lasagne'],
    stock: '',
    essen: '100 g',
    vorratWay: '',
  ),
  'own pack "Mehl", 51 g left': (
    vorrat: [vorratFood('Mehl', left: 51, initial: 1000, weight: '1000 g')],
    hits: const [],
    typed: 'Mehl',
    names: ['Mehl'],
    stock: '51 g da',
    essen: '51 g',
    vorratWay: '1 kg',
  ),
  'own pack "Apfel", 3 Stück left': (
    vorrat: [vorratFood('Apfel', left: 3, unit: InventoryAmountUnit.piece)],
    hits: const [],
    typed: 'Apfel',
    names: ['Apfel'],
    stock: '3 Stück da',
    essen: '',
    vorratWay: null,
  ),
  'brand hit "Birne", Dole, pack 460 g': (
    vorrat: const [],
    hits: [
      foodHit('Birne', brand: 'Dole', size: '460 g', nutrition: fullLabel(55)),
    ],
    typed: 'Birne',
    names: ['Dole', 'Birne'],
    stock: '',
    essen: '100 g',
    vorratWay: '460 g',
  ),
  'brand hit "Orangensaft", 1 l, values per 100 g': (
    vorrat: const [],
    hits: [
      foodHit(
        'Orangensaft',
        brand: 'Hohes C',
        size: '1 l',
        nutrition: fullLabel(41),
      ),
    ],
    typed: 'Orangensaft',
    names: ['Hohes C', 'Orangensaft'],
    stock: '',
    essen: '100 ml',
    vorratWay: '1 l',
  ),
  'brand hit "Olivenöl", no size, values per 100 ml': (
    vorrat: const [],
    hits: [
      foodHit(
        'Olivenöl',
        brand: 'Bertolli',
        nutrition: label(kcal: 828, fat: 92, carbs: 0, protein: 0),
        per100Ml: true,
      ),
    ],
    typed: 'Olivenöl',
    names: ['Bertolli', 'Olivenöl'],
    stock: '',
    essen: '100 ml',
    vorratWay: '',
  ),
  'brand hit "Olivenöl", no size, values per 100 g': (
    vorrat: const [],
    hits: [
      foodHit(
        'Olivenöl',
        brand: 'Bertolli',
        nutrition: label(kcal: 828, fat: 92, carbs: 0, protein: 0),
      ),
    ],
    typed: 'Olivenöl',
    names: ['Bertolli', 'Olivenöl'],
    stock: '',
    essen: '100 g',
    vorratWay: '',
  ),
  'own pack "Energydrink", 330 ml left, no fat value': (
    vorrat: [
      vorratFood(
        'Energydrink',
        left: 330,
        unit: InventoryAmountUnit.milliliter,
        nutrition: label(kcal: 45, carbs: 11, protein: 0),
      ),
    ],
    hits: const [],
    typed: 'Energydrink',
    names: ['Energydrink', 'Nährwerte fehlen'],
    stock: '',
    essen: '',
    vorratWay: '',
  ),
  'brand hit "Energydrink", 330 ml, no values at all': (
    vorrat: const [],
    hits: [
      foodHit(
        'Energydrink',
        brand: 'Bullo',
        size: '330 ml',
        nutrition: label(),
      ),
    ],
    typed: 'Energydrink',
    names: ['Bullo', 'Energydrink', 'Nährwerte fehlen'],
    stock: '',
    essen: '',
    vorratWay: '',
  ),
};

void main() {
  for (final entry in _table.entries) {
    final row = entry.value;
    for (final way in ['Essen', 'Vorrat']) {
      final end = way == 'Essen' ? row.essen : row.vorratWay;
      searchTest('K50: $way, ${entry.key}: line 1 ends '
          '${row.stock.isEmpty ? 'with nothing' : '"${row.stock}"'}, line 2 '
          '${end == null
              ? 'is not asserted'
              : end.isEmpty
              ? 'ends with '
                    'nothing'
              : 'ends "$end"'}', (tester) async {
        await openSearch(
          tester,
          ways[way]!,
          vorrat: row.vorrat,
          hits: row.hits,
        );
        if (row.typed.isNotEmpty) await typeSearch(tester, row.typed);
        final found = rowWith(row.names.first);
        expect(found, findsOneWidget, reason: 'the row stands there');
        expect(stockOf(tester, found, row.names), row.stock);
        if (end != null) expect(endOf(tester, found, row.names), end);
        expectTitle(tester, found, row.names);
      });
    }
  }

  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K12/K50: $way, the heading of "Zuletzt" reads "je 100 g/ml" '
        'and no row says "je 100 ml"', (tester) async {
      await openSearch(
        tester,
        ways[way]!,
        vorrat: [
          vorratFood(
            'Milch',
            left: 231,
            initial: 1000,
            unit: InventoryAmountUnit.milliliter,
            manual: true,
            weight: '1 l',
            nutrition: label(kcal: 64, fat: 3.5, carbs: 4.8, protein: 3.4),
          ),
          vorratFood('Haferflocken', left: 450, manual: true),
        ],
      );
      final heading = find.text('Zuletzt');
      final basis = find.text('je 100 g/ml');
      expect(heading, findsOneWidget);
      expect(basis, findsOneWidget, reason: 'the basis at the heading');
      expect(centerY(tester, basis), closeTo(centerY(tester, heading), 2));
      expect(
        tester.getCenter(basis).dx,
        greaterThan(tester.getCenter(heading).dx),
      );
      expect(find.text('je 100 g'), findsNothing);
      expect(find.text('je 100 ml'), findsNothing);
      expect(find.textContaining('je 100 ml'), findsNothing);
      expect(
        rowText(tester, rowWith('Milch')),
        isNot(contains('je 100')),
        reason: 'no row says its basis',
      );
    });

    searchTest(
      'K14/K50 (A2): $way, the line "je 100 g/ml" stands above the card and '
      'at the right of "Bestimmte Marke", the rows say no basis',
      (tester) async {
        await openSearch(
          tester,
          ways[way]!,
          vorrat: [vorratFood('Bauernbrot', left: 320)],
          hits: [
            foodHit('Roggenbrot', brand: 'Lieken', nutrition: fullLabel(219)),
          ],
        );
        await typeSearch(tester, 'Brot');
        expect(find.text('Bestimmte Marke'), findsOneWidget);
        expectLines(tester, card: 'je 100 g/ml', brand: 'je 100 g/ml');
        expect(find.text('je 100 g'), findsNothing);
        expectNoBasisInRows(tester);
        expect(
          rowText(tester, rowWith('Bauernbrot')),
          isNot(contains('je 100')),
        );
        expect(rowText(tester, rowWith('Lieken')), isNot(contains('je 100')));
      },
    );
  }

  for (final way in ['Vorrat', 'Beleg']) {
    searchTest('K50: $way, own pack "Skyr", 500 g, 300 g left: "Skyr" at '
        'the left of line 1, "300 g da" at its right end, "500 g" at the '
        'right end of line 2, no size behind the name', (tester) async {
      await openSearch(
        tester,
        way == 'Beleg' ? beleg('SKYR') : ways[way]!,
        vorrat: [vorratFood('Skyr', left: 300, initial: 500, weight: '500 g')],
      );
      await typeSearch(tester, 'Skyr');
      final row = rowWith('Skyr');

      expectTitle(tester, row, ['Skyr'], exact: 'Skyr');
      expect(stockOf(tester, row, ['Skyr']), '300 g da');
      expect(endOf(tester, row, ['Skyr']), '500 g');
    });
  }

  for (final way in ['Vorrat', 'Kombinieren']) {
    searchTest('K50: $way, brand hit "Vergro", 1 kg: "Vergro" alone as the '
        'title, "1 kg" at the right end of line 2', (tester) async {
      await openSearch(
        tester,
        ways[way]!,
        hits: [
          foodHit(
            'Apfel',
            brand: 'Vergro',
            size: '1 kg',
            nutrition: fullLabel(52),
          ),
        ],
      );
      await typeSearch(tester, 'Apfel');
      final row = rowWith('Vergro');

      expectTitle(tester, row, ['Vergro', 'Apfel'], exact: 'Vergro');
      expect(stockOf(tester, row, ['Vergro', 'Apfel']), '');
      expect(endOf(tester, row, ['Vergro', 'Apfel']), '1 kg');
    });
  }

  searchTest('K50: Beleg, brand hit "Haferflocken", Kölln, 500 g: "500 g" '
      'at the right end of line 2', (tester) async {
    await openSearch(
      tester,
      beleg('HAFERFL'),
      hits: [
        foodHit(
          'Haferflocken',
          brand: 'Kölln',
          size: '500 g',
          nutrition: fullLabel(372),
        ),
      ],
    );
    await typeSearch(tester, 'Haferflocken');
    final row = rowWith('Kölln');

    expect(stockOf(tester, row, ['Kölln', 'Haferflocken']), '');
    expect(endOf(tester, row, ['Kölln', 'Haferflocken']), '500 g');
  });

  searchTest('K50: Vorrat, "Zuletzt" "Skyr", a pack of 500 g eaten up: '
      '"Skyr" alone, "500 g" at the right end of line 2, no stock text '
      '(K54)', (tester) async {
    await openSearch(
      tester,
      ways['Vorrat']!,
      vorrat: [
        vorratFood(
          'Skyr',
          left: 0,
          initial: 500,
          manual: true,
          weight: '500 g',
          lastConsumedAt: DateTime.utc(2026, 12, 21),
        ),
      ],
    );
    final row = rowWith('Skyr');

    expectTitle(tester, row, ['Skyr'], exact: 'Skyr');
    expect(stockOf(tester, row, ['Skyr']), '');
    expect(endOf(tester, row, ['Skyr']), '500 g');
  });

  // The generic foods of the table: the portion in Essen, "1 Stück" in the
  // Vorrat, nothing where the plus asks (K36) or in Beleg (no plus).
  final generics = <String, (String, Map<String, Object?>, String)>{
    'Essen, generic "Apfel" (portions 90 g, 125 g)': (
      'Essen',
      fixtureApfel,
      '90 g',
    ),
    'Vorrat, generic "Apfel" (medium piece 125 g)': (
      'Vorrat',
      fixtureApfel,
      '1 Stück',
    ),
    'Vorrat, generic "Mehl" (the plus asks, K36)': ('Vorrat', fixtureMehl, ''),
    'Beleg, generic "Apfel"': ('Beleg', fixtureApfel, ''),
  };
  for (final entry in generics.entries) {
    final (way, food, end) = entry.value;
    final name = food['name']! as String;
    searchTest('K50: ${entry.key}: nothing at the end of line 1, '
        '${end.isEmpty ? 'nothing' : '"$end"'} at the end of line 2', (
      tester,
    ) async {
      final off = await serverWith(eaten: [food], raw: [food]);
      await openCollecting(
        tester,
        way == 'Beleg' ? beleg('APFEL') : ways[way]!,
        off: off,
      );
      await typeSearch(tester, name);
      final row = rowOf(name);

      expect(stockOf(tester, row, [name]), '');
      expect(endOf(tester, row, [name]), end);
    });
  }

  searchTest('K16/K50: a drink in the Vorrat says "600 ml da" and nothing '
      'after it, in Essen and in the Vorrat', (tester) async {
    for (final way in ['Essen', 'Vorrat']) {
      await openSearch(
        tester,
        ways[way]!,
        vorrat: [
          vorratFood(
            'Milch',
            left: 600,
            unit: InventoryAmountUnit.milliliter,
            nutrition: label(kcal: 64, fat: 3.5, carbs: 4.8, protein: 3.4),
          ),
        ],
      );
      await typeSearch(tester, 'Milch');
      final text = rowText(tester, rowWith('Milch'));
      expect(text, contains('600 ml da'), reason: way);
      expect(text, isNot(contains('·')), reason: '$way: no dot');
      expect(text, isNot(contains('je 100 ml')), reason: way);
    }
  });
}
