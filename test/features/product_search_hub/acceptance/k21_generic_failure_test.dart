// K21: the page works without generic foods, and with generic foods alone.
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_product_search_sources.dart';
import 'generic_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

void main() {
  group('K21 the page still works', () {
    searchTest('K21: found Apfel, no brands: the card with Apfel, no error '
        'and no heading "Bestimmte Marke"', (tester) async {
      final off = await serverWith(eaten: [serverApfel]);
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Apfel');

      expect(rowOf('Apfel'), findsOneWidget);
      expect(find.text('Bestimmte Marke'), findsNothing);
      expect(find.text('Keine passenden Produkte gefunden.'), findsNothing);
    });

    searchTest('K21: no entry for the word, but brands: the heading '
        '"Bestimmte Marke" and the brands', (tester) async {
      final off = await serverWith(hits: [hit('Apfelmus', brand: 'Zentis')]);
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Apfelmus');

      expect(rowOf('Zentis'), findsOneWidget);
      expect(find.text('Bestimmte Marke'), findsOneWidget);
    });

    searchTest('K21: the server fails, our own catalog found brands: the '
        'catalog brands, no error, no generic food', (tester) async {
      final off = await serverWith(eaten: [serverApfel], fails: true);
      await openSearchHub(
        tester,
        ways['Essen']!,
        catalog: FakeGlobalFoodItemRepository(
          results: [catalogFood(id: 'c1', name: 'Apfelmus Bio')],
        ),
        off: off,
      );
      await typeSearch(tester, 'Apfelmus');

      expect(rowOf('Apfelmus Bio'), findsOneWidget);
      expect(find.text('Bestimmte Marke'), findsOneWidget);
      expect(find.text('Keine passenden Produkte gefunden.'), findsNothing);
      expect(rowOf('Apfel'), findsNothing);
    });
  });
}
