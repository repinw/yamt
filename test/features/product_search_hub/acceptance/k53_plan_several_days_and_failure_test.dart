// K53 (S80, round 3 of #940): several days through the arrow, the message
// with one undo, and a failure, a retry and no network.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import '../../../helpers/food_snack_bar_test_utils.dart';
import 'collect_scenario.dart';
import 'k53_support.dart';
import 'round3_harness.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

final List<OffProductSearchResult> _threeHits = [
  hit('Apfel', brand: 'Vergro', nutrition: fullLabel(58)),
  hit('Reis', brand: 'Uncle', nutrition: fullLabel(117)),
  hit('Brot', brand: 'Lieken', nutrition: fullLabel(207)),
];

Future<Round3App> _openThree(
  WidgetTester tester, {
  FlakyPlans? planned,
  bool offline = false,
}) async {
  final app = await openRound3(
    tester,
    essenSnack,
    hits: _threeHits,
    planned: planned,
    offline: offline,
  );
  await typeAndCollect(tester, 'Apfel', 'Vergro');
  await typeAndCollect(tester, 'Reis', 'Uncle');
  await typeAndCollect(tester, 'Brot', 'Lieken');
  await openList(tester, 3);
  return app;
}

/// The days (day of December) on which [name] has a plan.
List<int> _daysOf(Round3App app, String name) => [
  for (final plan in app.planned.plans)
    if (plan.name == name) plan.loggedAt.day,
]..sort();

/// Lets the message at the top go first, as a cook waits for it to leave.
Future<void> _letMessageGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 15));
  await tester.pump(const Duration(seconds: 1));
  expect(find.byType(AppSnackBarView), findsNothing, reason: 'message gone');
}

