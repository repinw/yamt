// K18, K60 (Fund F22), K50: a package size looks the same everywhere, and
// whole kilograms and litres read "kg" and "l". A size shows in the rows of
// Vorrat, Beleg, "Produkt wechseln" and Kombinieren, never in Essen. (A2)
// It stands behind the name, "Vergro · 1 kg", not at the right end. The
// stock text follows the same rule.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'a2_support.dart';
import 'k33_server_hit_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

void main() {
  // size from the source -> what the Vorrat row shows ('' for nothing)
  final sizes = <String, String>{
    '500g': '500 g',
    '500 g': '500 g',
    '0380 g': '380 g',
    '1000 g': '1 kg',
    '2000 ml': '2 l',
    '1 kg': '1 kg',
    '1250 g': '1250 g',
    '0.2 l': '200 ml', // round 5, B2: under 1 l it reads in ml
    '1pcs': '',
    '': '',
  };
  for (final entry in sizes.entries) {
    final shown = entry.value;
    for (final way in ['Vorrat', 'Kombinieren']) {
      searchTest('K18/K60 (A2): $way, size "${entry.key}" shows '
          '${shown.isEmpty ? 'nothing' : '"· $shown" behind the name'}', (
        tester,
      ) async {
        await openSearch(
          tester,
          ways[way]!,
          hits: [
            foodHit(
              'Apfel',
              brand: 'Vergro',
              size: entry.key.isEmpty ? null : entry.key,
              nutrition: fullLabel(52),
            ),
          ],
        );
        await typeSearch(tester, 'Apfel');
        final row = rowWith('Vergro');
        expect(row, findsOneWidget);
        expectTitle(tester, row, [
          'Apfel',
          'Vergro',
        ], exact: shown.isEmpty ? 'Vergro' : 'Vergro · $shown');
        expect(
          endOf(tester, row, ['Apfel', 'Vergro']),
          '',
          reason: 'nothing at the right end (A2, K50)',
        );
      });
    }
  }

  searchTest('K18 (A4): Vorrat, "Lasagne Bolognese" with the size "1pcs" from '
      'the server and no weight shows no size behind the name', (tester) async {
    await openSearch(
      tester,
      ways['Vorrat']!,
      hits: [
        serverHit(
          name: 'Lasagne Bolognese',
          brand: 'Betty Bossi',
          weight: '1pcs',
        ),
      ],
    );
    await typeSearch(tester, 'Lasagne');
    final row = rowWith('Betty Bossi', or: 'Lasagne');
    expectTitle(tester, row, ['Betty Bossi', 'Lasagne']);
    expect(endOf(tester, row, ['Betty Bossi', 'Lasagne']), '');
  });

  for (final size in ['500 g', '1000 g', '1 kg', '0.2 l']) {
    searchTest('K18/K50: Essen, size "$size" does not show in the row', (
      tester,
    ) async {
      await openSearch(
        tester,
        ways['Essen']!,
        hits: [
          foodHit(
            'Apfel',
            brand: 'Vergro',
            size: size,
            nutrition: fullLabel(52),
          ),
        ],
      );
      await typeSearch(tester, 'Apfel');
      final row = rowWith('Vergro');
      expect(row, findsOneWidget);
      final text = rowText(tester, row);
      expect(text, contains('52 kcal'));
      expect(
        RegExp(r'\d[\d.,]* ?(g|kg|l)\b').hasMatch(text.replaceAll('kcal', '')),
        isFalse,
        reason: 'no package size in Essen: $text',
      );
    });
  }

  // (amount, unit, stock text)
  final stock = <(int, InventoryAmountUnit, String)>[
    (999, InventoryAmountUnit.gram, '999 g da'),
    (1000, InventoryAmountUnit.gram, '1 kg da'),
    // Round 5, B3: from 1000 on in kg or l where two decimals say it exactly.
    (1250, InventoryAmountUnit.gram, '1,25 kg da'),
    (1500, InventoryAmountUnit.gram, '1,5 kg da'),
    (1234, InventoryAmountUnit.gram, '1234 g da'),
    (1500, InventoryAmountUnit.milliliter, '1,5 l da'),
    (2000, InventoryAmountUnit.gram, '2 kg da'),
    (1000, InventoryAmountUnit.milliliter, '1 l da'),
    (2000, InventoryAmountUnit.milliliter, '2 l da'),
  ];
  for (final (left, unit, text) in stock) {
    for (final way in ['Essen', 'Vorrat']) {
      searchTest('K60: $way, $left ${unit.name} in the Vorrat reads "$text"', (
        tester,
      ) async {
        await openSearch(
          tester,
          ways[way]!,
          vorrat: [vorratFood('Skyr', left: left, initial: left, unit: unit)],
        );
        await typeSearch(tester, 'Skyr');
        expect(rightEnd(tester, rowWith('Skyr'), ['Skyr']), text);
      });
    }
  }
}
