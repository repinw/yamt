// K53: a plan for a later day ("Einplanen") that fails says so in the words of
// planning, keeps the food, and plans it on a retry; the days sheet of one
// food names it.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'collect_scenario.dart';
import 'k53_support.dart';
import 'round3_harness.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

final _laterDay = ProductSearchHubRouteArgs.diary(
  preselectedMealType: MealType.lunch,
  preselectedLoggedAt: DateTime(2026, 12, 25, 12),
);

const _failed =
    'Wir konnten die Lebensmittel nicht einplanen. Was noch fehlt, bleibt '
    'gesammelt.';

void main() {
  searchTest('K53: "Einplanen" for a later day fails: the message of '
      'planning, the food stays on the list, the retry plans it once', (
    tester,
  ) async {
    final app = await openRound3(
      tester,
      _laterDay,
      hits: appleAndRice(),
      planned: FlakyPlans(failAt: 1),
    );
    await typeAndCollect(tester, 'Apfel', 'Vergro');
    await openList(tester, 1);

    await tester.tap(find.textContaining('Einplanen').first);
    await settle(tester);

    expect(find.text(_failed), findsOneWidget, reason: 'the message');
    expect(find.textContaining('Tagebuch'), findsNothing, reason: 'not diary');
    expect(app.planned.plans, isEmpty);
    expect(find.text('Apfel'), findsOneWidget, reason: 'still on the list');
    expect(find.byKey(searchFieldKey), findsNothing, reason: 'list stays');

    await tester.pump(const Duration(seconds: 15));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.textContaining('Einplanen').first);
    await settle(tester);

    expect(app.planned.plans.map((p) => p.name), ['Apfel']);
    expect(app.planned.plans.single.loggedAt.day, 25);
    expect(app.diary.entries, isEmpty);
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  });

  searchTest('K53: the days sheet of one food is titled "Planen · Apfel"', (
    tester,
  ) async {
    await openRound3(tester, essenSnack, hits: appleAndRice());
    await typeAndCollect(tester, 'Apfel', 'Vergro');
    await openList(tester, 1);

    await openDaysSheet(tester);

    expect(find.textContaining('Planen · Apfel'), findsOneWidget);
    expect(find.textContaining('1 Lebensmittel'), findsNothing);
  });
}