void main() {
  searchTest('K53: three days through the arrow: Apfel and Skyr get one plan '
      'on each, in Snack, with their amounts; the Vorrat and the diary '
      'unchanged', (tester) async {
    final app = await openK53(tester);
    final stock = stockBefore(app);
    await collectKinds(tester, [Kind.generic, Kind.ownPack]);

    await openDaysSheet(tester);
    expect(find.textContaining('Planen · 2 Lebensmittel'), findsOneWidget);
    expect(find.text('Tage wählen'), findsOneWidget, reason: 'none picked');
    await pickDaysAndConfirm(tester, [24, 26, 28]);

    expect(app.planned.plans, hasLength(6));
    for (final day in [24, 26, 28]) {
      final plans = [
        for (final p in app.planned.plans)
          if (p.loggedAt.day == day) p,
      ];
      expect(named(plans), [('Apfel', 90.0), ('Skyr', 150.0)], reason: '$day');
      for (final plan in plans) {
        expect(plan.mealType, MealType.snack, reason: '$day');
      }
    }
    expect(app.diary.entries, isEmpty);
    expect(stockBefore(app), stock, reason: 'a plan takes no stock');
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
    expect(find.text('Für welche Tage?'), findsNothing);
  });

  searchTest('K53: no day picked: "Tage wählen" cannot be tapped', (
    tester,
  ) async {
    final app = await openK53(tester);
    await collectKinds(tester, [Kind.generic, Kind.ownPack]);
    await openDaysSheet(tester);
    await tester.tap(find.byKey(planConfirmKey));
    await settle(tester);
    expect(app.planned.plans, isEmpty);
    expect(find.text('Für welche Tage?'), findsOneWidget, reason: 'still open');
  });

  searchTest('K53: the sheet closed without confirming: nothing planned, the '
      'list stays open with both foods', (tester) async {
    final app = await openK53(tester);
    await collectKinds(tester, [Kind.generic, Kind.ownPack]);
    await openDaysSheet(tester);
    await phoneBack(tester);

    expect(find.text('Für welche Tage?'), findsNothing);
    expect(app.planned.plans, isEmpty);
    expect(find.bySemanticsLabel('Zurück zur Suche'), findsWidgets);
    expect(find.text('Apfel'), findsOneWidget);
    expect(find.text('Skyr'), findsOneWidget);
  });

  // (foods collected, planned how, message, sheet kicker)
  final messages = <String, (int, bool, String, String?)>{
    'Apfel, today': (1, false, 'Apfel für heute geplant', null),
    'three foods, today': (3, false, '3 Lebensmittel für heute geplant', null),
    'three foods, 3 days': (
      3,
      true,
      '3 Lebensmittel für 3 Tage geplant',
      'Planen · 3 Lebensmittel',
    ),
    'Apfel, 3 days': (1, true, 'Apfel für 3 Tage geplant', 'Planen · Apfel'),
  };
  for (final entry in messages.entries) {
    searchTest('K53: the message after planning ${entry.key}', (tester) async {
      final (count, severalDays, message, kicker) = entry.value;
      await openRound3(tester, essenSnack, hits: _threeHits);
      await typeAndCollect(tester, 'Apfel', 'Vergro');
      if (count == 3) {
        await typeAndCollect(tester, 'Reis', 'Uncle');
        await typeAndCollect(tester, 'Brot', 'Lieken');
      }
      await openList(tester, count);
      if (severalDays) {
        await openDaysSheet(tester);
        expect(find.textContaining(kicker!), findsOneWidget, reason: 'sheet');
        await pickDaysAndConfirm(tester, [24, 26, 28]);
      } else {
        await tapPlanen(tester);
      }
      expect(find.text(message), findsOneWidget, reason: 'the message');
      if (count == 1) {
        expectFoodSnackBar(tester, message, 'Apfel');
      } else {
        expect(
          find.descendant(
            of: find.byType(AppSnackBarCard),
            matching: find.byIcon(Icons.check_rounded),
          ),
          findsOneWidget,
          reason: 'several foods keep the check mark',
        );
      }
      if (severalDays) {
        expect(find.text('Rückgängig'), findsOneWidget, reason: 'one undo');
      }
    });
  }

  searchTest('K53: "Rückgängig" after three days removes all plans of this '
      'action', (tester) async {
    final app = await _openThree(tester);
    await openDaysSheet(tester);
    await pickDaysAndConfirm(tester, [24, 26, 28]);
    expect(app.planned.plans, hasLength(9));

    // The message rises from the edge of the screen first.
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Rückgängig'));
    await settle(tester);

    expect(app.planned.plans, isEmpty);
  });

  searchTest('K53: planning fails after the first: a message, the list with '
      'the others, and "Planen" again plans them, the first not twice', (
    tester,
  ) async {
    final app = await _openThree(tester, planned: FlakyPlans(failAt: 2));

    await tapPlanen(tester);

    expect(find.byType(AppSnackBarView), findsOneWidget, reason: 'a message');
    expect(find.textContaining('StateError'), findsNothing, reason: 'raw text');
    expect(find.bySemanticsLabel('Zurück zur Suche'), findsWidgets);
    expect(find.byKey(searchFieldKey), findsNothing);
    final planned = {for (final plan in app.planned.plans) plan.name};
    expect(planned, isNotEmpty);
    expect(planned.length, lessThan(3));
    for (final name in ['Apfel', 'Reis', 'Brot']) {
      expect(
        find.text(name),
        planned.contains(name) ? findsNothing : findsOneWidget,
        reason: '$name: in the list only when it is not planned',
      );
    }

    await _letMessageGo(tester);
    await tapPlanen(tester);

    expect(app.planned.plans.map((p) => p.name).toList()..sort(), [
      'Apfel',
      'Brot',
      'Reis',
    ], reason: 'each food once');
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  });

  searchTest('K53: planning three days fails halfway: the list keeps every '
      'food not planned on all days; a retry plans only what is missing', (
    tester,
  ) async {
    final app = await openK53(tester, planned: FlakyPlans(failAt: 5));
    await collectKinds(tester, [Kind.generic, Kind.ownPack]);
    await openDaysSheet(tester);
    await pickDaysAndConfirm(tester, [24, 26, 28]);

    expect(find.byType(AppSnackBarView), findsOneWidget, reason: 'a message');
    expect(find.bySemanticsLabel('Zurück zur Suche'), findsWidgets);
    for (final name in ['Apfel', 'Skyr']) {
      final done = _daysOf(app, name).length == 3;
      expect(
        find.text(name),
        done ? findsNothing : findsOneWidget,
        reason: '$name: in the list only when not planned on all three days',
      );
    }

    await _letMessageGo(tester);
    await openDaysSheet(tester);
    await pickDaysAndConfirm(tester, [24, 26, 28]);

    for (final name in ['Apfel', 'Skyr']) {
      expect(_daysOf(app, name), [24, 26, 28], reason: '$name: each day once');
    }
    expect(app.planned.plans, hasLength(6));
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  });

  searchTest('K53: no network: three plans stand in the app and the search '
      'closes', (tester) async {
    final app = await _openThree(tester, offline: true);

    await tapPlanen(tester);

    expect(app.planned.plans.map((p) => p.name).toList()..sort(), [
      'Apfel',
      'Brot',
      'Reis',
    ]);
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
    expect(
      find.byIcon(Icons.priority_high_rounded),
      findsNothing,
      reason: 'no error message',
    );
  });

  searchTest('K31/K53: while "Planen" plans, back does nothing and asks '
      'nothing', (tester) async {
    final plans = SlowPlans();
    final app = await _openThree(tester, planned: plans);

    await tester.tap(find.text('Planen'));
    await tester.pump(const Duration(milliseconds: 100));
    await phoneBack(tester);
    await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
    await settle(tester);

    expect(find.text('Gesammeltes verwerfen?'), findsNothing);
    expect(find.byKey(searchFieldKey), findsNothing, reason: 'list stays');
    expect(find.bySemanticsLabel('Zurück zur Suche'), findsWidgets);

    plans.release.complete();
    await settle(tester);
    expect(app.planned.plans, hasLength(3));
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  });
}
