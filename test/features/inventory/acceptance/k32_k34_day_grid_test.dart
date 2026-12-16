import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';

import 'acceptance_harness.dart';
import 'plan_days_support.dart';

// Source: K32 and K34 in lib/features/inventory/CRITERIA.md (#942). Today is
// Wednesday 2026-12-09 unless a test says otherwise; the grid shows today and
// the next 13 days in two rows of 7.
void main() {
  Future<VorratAcceptance> openSheet(
    WidgetTester tester, {
    List<(int, int, int)> planned = const [],
    DateTime? today,
  }) async {
    final now = today ?? planToday;
    final item = haferflocken();
    final app = await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: now,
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

  /// The cells of the 14 days from [start] on, as year-month-day.
  List<(int, int, int)> fourteenDays(DateTime start) => [
    for (var i = 0; i < 14; i++)
      (
        DateTime(start.year, start.month, start.day + i).year,
        DateTime(start.year, start.month, start.day + i).month,
        DateTime(start.year, start.month, start.day + i).day,
      ),
  ];

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

  const weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  // today, label row, [row 1 days], [row 2 days], not shown (month, day) x2.
  final tables = <(DateTime, List<int>, List<int>, List<(int, int)>)>[
    (
      DateTime(2026, 12, 14, 12),
      [14, 15, 16, 17, 18, 19, 20],
      [21, 22, 23, 24, 25, 26, 27],
      [(12, 13), (12, 28)],
    ),
    (
      DateTime(2026, 12, 15, 12),
      [15, 16, 17, 18, 19, 20, 21],
      [22, 23, 24, 25, 26, 27, 28],
      [(12, 14), (12, 29)],
    ),
    (
      DateTime(2026, 12, 9, 12),
      [9, 10, 11, 12, 13, 14, 15],
      [16, 17, 18, 19, 20, 21, 22],
      [(12, 7), (12, 23)],
    ),
  ];
  for (final (today, row1, row2, hidden) in tables) {
    testWidgets('K32: today ${today.month}/${today.day}: labels start with '
        'today, two full rows, first and last day', (tester) async {
      await openSheet(tester, today: today);

      // Weekday labels: start with today's weekday, in order, left to right.
      final order = [
        for (var i = 0; i < 7; i++) weekdays[(today.weekday - 1 + i) % 7],
      ];
      final labelX = [
        for (final label in order) tester.getCenter(inSheet(label).first).dx,
      ];
      for (final label in order) {
        expect(inSheet(label), findsWidgets, reason: 'label $label');
      }
      expect(labelX, orderedEquals([...labelX]..sort()));

      Offset center(int day) => tester.getCenter(dayCell(2026, 12, day));
      for (final day in [...row1, ...row2]) {
        expect(dayCell(2026, 12, day), findsOneWidget, reason: 'day $day');
      }
      for (final (month, day) in hidden) {
        expect(dayCell(2026, month, day), findsNothing, reason: 'day $day');
      }
      final firstRowY = center(row1.first).dy;
      final secondRowY = center(row2.first).dy;
      expect(secondRowY, greaterThan(firstRowY));
      for (final day in row1) {
        expect(center(day).dy, closeTo(firstRowY, 1));
      }
      for (final day in row2) {
        expect(center(day).dy, closeTo(secondRowY, 1));
      }
      for (var i = 1; i < 7; i++) {
        expect(center(row1[i]).dx, greaterThan(center(row1[i - 1]).dx));
        expect(center(row2[i]).dx, closeTo(center(row1[i]).dx, 1));
      }
      // Today's weekday label sits above the first cell.
      expect(
        tester.getCenter(inSheet(order.first).first).dx,
        closeTo(center(row1.first).dx, 2),
      );
    });
  }

  testWidgets('K32: no past day is shown: Monday 2026-12-07 is not in the '
      'grid', (tester) async {
    await openSheet(tester);

    expect(dayCell(2026, 12, 7), findsNothing);
    expect(dayCell(2026, 12, 8), findsNothing);
  });

  testWidgets('K32: every one of the 14 days can be picked', (tester) async {
    await openSheet(tester);

    await pickDays(tester, fourteenDays(DateTime(2026, 12, 9)));

    expect(
      find.descendant(of: planConfirm, matching: find.text('14 Tage planen')),
      findsOneWidget,
    );
  });

  testWidgets('K32: today + 14 (2026-12-23) is not in the grid', (
    tester,
  ) async {
    await openSheet(tester);

    expect(dayCell(2026, 12, 22), findsOneWidget);
    expect(dayCell(2026, 12, 23), findsNothing);
  });

  testWidgets('K32: tapping a picked day again drops it', (tester) async {
    await openSheet(tester);

    await pickDays(tester, [(2026, 12, 10), (2026, 12, 12)]);
    await pickDays(tester, [(2026, 12, 10)]);

    expect(
      find.descendant(of: planConfirm, matching: find.textContaining('1 Tag')),
      findsOneWidget,
    );
  });

  testWidgets('K32: no day is picked when the sheet opens', (tester) async {
    await openSheet(tester);

    expect(tester.widget<ButtonStyleButton>(planConfirm).onPressed, isNull);
  });

  testWidgets('K32: the grid has no way to page to later weeks', (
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
    (14, '14 Tage planen'),
  ];
  for (final (count, label) in rows) {
    testWidgets('K34: $count day(s) picked: "$label", no kcal', (tester) async {
      await openSheet(tester);
      // Today, +1 ... +13 are the 14 days that can be picked.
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
    'K34: no day picked: "Tage wählen", the button cannot be tapped',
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
