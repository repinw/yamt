// The example month of KA1 to KA12 of lib/features/diary/CRITERIA.md: today
// is Monday, 14 December 2026, and the goal of 2.000 kcal counts since
// Friday, 27 November.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_headline.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_month_cell.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';

import 'acceptance_harness.dart';

/// The day [day] of December 2026.
DateTime december(int day) => DateTime(2026, 12, day);

/// The days [days] of December 2026.
Set<DateTime> decembers(Iterable<int> days) => {
  for (final day in days) december(day),
};

/// The account of the example. Six logged days hit the goal, four do not; 10
/// December has no entries.
DiaryAcceptanceHarness calendarAccount({
  Map<DateTime, double>? eaten,
  Set<DateTime>? pauseDays,
  Set<DateTime>? trainingDays,
  Map<DateTime, double>? planned,
  GoalChange? goalChange,
  DateTime? goalStart,
}) => DiaryAcceptanceHarness(
  now: morningOf(december(14)),
  goalStart: goalStart ?? DateTime(2026, 11, 27),
  goalKcal: 2000,
  // The session adds nothing, so a training day keeps the example's goal.
  trainingSessionKcal: 0.0001,
  eaten:
      eaten ??
      {
        for (final day in decembers([1, 2, 4, 6, 7, 11])) day: 2000,
        for (final day in decembers([3, 5, 8, 9])) day: 2600,
        for (final day in decembers([12, 13, 14])) day: 2000,
      },
  pauseDays: pauseDays ?? decembers([12, 13, 17]),
  trainingDays: trainingDays ?? decembers([2, 4, 7, 9, 11, 14, 16, 18]),
  planned:
      planned ??
      {
        for (final day in decembers([10, 15, 16])) day: 500,
      },
  goalChange: goalChange,
);

/// Opens the calendar from the date at the top of the diary.
Future<void> openCalendar(WidgetTester tester) async {
  await tester.tap(find.byKey(DiaryDayNavigatorKeys.label));
  await settle(tester);
}

/// The large line of the calendar.
String leadText(WidgetTester tester) =>
    textUnder(tester, find.byKey(DiaryCalendarHeadlineKeys.lead));

/// The days of December that show the piece with the key that [keyOf] gives.
Set<DateTime> decembersWith(ValueKey<String> Function(DateTime day) keyOf) => {
  for (var day = 1; day <= 31; day += 1)
    if (find.byKey(keyOf(december(day))).evaluate().isNotEmpty) december(day),
};

/// The icon under the number of [day], or null without one.
IconData? signOf(WidgetTester tester, DateTime day) {
  final sign = find.byKey(DiaryCalendarMonthCellKeys.sign(day));
  return sign.evaluate().isEmpty ? null : tester.widget<Icon>(sign).icon;
}
