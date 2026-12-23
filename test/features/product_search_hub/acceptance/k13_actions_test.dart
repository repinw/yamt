import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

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

  // Changed by #940 round 2 (U14): the actions no longer hide while the
  // keyboard is open; they stand directly above it (S30 is superseded). The
  // full matrix is in s70_actions_always_there_test.dart.
  searchTest('K13 (U14): with hits and the keyboard open the two buttons '
      'stay, directly above the keyboard', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      hits: [hit('Apfel', brand: 'Vergro', nutrition: fullLabel(52))],
    );
    await typeSearch(tester, 'Apfel');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump(const Duration(milliseconds: 300));
    expect(rowOf('Vergro'), findsOneWidget, reason: 'the hit shows');
    expect(find.text(_ai), findsOneWidget);
    expect(find.text(_own), findsOneWidget);
    expect(
      tester.getRect(find.text(_ai)).bottom,
      lessThanOrEqualTo(900 - 300 + 0.5),
      reason: 'above the keyboard',
    );
  });

  searchTest('K13 (U14): on the start page with the keyboard open the two '
      'buttons stay, directly above the keyboard', (tester) async {
    await openSearch(tester, _quiet('Essen'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(_ai), findsOneWidget);
    expect(find.text(_own), findsOneWidget);
    expect(
      tester.getRect(find.text(_own)).bottom,
      lessThanOrEqualTo(900 - 300 + 0.5),
      reason: 'above the keyboard',
    );
  });
}
