import 'package:flutter/widgets.dart' show Key, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';

import '../../../helpers/food_snack_bar_test_utils.dart';
import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart';
import 'eat_dock_handles.dart';
import 'plan_days_support.dart';

// Source: K35, K37, K39 and K40 in lib/features/inventory/CRITERIA.md (#942).
void main() {
  const threeDays = [(2026, 12, 10), (2026, 12, 12), (2026, 12, 14)];

  Future<VorratAcceptance> planHafer(
    WidgetTester tester, {
    List<(int, int, int)> days = threeDays,
    bool confirm = true,
    List<dynamic> existing = const [],
    DateTime? now,
  }) async {
    final item = haferflocken();
    final app = await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: now ?? planToday,
      existingPlans: [
        for (final (index, (month, day)) in [
          for (final e in existing) e as (int, int),
        ].indexed)
          buildQuickCalorieEntry(
            id: 'seed-$index',
            userId: 'user-1',
            name: 'Seed',
            mealType: MealType.dinner,
            loggedAt: DateTime(2026, month, day, 19),
            now: now ?? planToday,
            kcal: 100,
          ),
      ],
    );
    await openEatPage(tester, grams: 60);
    await openDaysSheet(tester);
    await pickDays(tester, days);
    if (confirm) {
      await tester.tap(planConfirm);
      await settle(tester);
    }
    return app;
  }

  testWidgets('K35: Vorrat item 60 g: one plan of 60 g on each picked day', (
    tester,
  ) async {
    final app = await planHafer(tester);

    final plans = app.plans.plans;
    expect(plans, hasLength(3), reason: 'one plan per picked day, no more');
    for (final (_, month, day) in threeDays) {
      final onDay = plansOn(plans, month, day);
      expect(onDay, hasLength(1), reason: 'exactly one plan on $month/$day');
      expect(onDay.single.name, 'Haferflocken');
      expect(onDay.single.isWithoutMeal, isTrue, reason: 'diary GP3');
      expect(onDay.single.consumedAmount, 60);
      expect(onDay.single.totalKcal.round(), 217);
    }
    expect(plansOn(plans, 12, 11), isEmpty);
    expect(plansOn(plans, 12, 9), isEmpty);
  });

  testWidgets(
    'K35 (diary GP3): the meal at the top is for eating; the plans have none',
    (tester) async {
      final item = haferflocken();
      final app = await pumpVorrat(
        tester,
        items: [item],
        openItemId: item.id,
        now: planToday,
      );
      await openEatPage(tester, grams: 60);
      // The top control "Heute · Mittagessen": change the meal first.
      await tester.tap(find.byKey(const Key('eat_page_when_button')));
      await settle(tester);
      await tester.tap(find.text('Abendessen').last);
      await settle(tester);
      await openDaysSheet(tester);
      await pickDays(tester, threeDays);
      await tester.tap(planConfirm);
      await settle(tester);

      expect(app.plans.plans, hasLength(3));
      expect(app.plans.plans.every((plan) => plan.isWithoutMeal), isTrue);
    },
  );

  testWidgets('K39: a later day at the top: only the day, no "Planen", and '
      '"Einplanen" plans that one day without a meal', (tester) async {
    final item = haferflocken();
    final app = await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: planToday,
    );
    await openEatPage(tester, grams: 60);
    await tester.tap(find.byKey(EatWhenMenu.buttonKey));
    await settle(tester);
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await settle(tester);
    await tester.tap(find.text('15').last);
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);

    expect(planPart, findsNothing);
    expect(planArrow, findsNothing);
    expect(
      find.descendant(
        of: find.byKey(EatWhenMenu.buttonKey),
        matching: find.textContaining('Mittagessen', findRichText: true),
      ),
      findsNothing,
    );

    await tester.tap(find.textContaining('Einplanen', findRichText: true));
    await settle(tester);
    expect(app.plans.plans, hasLength(1));
    final plan = plansOn(app.plans.plans, 12, 15).single;
    expect(plan.isWithoutMeal, isTrue);
    expect(plan.consumedAmount, 60);
  });

  testWidgets('K35: cooked meal 1 Portion: one plan of 1 Portion per day', (
    tester,
  ) async {
    final meal = preparedMealTestData(
      name: 'Linsencurry',
      totalPortions: 4,
      remainingPortions: 4,
    );
    final app = await pumpVorrat(
      tester,
      items: [haferflocken()],
      openItemId: 'hafer-1',
      now: planToday,
      preparedMeals: [meal],
      openMealId: meal.id,
    );
    await openMealEatPage(tester);
    await openDaysSheet(tester);
    await pickDays(tester, threeDays);
    await tester.tap(planConfirm);
    await settle(tester);

    final plans = app.plans.plans;
    expect(plans, hasLength(3));
    for (final plan in plans) {
      expect(plan.name, 'Linsencurry');
      expect(plan.bundleConsumedPortions, 1);
      expect(plan.isWithoutMeal, isTrue);
    }
    expect({for (final plan in plans) plan.loggedAt.day}, {10, 12, 14});
  });

  testWidgets('K37: 2 portions on 3 days: 6 portions planned, 4 still left', (
    tester,
  ) async {
    final meal = preparedMealTestData(
      name: 'Linsencurry',
      totalPortions: 4,
      remainingPortions: 4,
    );
    final app = await pumpVorrat(
      tester,
      items: [haferflocken()],
      openItemId: 'hafer-1',
      now: planToday,
      preparedMeals: [meal],
      openMealId: meal.id,
    );
    await openMealEatPage(tester);
    await dockEnterNumber(tester, '2');
    await settle(tester);
    await openDaysSheet(tester);
    await pickDays(tester, threeDays);
    await tester.tap(planConfirm);
    await settle(tester);

    final plans = app.plans.plans;
    expect(plans, hasLength(3), reason: 'no block because 6 > 4');
    expect(plans.map((plan) => plan.bundleConsumedPortions), everyElement(2));
    expect(app.meals.meals.single.remainingPortions, 4);
  });

  testWidgets('K37: planning takes nothing from the Vorrat item', (
    tester,
  ) async {
    final app = await planHafer(tester);

    expect(app.plans.plans, hasLength(3));
    expect((await app.vorrat.readAll()).single.currentAmount, 500);
    expect(app.diary.entries, isEmpty);
  });

  testWidgets('K40: sheet and page close, one message, one undo', (
    tester,
  ) async {
    final app = await planHafer(tester);

    expect(planSheetTitle, findsNothing);
    expect(find.byKey(eatDockMainButtonKey), findsNothing);
    expectFoodSnackBar(
      tester,
      'Haferflocken für 3 Tage geplant',
      'Haferflocken',
    );
    expect(find.text('Rückgängig'), findsOneWidget);
    expect(app.plans.plans, hasLength(3));
  });

  testWidgets('K40: only today: "Haferflocken für heute geplant"', (
    tester,
  ) async {
    await planHafer(tester, days: const [(2026, 12, 12)], now: planToday12);

    expectFoodSnackBar(
      tester,
      'Haferflocken für heute geplant',
      'Haferflocken',
    );
    expect(find.text('Rückgängig'), findsOneWidget);
  });

  testWidgets('K40: only 2026-12-14: the message names that date', (
    tester,
  ) async {
    await planHafer(tester, days: const [(2026, 12, 14)], now: planToday12);

    // The date format is not fixed.
    final message = find.byWidgetPredicate((widget) {
      if (widget is! Text) return false;
      final text = widget.data ?? '';
      return text.startsWith('Haferflocken für ') &&
          text.endsWith(' geplant') &&
          text.contains('14') &&
          !text.contains('heute') &&
          !text.contains('Tage');
    }, description: 'message "Haferflocken für <date> geplant"');
    expect(message, findsOneWidget);
  });

  testWidgets('K40: two days: "Haferflocken für 2 Tage geplant"', (
    tester,
  ) async {
    await planHafer(
      tester,
      days: const [(2026, 12, 14), (2026, 12, 15)],
      now: planToday12,
    );

    expectFoodSnackBar(
      tester,
      'Haferflocken für 2 Tage geplant',
      'Haferflocken',
    );
  });

  testWidgets('K40: the undo removes the three plans, older plans stay', (
    tester,
  ) async {
    final app = await planHafer(tester, existing: const [(12, 12)]);
    expect(app.plans.plans, hasLength(4));

    await tester.tap(find.text('Rückgängig'));
    await settle(tester);

    expect(app.plans.plans.map((plan) => plan.id), ['seed-0']);
  });
}
