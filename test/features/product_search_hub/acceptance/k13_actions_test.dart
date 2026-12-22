import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_scenario.dart';

const _ai = 'Mit KI schätzen';
const _own = 'Selbst eintragen';

ProductSearchHubRouteArgs _quiet(String way) => switch (way) {
  'Essen' => const ProductSearchHubRouteArgs.diary(),
  _ => const ProductSearchHubRouteArgs.inventory(),
};

void main() {
  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K13: two buttons side by side at the bottom ($way)', (
      tester,
    ) async {
      await openSearch(tester, _quiet(way));
      expect(find.text(_ai), findsOneWidget);
      expect(find.text(_own), findsOneWidget);
      final ai = tester.getCenter(find.text(_ai));
      final own = tester.getCenter(find.text(_own));
      expect(own.dy, closeTo(ai.dy, 2), reason: 'side by side');
      expect(own.dx, greaterThan(ai.dx));
      expect(ai.dy, greaterThan(900 * 0.7), reason: 'at the bottom');
      expect(find.text('Erstellen'), findsNothing);
    });
  }

  searchTest('K13: with hits and the keyboard open the two buttons stay '
      'hidden, and come back once the keyboard closes', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      hits: [hit('Apfel', brand: 'Vergro', nutrition: label(kcal: 52))],
    );
    await typeSearch(tester, 'Apfel');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump(const Duration(milliseconds: 300));
    expect(rowOf('Vergro'), findsOneWidget, reason: 'the hit shows');
    expect(find.text(_ai), findsNothing);
    expect(find.text(_own), findsNothing);

    tester.view.resetViewInsets();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(_ai), findsOneWidget);
    expect(find.text(_own), findsOneWidget);
  });

  searchTest('K13: on the start page with the keyboard open the two buttons '
      'are hidden too', (tester) async {
    await openSearch(tester, _quiet('Essen'));
    expect(find.text(_own), findsOneWidget, reason: 'precondition');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(_ai), findsNothing);
    expect(find.text(_own), findsNothing);
  });
}
