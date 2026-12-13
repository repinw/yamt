import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';

import 'acceptance_harness.dart';
import 'plan_days_support.dart';

// Source: K19 and K21 in lib/features/inventory/CRITERIA.md (#942). Today is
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

  testWidgets('K19: the grid has no way to page to later weeks', (
    tester,
  ) async {
    await openSheet(tester);

    final inSheet = find.byType(BottomSheet);
    for (final icon in [
      Icons.chevron_right,
      Icons.chevron_left,
      Icons.navigate_next,
      Icons.navigate_before,
      Icons.arrow_forward_ios,
      Icons.arrow_back_ios,
    ]) {
      expect(
        find.descendant(of: inSheet, matching: find.byIcon(icon)),
        findsNothing,
      );
    }
  });

  const rows = <(int, String)>[
    (1, '1 Tag planen'),
    (3, '3 Tage planen'),
    (15, '15 Tage planen'),
  ];
  for (final (count, label) in rows) {
    testWidgets('K21: $count day(s) picked: "$label", no kcal', (tester) async {
      await openSheet(tester);
      // Today, +1 ... +14 are 15 days that can be picked.
      await pickDays(tester, [
        for (var i = 0; i < count; i++) (2026, 12, 9 + i),
      ]);

      expect(
        find.descendant(of: planConfirm, matching: find.text(label)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: planConfirm, matching: find.textContaining('kcal')),
        findsNothing,
        reason: 'no kcal in the button, neither per day nor in total',
      );
      expect(
        tester.widget<ButtonStyleButton>(planConfirm).onPressed,
        isNotNull,
      );
    });
  }

  testWidgets(
    'K21: no day picked: "Tage wählen", the button cannot be tapped',
    (tester) async {
      await openSheet(tester);

      expect(tester.widget<ButtonStyleButton>(planConfirm).onPressed, isNull);
      expect(
        find.descendant(of: planConfirm, matching: find.text('Tage wählen')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: planConfirm, matching: find.text('Planen')),
        findsNothing,
      );
      expect(
        find.descendant(of: planConfirm, matching: find.textContaining('kcal')),
        findsNothing,
      );
    },
  );
}
