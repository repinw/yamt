// K51 (Fund F25): a searched code shows an own pack and the hits that differ
// from it, both; the same values show once; a typed name keeps S33. A hit
// that lacks a value gives way to another row of the same code that has all
// four.
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_search_vorrat.dart';
import 'k51_code_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

void main() {
  for (final way in ['Essen', 'Vorrat']) {
    for (final (field, hitValues) in [
      ('kcal', label(kcal: 65, fat: 1, carbs: 10, protein: 5)),
      ('fat', label(kcal: 61, fat: 2, carbs: 10, protein: 5)),
      ('carbs', label(kcal: 61, fat: 1, carbs: 11, protein: 5)),
      ('protein', label(kcal: 61, fat: 1, carbs: 10, protein: 6)),
    ]) {
      searchTest('K51/S33: $way, the scanned own pack "Skyr Milbona" (61 '
          'kcal) and a hit that differs in $field: both rows, the own pack '
          'on top', (tester) async {
        await openForCode(
          tester,
          ways[way]!,
          hits: [codeHit('Skyr', brand: 'Milbona', nutrition: hitValues)],
          stock: [skyrPack()],
        );
        await scanCode(tester);

        expect(searchRows, findsNWidgets(2), reason: 'own pack and hit');
        expect(
          find.bySemanticsLabel('Skyr Milbona dazunehmen'),
          findsNWidgets(2),
          reason: 'the own pack is titled like a hit: name and brand',
        );
        final first = searchRows.at(0);
        final second = searchRows.at(1);
        expect(
          tester.getCenter(first).dy,
          lessThan(tester.getCenter(second).dy),
        );
        expect(
          rowText(tester, first),
          contains('300 g da'),
          reason: 'the own pack stands on top and says what is left',
        );
        expect(rowText(tester, second), isNot(contains('300 g da')));
        expect(
          rowText(tester, second),
          contains(field == 'kcal' ? '65 kcal' : '61 kcal'),
        );
      });
    }

    searchTest('K51/S33: $way, the scanned own pack and a hit with the same '
        'values: one row, the own pack', (tester) async {
      await openForCode(
        tester,
        ways[way]!,
        hits: [
          codeHit(
            'Skyr',
            brand: 'Milbona',
            nutrition: label(kcal: 61, fat: 1, carbs: 10, protein: 5),
          ),
        ],
        stock: [skyrPack()],
      );
      await scanCode(tester);

      expect(searchRows, findsOneWidget);
      expect(rowText(tester, searchRows), contains('300 g da'));
      expect(
        find.bySemanticsLabel('Skyr Milbona dazunehmen'),
        findsOneWidget,
        reason: 'titled with name and brand',
      );
    });
  }

  searchTest('S33 (K51 does not change it): a typed name "Skyr" with a hit of '
      'the same code and other values: only the own pack', (tester) async {
    await openForCode(
      tester,
      ways['Essen']!,
      wordHits: [
        codeHit(
          'Skyr',
          brand: 'Milbona',
          nutrition: label(kcal: 65, fat: 1, carbs: 10, protein: 5),
        ),
      ],
      stock: [skyrPack()],
    );
    await typeSearch(tester, 'Skyr');

    expect(searchRows, findsOneWidget, reason: 'the hit stays hidden (S33)');
    expect(rowText(tester, searchRows), contains('300 g da'));
  });

  group('K51: a hit without all four values', () {
    final missing = label(kcal: 45, fat: 1, carbs: 2);
    final full = label(kcal: 45, fat: 1, carbs: 2, protein: 3);
    for (final fullFirst in [false, true]) {
      searchTest('K51: "Energydrink" without a value from one source and '
          'with all four from another (${fullFirst ? 'full' : 'incomplete'} '
          'first): only the row with the values', (tester) async {
        final a = codeHit('Energydrink', brand: 'Bullo', nutrition: missing);
        final b = codeHit('Energydrink', brand: 'Bullo', nutrition: full);
        await openForCode(
          tester,
          ways['Essen']!,
          hits: fullFirst ? [b, a] : [a, b],
        );
        await scanCode(tester);

        expect(
          searchRows,
          findsOneWidget,
          reason: 'the incomplete one gives way',
        );
        expect(
          rowText(tester, searchRows),
          isNot(contains('Nährwerte fehlen')),
        );
        expect(pencilIn(searchRows), findsNothing);
        expect(find.bySemanticsLabel(RegExp('dazunehmen')), findsOneWidget);
      });
    }

    searchTest('K51: a hit without values and an own pack of the same code '
        'with all values: only the own pack', (tester) async {
      await openForCode(
        tester,
        ways['Essen']!,
        hits: [codeHit('Energydrink', brand: 'Bullo', nutrition: label())],
        stock: [
          vorratFood(
            'Energydrink',
            brand: 'Bullo',
            left: 330,
            barcode: scannedCode,
            nutrition: full,
          ),
        ],
      );
      await scanCode(tester);

      expect(searchRows, findsOneWidget);
      final text = rowText(tester, searchRows);
      expect(text, isNot(contains('Nährwerte fehlen')));
      expect(text, contains('330 g da'), reason: 'it is the own pack');
    });

    searchTest('K51 (S46): an own pack that lacks a value still shows, next '
        'to the hit with all four', (tester) async {
      await openForCode(
        tester,
        ways['Essen']!,
        hits: [codeHit('Energydrink', brand: 'Bullo', nutrition: full)],
        stock: [
          vorratFood(
            'Energydrink',
            brand: 'Bullo',
            left: 330,
            barcode: scannedCode,
            nutrition: missing,
          ),
        ],
      );
      await scanCode(tester);

      expect(searchRows, findsNWidgets(2), reason: 'own pack and hit');
      expect(find.text('Nährwerte fehlen'), findsOneWidget);
      expect(pencilIn(searchRows), findsOneWidget);
    });

    searchTest('K51: the only hit lacks a value: it shows with "Nährwerte '
        'fehlen"', (tester) async {
      await openForCode(
        tester,
        ways['Essen']!,
        hits: [codeHit('Energydrink', brand: 'Bullo', nutrition: missing)],
      );
      await scanCode(tester);

      expect(searchRows, findsOneWidget);
      expect(rowText(tester, searchRows), contains('Nährwerte fehlen'));
      expect(pencilIn(searchRows), findsOneWidget);
    });
  });
}
