import 'package:flutter_test/flutter_test.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_scenario.dart';

void main() {
  searchTest('K14: own packs first, then "Bestimmte Marke" with "je 100 g/ml" '
      'at its right, then the brand hits', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [vorratFood('Bauernbrot', left: 320)],
      hits: [
        hit('Roggenbrot', brand: 'Lieken', nutrition: label(kcal: 219)),
        hit('Dinkelbrot', brand: 'Harry', nutrition: label(kcal: 230)),
      ],
    );
    await typeSearch(tester, 'Brot');

    final heading = find.text('Bestimmte Marke');
    expect(heading, findsOneWidget);
    expect(rowOf('Bauernbrot'), findsOneWidget);
    expect(rowOf('Roggenbrot Lieken'), findsOneWidget);
    expect(rowOf('Dinkelbrot Harry'), findsOneWidget);
    expect(
      centerY(tester, rowOf('Bauernbrot')),
      lessThan(centerY(tester, heading)),
    );
    expect(
      centerY(tester, heading),
      lessThan(centerY(tester, rowOf('Roggenbrot Lieken'))),
    );
    expect(
      centerY(tester, rowOf('Roggenbrot Lieken')),
      lessThan(centerY(tester, rowOf('Dinkelbrot Harry'))),
      reason: 'brand hits keep the order of the search',
    );
    final per100 = find.text('je 100 g/ml');
    expect(per100, findsOneWidget);
    expect(centerY(tester, per100), closeTo(centerY(tester, heading), 2));
    expect(
      tester.getCenter(per100).dx,
      greaterThan(tester.getCenter(heading).dx),
    );

    final pack = rowText(tester, rowOf('Bauernbrot'));
    expect(pack, contains('320 g da'));
    expect(pack, isNot(contains('je 100 g')), reason: 'stock text instead');
    expect(find.text('Meine Packung'), findsNothing);
  });

  final naming = <String, (String, String?, String, String)>{
    // typed: (vorrat name, brand, typed, shown)
    'the brand, when the name is the typed word': (
      'Haferflocken',
      'Crownfield',
      'Haferflocken',
      'Crownfield',
    ),
    'the name, when it is not the typed word': (
      'Bauernbrot',
      null,
      'Brot',
      'Bauernbrot',
    ),
    'the name without brand, apart from case': ('Brot', null, 'brot', 'Brot'),
  };
  for (final entry in naming.entries) {
    searchTest('K15: an own pack is named by ${entry.key}', (tester) async {
      final (name, brand, typed, shown) = entry.value;
      await openSearch(
        tester,
        ways['Essen']!,
        vorrat: [vorratFood(name, brand: brand, left: 450)],
      );
      await typeSearch(tester, typed);
      expect(rowOf(shown), findsOneWidget);
      expect(rowText(tester, rowOf(shown)), contains('450 g da'));
      expect(searchRows, findsOneWidget);
    });
  }

  searchTest('K15: a food is an own pack when its name or brand contains '
      'every typed word', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [
        vorratFood('Haferflocken', brand: 'Crownfield', left: 450),
        vorratFood('Skyr', left: 200),
      ],
    );
    await typeSearch(tester, 'crownfield hafer');
    expect(rowOf('Haferflocken'), findsOneWidget);
    expect(rowOf('Skyr'), findsNothing);
  });

  searchTest('K15: the pack whose name is the typed word stands first, none '
      'is hidden', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [
        vorratFood('Bauernbrot', left: 320),
        vorratFood('Brot', brand: 'Harry', left: 1),
      ],
    );
    await typeSearch(tester, 'Brot');
    expect(rowOf('Harry'), findsOneWidget);
    expect(rowOf('Bauernbrot'), findsOneWidget);
    expect(rowOrder(tester, ['Harry', 'Bauernbrot']), ['Harry', 'Bauernbrot']);
  });

  searchTest('K15: two different own packs that fit are both shown', (
    tester,
  ) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [
        vorratFood('Bauernbrot', left: 320),
        vorratFood('Toastbrot', left: 100),
      ],
    );
    await typeSearch(tester, 'Brot');
    expect(rowOf('Bauernbrot'), findsOneWidget);
    expect(rowOf('Toastbrot'), findsOneWidget);
  });
}
