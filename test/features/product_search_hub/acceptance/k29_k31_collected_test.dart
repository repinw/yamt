import 'package:flutter_test/flutter_test.dart';

import 'collect_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _discard = 'Gesammeltes verwerfen?';

Future<void> _collectThree(WidgetTester tester, String way, int n) async {
  await openCollecting(
    tester,
    ways[way]!,
    vorrat: [
      for (final name in ['Skyr', 'Quark', 'Mehl'].take(n))
        vorratFood(name, weight: '500 g', serving: 100),
    ],
  );
  for (final name in ['Skyr', 'Quark', 'Mehl'].take(n)) {
    await typeSearch(tester, name);
    await collect(tester, name);
  }
}

void main() {
  searchTest('K29: while collecting a row tap opens a page and leaves the '
      'collection as it is', (tester) async {
    final routes = PushedRoutes();
    await openCollecting(tester, essen, routes: routes, hits: appleAndRice());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'Reis');
    final before = routes.pushed.length;

    await tester.tap(
      find.descendant(of: rowOf('Uncle'), matching: find.text('Uncle')),
    );
    await settle(tester);

    expect(routes.pushed.length, greaterThan(before));
    await backOutOfFoodPage(tester);
    expect(barOf(1), findsWidgets, reason: 'leaving changes nothing');
    expect(find.text(barText('Vergro', '90 g')), findsOneWidget);
  });

  final sentences = <(String, int), String>{
    ('Essen', 3): 'Wir tragen die 3 Lebensmittel nicht ein.',
    ('Essen', 1): 'Wir tragen das Lebensmittel nicht ein.',
    ('Vorrat', 3): 'Wir legen die 3 Lebensmittel nicht in den Vorrat.',
    ('Vorrat', 1): 'Wir legen das Lebensmittel nicht in den Vorrat.',
  };
  for (final entry in sentences.entries) {
    final (way, n) = entry.key;
    searchTest('K31: leaving with $n collected asks first ($way)', (
      tester,
    ) async {
      await _collectThree(tester, way, n);
      await tester.tap(find.bySemanticsLabel('Zurück').first);
      await settle(tester);
      expect(find.text(_discard), findsOneWidget);
      expect(find.text(entry.value), findsOneWidget);
      expect(find.text('Verwerfen'), findsOneWidget);
      expect(find.text('Weiter sammeln'), findsOneWidget);
      expect(find.text('Weiter bearbeiten'), findsNothing);
      expect(find.text('OK'), findsNothing);
      expect(find.text('Abbrechen'), findsNothing);
    });
  }

  searchTest('K31: "Verwerfen" closes the search and saves nothing', (
    tester,
  ) async {
    await _collectThree(tester, 'Essen', 3);
    await phoneBack(tester);
    await tester.tap(find.text('Verwerfen'));
    await settle(tester);
    expect(find.byKey(searchFieldKey), findsNothing);
    expect(find.byKey(openPageButtonKey), findsOneWidget);
  });

  searchTest('K31: "Weiter sammeln" keeps everything collected', (
    tester,
  ) async {
    await _collectThree(tester, 'Essen', 3);
    await tester.tap(find.bySemanticsLabel('Zurück').first);
    await settle(tester);
    await tester.tap(find.text('Weiter sammeln'));
    await settle(tester);
    expect(find.text(_discard), findsNothing);
    expect(find.byKey(searchFieldKey), findsOneWidget);
    expect(barOf(3), findsWidgets);
  });

  searchTest('K31: nothing collected, back leaves without a question', (
    tester,
  ) async {
    await openCollecting(tester, essen);
    await tester.tap(find.bySemanticsLabel('Zurück').first);
    await settle(tester);
    expect(find.text(_discard), findsNothing);
    expect(find.byKey(searchFieldKey), findsNothing);
  });
}
