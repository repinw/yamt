// K13 (S73): "Mit KI schätzen" and "Selbst eintragen" while collecting start
// with the day and meal of what is collected, not with those of the way in.
// A change on the page of the estimate itself still applies to everything
// (S61).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

final _yesterday = DateTime(2026, 12, 21);

void _expectYesterdayDinner(String label, String where) {
  expect(label, contains('Abendessen'), reason: '$where: the meal');
  expect(label, contains('21'), reason: '$where: yesterday');
  expect(label, isNot(contains('Heute')), reason: '$where: not today');
}

void main() {
  final ways = {
    'a preselected day and "Frühstück"': essen,
    'no preselected day': const ProductSearchHubRouteArgs.diary(),
  };

  for (final MapEntry(key: way, value: args) in ways.entries) {
    for (final own in [false, true]) {
      searchTest('K13 (S73): $way, day and meal changed in the list to '
          'yesterday and "Abendessen", then '
          '${own ? '"Selbst eintragen"' : '"Mit KI schätzen"'} confirmed '
          'unchanged: the list and the diary keep them', (tester) async {
        final app = await openCollecting(
          tester,
          args,
          hits: appleAndRice(),
          moreOverrides: [
            foodEstimateRepositoryProvider.overrideWithValue(
              const FixedEstimates(),
            ),
          ],
        );
        await typeSearch(tester, 'Apfel');
        await collect(tester, 'Vergro');
        await openList(tester, 1);
        await pickMeal(tester, MealType.dinner);
        await pickYesterday(tester);
        _expectYesterdayDinner(whenLabel(tester), 'the list');
        await backToSearch(tester);

        if (own) {
          await enterOwnFood(tester, 'Hafergrütze');
        } else {
          await askTheAi(tester);
        }
        _expectYesterdayDinner(whenLabel(tester), 'the page that opened');
        await confirmThePage(tester);

        await openList(tester, 2);
        _expectYesterdayDinner(whenLabel(tester), 'the list after');
        await tester.tap(find.textContaining('Ins Tagebuch'));
        await settle(tester);

        final names = own ? 'Hafergrütze' : 'Nudeln mit Pesto';
        expect(
          app.diary.entries.map((e) => e.name),
          unorderedEquals(['Apfel', names]),
        );
        for (final entry in app.diary.entries) {
          expect(entry.mealType, MealType.dinner, reason: entry.name);
          expect(
            DateUtils.dateOnly(entry.loggedAt),
            _yesterday,
            reason: entry.name,
          );
        }
      });
    }
  }

  searchTest('K13 (S61): a meal changed on the page of the estimate itself '
      'applies to everything collected', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      hits: appleAndRice(),
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const FixedEstimates(),
        ),
      ],
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await openList(tester, 1);
    await pickMeal(tester, MealType.dinner);
    await backToSearch(tester);

    await askTheAi(tester);
    await pickMeal(tester, MealType.lunch);
    expect(whenLabel(tester), contains('Mittagessen'));
    await confirmThePage(tester);

    await openList(tester, 2);
    expect(whenLabel(tester), contains('Mittagessen'));
    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries, hasLength(2));
    for (final entry in app.diary.entries) {
      expect(entry.mealType, MealType.lunch, reason: entry.name);
    }
  });
}
