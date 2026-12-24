// K50 (S81, S87, Fund F7, F11): what stands at the right end of a row's
// second line, one rule for "Zuletzt", the own packs and "Bestimmte Marke".
// The heading over "Zuletzt" and "Bestimmte Marke" reads "je 100 g/ml"
// (K12, K14); no row says "je 100 ml" or "· je 100 ml" (K16, K17).
// A2 (round 4): the right end shows the stock text or nothing; the single
// "ml" and the package size are gone from it, the size stands behind the name
// in Vorrat, Beleg, Kombinieren and "Produkt ersetzen", never in Essen.
// Round 5, A5: the size stands there also beside a stock text ("Skyr · 500 g"
// and "300 g da"), and it looks like the name (text size, weight, colour).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'k33_server_hit_support.dart';
import 'k62_a1_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// One row of the table of K50.
typedef _Case = ({
  List<InventoryItem> vorrat,
  List<OffProductSearchResult> hits,
  String typed,
  List<String> names,
  String essen,
  String vorratWay,
  String? vorratSize,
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
    essen: '231 ml da',
    vorratWay: '231 ml da',
    // Round 5, A5: the size stands behind the name beside the stock text.
    vorratSize: '1 l',
  ),
  'own pack "Skyr", pack 500 g, 300 g left': (
    vorrat: [vorratFood('Skyr', left: 300, initial: 500, weight: '500 g')],
    hits: const [],
    typed: 'Skyr',
    names: ['Skyr'],
    essen: '300 g da',
    vorratWay: '300 g da',
    vorratSize: '500 g',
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
    essen: '',
    vorratWay: '',
    vorratSize: null,
  ),
  'own pack "Mehl", 51 g left': (
    vorrat: [vorratFood('Mehl', left: 51, initial: 1000)],
    hits: const [],
    typed: 'Mehl',
    names: ['Mehl'],
    essen: '51 g da',
    vorratWay: '51 g da',
    vorratSize: null,
  ),
  'own pack "Apfel", 3 Stück left': (
    vorrat: [vorratFood('Apfel', left: 3, unit: InventoryAmountUnit.piece)],
    hits: const [],
    typed: 'Apfel',
    names: ['Apfel'],
    essen: '3 Stück da',
    vorratWay: '3 Stück da',
    vorratSize: null,
  ),
  'brand hit "Birne", Dole, pack 460 g': (
    vorrat: const [],
    hits: [
      foodHit('Birne', brand: 'Dole', size: '460 g', nutrition: fullLabel(55)),
    ],
    typed: 'Birne',
    names: ['Dole', 'Birne'],
    essen: '',
    vorratWay: '',
    vorratSize: '460 g',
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
    essen: '',
    vorratWay: '',
    vorratSize: '1 l',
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
    essen: '',
    vorratWay: '',
    vorratSize: null,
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
    essen: '',
    vorratWay: '',
    vorratSize: null,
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
    essen: '',
    vorratWay: '',
    vorratSize: null,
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
    essen: '',
    vorratWay: '',
    vorratSize: '330 ml',
  ),
};

void main() {
  for (final entry in _table.entries) {
    final row = entry.value;
    for (final way in ['Essen', 'Vorrat']) {
      final expected = way == 'Essen' ? row.essen : row.vorratWay;
      final size = way == 'Vorrat' ? row.vorratSize : null;
      final sizeNote = size == null
          ? ', no size behind the name'
          : ', "· $size" behind the name';
      searchTest('K50 (A2): $way, ${entry.key}: right end '
          '${expected.isEmpty ? 'is empty' : '"$expected"'}'
          '$sizeNote', (tester) async {
        await openSearch(
          tester,
          ways[way]!,
          vorrat: row.vorrat,
          hits: row.hits,
        );
        if (row.typed.isNotEmpty) await typeSearch(tester, row.typed);
        final found = rowWith(row.names.first);
        expect(found, findsOneWidget, reason: 'the row stands there');
        expect(endOf(tester, found, row.names), expected);
        expectTitle(tester, found, row.names, size: size);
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
    searchTest('K50 (round 5, A5): $way, own pack "Skyr", 500 g, 300 g left: '
        '"Skyr · 500 g" at the left, "300 g da" at the right, the size '
        'looks like the name', (tester) async {
      await openSearch(
        tester,
        way == 'Beleg' ? beleg('SKYR') : ways[way]!,
        vorrat: [vorratFood('Skyr', left: 300, initial: 500, weight: '500 g')],
      );
      await typeSearch(tester, 'Skyr');
      final row = rowWith('Skyr');

      expectTitle(tester, row, ['Skyr'], exact: 'Skyr · 500 g');
      expect(endOf(tester, row, ['Skyr']), '300 g da');
      expectSameLookAsTheName(tester, row, ['Skyr'], '500 g');
    });
  }

  searchTest('K50 (round 5, A5): Vorrat, brand hit "Vergro", 1 kg: the size '
      'and the dot look like the name', (tester) async {
    await openSearch(
      tester,
      ways['Vorrat']!,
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

    expectTitle(tester, row, ['Vergro', 'Apfel'], exact: 'Vergro · 1 kg');
    expectSameLookAsTheName(tester, row, ['Vergro', 'Apfel'], '1 kg');
  });

  searchTest('K50 (round 5, A5): Kombinieren, brand hit "Vergro", 1 kg: '
      '"Vergro · 1 kg", the size looks like the name', (tester) async {
    await openSearch(
      tester,
      ways['Kombinieren']!,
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

    expectTitle(tester, row, ['Vergro', 'Apfel'], exact: 'Vergro · 1 kg');
    expectSameLookAsTheName(tester, row, ['Vergro', 'Apfel'], '1 kg');
  });

  searchTest('K50 (round 5, A5): Vorrat, "Zuletzt" "Skyr", a pack of 500 g '
      'eaten up: "Skyr · 500 g" and nothing at the right end (K54)', (
    tester,
  ) async {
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

    expectTitle(tester, row, ['Skyr'], exact: 'Skyr · 500 g');
    expect(endOf(tester, row, ['Skyr']), '');
  });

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
