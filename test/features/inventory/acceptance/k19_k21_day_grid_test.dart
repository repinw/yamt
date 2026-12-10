import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';

import 'acceptance_harness.dart';
import 'plan_days_support.dart';

// Source: K19-K21 in lib/features/inventory/CRITERIA.md (#942). Today is
// Wednesday 2026-12-09.
void main() {
  Future<VorratAcceptance> openSheet(
    WidgetTester tester, {
    List<(int, int, int)> planned = const [],
  }) async {
    final item = haferflocken();
    final app = await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: planToday,
      existingPlans: [
        for (final (index, (year, month, day)) in planned.indexed)
          buildQuickCalorieEntry(
            id: 'seed-$index',
            userId: 'user-1',
            name: 'Seed',
            mealType: MealType.dinner,
            loggedAt: DateTime(year, month, day, 19),
            now: planToday,
            kcal: 100,
          ),
      ],
    );
    await openEatPage(tester, grams: 60);
    await openDaysSheet(tester);
    return app;
  }

  testWidgets('K19: Monday of this week is shown but cannot be picked', (
    tester,
  ) async {
    await openSheet(tester);

    expect(dayCell(2026, 12, 7), findsOneWidget);
    await tester.ensureVisible(dayCell(2026, 12, 7));
    await tester.tap(dayCell(2026, 12, 7), warnIfMissed: false);
    await settle(tester);
    // No day picked: the button cannot be tapped.
    expect(tester.widget<ButtonStyleButton>(planConfirm).onPressed, isNull);
  });

  testWidgets('K19: today, tomorrow and today + 14 can be picked', (
    tester,
  ) async {
    await openSheet(tester);

    await pickDays(tester, [(2026, 12, 9), (2026, 12, 10), (2026, 12, 23)]);

    expect(
      find.descendant(of: planConfirm, matching: find.textContaining('3 Tage')),
      findsOneWidget,
    );
  });

  testWidgets('K19: today + 15 (2026-12-24) is not in the grid', (
    tester,
  ) async {
    await openSheet(tester);

    expect(dayCell(2026, 12, 23), findsOneWidget);
    expect(dayCell(2026, 12, 24), findsNothing);
  });

  testWidgets('K19: tapping a picked day again drops it', (tester) async {
    await openSheet(tester);

    await pickDays(tester, [(2026, 12, 10), (2026, 12, 12)]);
    await pickDays(tester, [(2026, 12, 10)]);

    expect(
      find.descendant(of: planConfirm, matching: find.textContaining('1 Tag')),
      findsOneWidget,
    );
  });

  testWidgets('K19: no day is picked when the sheet opens', (tester) async {
    await openSheet(tester);

    expect(tester.widget<ButtonStyleButton>(planConfirm).onPressed, isNull);
  });

  testWidgets('K20: a day with a plan shows a dot, a day without none', (
    tester,
  ) async {
    await openSheet(tester, planned: [(2026, 12, 12)]);

    expect(dayDot(2026, 12, 12), findsOneWidget);
    expect(dayDot(2026, 12, 11), findsNothing);
    expect(dayDot(2026, 12, 13), findsNothing);
  });

  testWidgets('K20: a day planned through this sheet shows a dot at once', (
    tester,
  ) async {
    await openSheet(tester);
    await pickDays(tester, [(2026, 12, 12)]);
    await tester.tap(planConfirm);
    await settle(tester);

    // The eat page of the same food, a moment later.
    await openEatPage(tester, grams: 60);
    await openDaysSheet(tester);

    expect(dayDot(2026, 12, 12), findsOneWidget);
  });

  const kcalRows = <(int, String, String)>[
    (1, '1 Tag planen', '217'),
    (3, '3 Tage planen', '651'),
    (15, '15 Tage planen', '3255'),
  ];
  for (final (count, label, kcal) in kcalRows) {
    testWidgets('K21: $count day(s) picked: "$label", $kcal kcal', (
      tester,
    ) async {
      await openSheet(tester);
      // Today, +1 ... +14 are 15 days that can be picked.
      await pickDays(tester, [
        for (var i = 0; i < count; i++) (2026, 12, 9 + i),
      ]);

      expect(
        find.descendant(of: planConfirm, matching: find.textContaining(label)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: planConfirm, matching: find.textContaining(kcal)),
        findsOneWidget,
      );
      expect(
        tester.widget<ButtonStyleButton>(planConfirm).onPressed,
        isNotNull,
      );
    });
  }

  testWidgets('K21: no day picked: no count, the button cannot be tapped', (
    tester,
  ) async {
    await openSheet(tester);

    // The text of this row is not fixed.
    expect(tester.widget<ButtonStyleButton>(planConfirm).onPressed, isNull);
    expect(
      find.descendant(of: planConfirm, matching: find.textContaining('Tag')),
      findsNothing,
    );
    expect(
      find.descendant(of: planConfirm, matching: find.textContaining('kcal')),
      findsNothing,
    );
  });
}
