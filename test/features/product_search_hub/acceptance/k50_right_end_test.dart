// K50 (S81, S87, Fund F7, F11): what stands at the right end of a row's
// second line, one rule for "Zuletzt", the own packs and "Bestimmte Marke".
// The heading over "Zuletzt" and "Bestimmte Marke" reads "je 100 g/ml"
// (K12, K14); no row says "je 100 ml" or "· je 100 ml" (K16, K17).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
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
  ),
  'own pack "Mehl", 51 g left': (
    vorrat: [vorratFood('Mehl', left: 51, initial: 1000)],
    hits: const [],
    typed: 'Mehl',
    names: ['Mehl'],
    essen: '51 g da',
    vorratWay: '51 g da',
  ),
  'own pack "Apfel", 3 Stück left': (
    vorrat: [vorratFood('Apfel', left: 3, unit: InventoryAmountUnit.piece)],
    hits: const [],
    typed: 'Apfel',
    names: ['Apfel'],
    essen: '3 Stück da',
    vorratWay: '3 Stück da',
  ),
  'brand hit "Birne", Dole, pack 460 g': (
    vorrat: const [],
    hits: [
      foodHit('Birne', brand: 'Dole', size: '460 g', nutrition: fullLabel(55)),
    ],
    typed: 'Birne',
    names: ['Dole', 'Birne'],
    essen: '',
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
    essen: 'ml',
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
    essen: 'ml',
    vorratWay: 'ml',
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
  ),
};

void main() {
  for (final entry in _table.entries) {
    final row = entry.value;
    for (final way in ['Essen', 'Vorrat']) {
      final expected = way == 'Essen' ? row.essen : row.vorratWay;
      searchTest('K50: $way, ${entry.key}: right end '
          '${expected.isEmpty ? 'is empty' : '"$expected"'}', (tester) async {
        await openSearch(
          tester,
          ways[way]!,
          vorrat: row.vorrat,
          hits: row.hits,
        );
        if (row.typed.isNotEmpty) await typeSearch(tester, row.typed);
        final found = rowWith(row.names.first);
        expect(found, findsOneWidget, reason: 'the row stands there');
        expect(rightEnd(tester, found, row.names), expected);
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

    searchTest('K14/K50: $way, "Bestimmte Marke" reads "je 100 g/ml" at its '
        'right, the own pack row and the brand rows say no basis', (
      tester,
    ) async {
      await openSearch(
        tester,
        ways[way]!,
        vorrat: [vorratFood('Bauernbrot', left: 320)],
        hits: [
          foodHit('Roggenbrot', brand: 'Lieken', nutrition: fullLabel(219)),
        ],
      );
      await typeSearch(tester, 'Brot');
      final heading = find.text('Bestimmte Marke');
      final basis = find.text('je 100 g/ml');
      expect(heading, findsOneWidget);
      expect(basis, findsOneWidget, reason: 'the basis at the heading');
      expect(centerY(tester, basis), closeTo(centerY(tester, heading), 2));
      expect(find.text('je 100 g'), findsNothing);
      expect(rowText(tester, rowWith('Bauernbrot')), isNot(contains('je 100')));
      expect(rowText(tester, rowWith('Lieken')), isNot(contains('je 100')));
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
