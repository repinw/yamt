// K53 (S80, round 3 of #940): "Planen" in the list plans everything
// collected, for the day and meal at the top, as on the eat page (inventory
// K29 to K47). One test per kind of collected food, per day at the top.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import 'collect_scenario.dart';
import 'k53_support.dart';
import 'round3_harness.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

final _today = DateTime(2026, 12, 23);

void _expectClosed() {
  expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  expect(find.byKey(searchFieldKey), findsNothing);
}

void main() {
  for (final kind in Kind.values) {
    searchTest('K53: "Planen" plans ${kind.planName} ${kind.grams} g for '
        'today, Snack: no diary entry, the Vorrat unchanged', (tester) async {
      final app = await openK53(tester);
      final stock = stockBefore(app);
      await collectKinds(tester, [kind]);
      expect(find.text('Heute · Snack'), findsOneWidget);

      await tapPlanen(tester);

      expect(named(app.planned.plans), [(kind.planName, kind.grams)]);
      expect(dayOf(app.planned.plans.single), _today);
      expect(app.planned.plans.single.mealType, MealType.snack);
      expect(app.diary.entries, isEmpty, reason: 'no diary entry');
      expect(stockBefore(app), stock, reason: 'nothing taken from the Vorrat');
      _expectClosed();
    });
  }

  searchTest('K53: all five kinds together: five plans on today, Snack; the '
      'Vorrat and the diary unchanged', (tester) async {
    final app = await openK53(tester);
    final stock = stockBefore(app);
    await collectKinds(tester, Kind.values);

    await tapPlanen(tester);

    expect(
      named(app.planned.plans),
      [for (final kind in Kind.values) (kind.planName, kind.grams)]
        ..sort((a, b) => a.$1.compareTo(b.$1)),
    );
    for (final plan in app.planned.plans) {
      expect(dayOf(plan), _today, reason: plan.name);
      expect(plan.mealType, MealType.snack, reason: plan.name);
    }
    expect(app.diary.entries, isEmpty);
    expect(stockBefore(app), stock);
    _expectClosed();
  });

  searchTest('K53: an own pack raised above what is left: "Ins Tagebuch" '
      'cannot be tapped, "Planen" can; the plan takes no stock', (
    tester,
  ) async {
    final app = await openK53(
      tester,
      vorrat: [vorratFood('Skyr', left: 100, initial: 500, serving: 150)],
    );
    final stock = stockBefore(app);
    await collectKinds(tester, [Kind.ownPack]);
    await setListAmount(tester, 'Skyr', 150);
    expect(find.text('Nur noch 100 g da'), findsOneWidget);
    expect(
      buttonEnabled(tester, find.textContaining('Ins Tagebuch')),
      isFalse,
      reason: 'S21',
    );

    await tapPlanen(tester);

    expect(named(app.planned.plans), [('Skyr', 150.0)]);
    expect(stockBefore(app), stock, reason: 'a plan takes no stock');
    _expectClosed();
  });

  searchTest('K53: an empty amount: "Planen" cannot be tapped', (tester) async {
    final app = await openK53(tester);
    await collectKinds(tester, [Kind.generic]);
    await tester.tap(find.bySemanticsLabel('Menge Apfel ändern'));
    await settle(tester);
    await typeInSheet(tester, '');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);

    expect(find.text('Planen'), findsOneWidget);
    await tester.tap(find.text('Planen'));
    await settle(tester);

    expect(app.planned.plans, isEmpty, reason: 'nothing planned');
    expect(find.bySemanticsLabel('Zurück zur Suche'), findsWidgets);
  });

  searchTest('K53: yesterday and "Abendessen" at the top: "Planen" plans for '
      'today, Abendessen; "Ins Tagebuch" still enters for yesterday', (
    tester,
  ) async {
    final app = await openK53(tester);
    await collectKinds(tester, [Kind.generic]);
    await pickMealInList(tester, MealType.dinner);
    await pickDayInList(tester, 22);
    expect(find.text('Planen'), findsOneWidget, reason: 'still "Planen"');
    expect(find.byKey(planArrowKey), findsOneWidget, reason: 'and its arrow');

    await tapPlanen(tester);

    expect(app.planned.plans, hasLength(1));
    expect(dayOf(app.planned.plans.single), _today, reason: 'today');
    expect(app.planned.plans.single.mealType, MealType.dinner);
    expect(app.diary.entries, isEmpty);
    _expectClosed();
  });

  searchTest('K53: "Ins Tagebuch" with yesterday at the top still enters for '
      'yesterday and plans nothing', (tester) async {
    final app = await openK53(tester);
    await collectKinds(tester, [Kind.generic]);
    await pickMealInList(tester, MealType.dinner);
    await pickDayInList(tester, 22);

    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries, hasLength(1));
    expect(dayOf(app.diary.entries.single), DateTime(2026, 12, 22));
    expect(app.planned.plans, isEmpty);
  });

  searchTest('K53: a later day at the top (Fr., 25. Dez. · Mittagessen): no '
      '"Planen", no arrow; "Einplanen" in the list and in the bar plans for '
      '2026-12-25, Mittagessen', (tester) async {
    final app = await openK53(tester);
    final stock = stockBefore(app);
    await collectKinds(tester, [Kind.generic, Kind.ownPack]);
    await pickMealInList(tester, MealType.lunch);
    await pickDayInList(tester, 25);

    expect(find.text('Planen'), findsNothing, reason: 'no "Planen" part');
    expect(find.byKey(planArrowKey), findsNothing, reason: 'no arrow');
    expect(find.textContaining('Einplanen'), findsOneWidget, reason: 'list');
    expect(find.textContaining('Ins Tagebuch'), findsNothing);
    await backToSearchFromList(tester);
    expect(find.textContaining('Einplanen'), findsOneWidget, reason: 'bar');
    expect(find.textContaining('Ins Tagebuch'), findsNothing);
    await openList(tester, 2);

    await tester.tap(find.textContaining('Einplanen'));
    await settle(tester);

    expect(named(app.planned.plans), [('Apfel', 90.0), ('Skyr', 150.0)]);
    for (final plan in app.planned.plans) {
      expect(dayOf(plan), DateTime(2026, 12, 25), reason: plan.name);
      expect(plan.mealType, MealType.lunch, reason: plan.name);
    }
    expect(app.diary.entries, isEmpty);
    expect(stockBefore(app), stock);
    _expectClosed();
  });

  searchTest('K53: "Einplanen" in the bar plans a later day as well', (
    tester,
  ) async {
    final app = await openK53(tester);
    await collectKinds(tester, [Kind.generic]);
    await pickDayInList(tester, 25);
    await backToSearchFromList(tester);

    await tester.tap(find.textContaining('Einplanen'));
    await settle(tester);

    expect(app.planned.plans, hasLength(1));
    expect(dayOf(app.planned.plans.single), DateTime(2026, 12, 25));
    expect(app.diary.entries, isEmpty);
  });

  searchTest('K53: no question follows a plan: no rest question, no '
      'shopping list question', (tester) async {
    await openK53(tester);
    await collectKinds(tester, [Kind.ownPack]);
    await tapPlanen(tester);
    expect(find.text('Nein'), findsNothing);
    expect(find.text('Nicht jetzt'), findsNothing);
    expect(find.textContaining('Einkaufsliste'), findsNothing);
  });
}
