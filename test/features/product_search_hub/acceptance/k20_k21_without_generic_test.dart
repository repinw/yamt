import 'package:flutter_test/flutter_test.dart';

import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _failed = 'Produktsuche fehlgeschlagen.';
const _empty = 'Keine passenden Produkte gefunden.';

void main() {
  searchTest('K20: without a generic food the brand hits keep the order of '
      'the search', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      hits: [
        hit('Apfel', brand: 'Marks & Spencers', nutrition: label(kcal: 591)),
        hit('Apfel', brand: 'Vergro', nutrition: label(kcal: 52)),
        hit('Apfel', brand: 'Lidl'),
        hit('Apfel', brand: 'Edeka', nutrition: label(kcal: 39)),
        hit('Apfel', nutrition: label(kcal: 210)),
      ],
    );
    await typeSearch(tester, 'Apfel');
    final names = ['Marks & Spencers', 'Vergro', 'Lidl', 'Edeka', 'Ohne Marke'];
    expect(rowOrder(tester, names), names);
    expect(rowText(tester, rowOf('Ohne Marke')), contains('210 kcal'));
  });

  searchTest('K21: no generic list entry, brands found: own packs, '
      '"Bestimmte Marke", the brands, no error', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [vorratFood('Bauernbrot', left: 320)],
      hits: [hit('Roggenbrot', brand: 'Lieken', nutrition: label(kcal: 219))],
    );
    await typeSearch(tester, 'Brot');
    final heading = find.text('Bestimmte Marke');
    expect(heading, findsOneWidget);
    expect(
      centerY(tester, rowOf('Bauernbrot')),
      lessThan(centerY(tester, heading)),
    );
    expect(
      centerY(tester, heading),
      lessThan(centerY(tester, rowOf('Roggenbrot Lieken'))),
    );
    expect(find.text(_failed), findsNothing);
    expect(find.text(_empty), findsNothing);
  });

  searchTest('K21: both answered with nothing, an own pack exists: the own '
      'pack shows, no empty text, no error', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [vorratFood('Bauernbrot', left: 320)],
    );
    await typeSearch(tester, 'Brot');
    expect(rowText(tester, rowOf('Bauernbrot')), contains('320 g da'));
    expect(find.text(_empty), findsNothing);
    expect(find.text(_failed), findsNothing);
    expect(
      find.text('Bestimmte Marke'),
      findsNothing,
      reason: 'the heading needs at least one brand hit',
    );
  });

  searchTest('K21: our own catalog found a brand: the page shows it, no '
      'error', (tester) async {
    await openSearchHub(
      tester,
      ways['Essen']!,
      catalog: FakeGlobalFoodItemRepository(
        results: [catalogFood(id: 'c1', name: 'Roggenbrot')],
      ),
      off: FakeOffProductSearchRepository(fails: true),
    );
    await typeSearch(tester, 'Brot');
    expect(find.text('Bestimmte Marke'), findsOneWidget);
    expect(rowOf('Roggenbrot'), findsOneWidget);
    expect(find.text(_failed), findsNothing);
    expect(find.text(_empty), findsNothing);
  });
}
