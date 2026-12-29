// KA1 to KA9 of lib/features/diary/CRITERIA.md: what the calendar shows and
// how it opens a day.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/holo_foil_colors.dart';
import 'package:yamt/core/widgets/app_dashed_frame_painter.dart';
import 'package:yamt/core/widgets/holo_foil_card.dart';
import 'package:yamt/core/widgets/holo_foil_painter.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_headline.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_legend.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_month_cell.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_month_grid.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_overview_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';

import 'acceptance_harness.dart';
import 'calendar_harness.dart';

/// Whether the budget card of the open day wears the gold foil.
bool _cardIsGold(WidgetTester tester) {
  final card = find.byKey(DiaryBudgetCardKeys.card);
  final foil = [
    ...find.ancestor(of: card, matching: find.byType(HoloFoilCard)).evaluate(),
    ...find
        .descendant(of: card, matching: find.byType(HoloFoilCard))
        .evaluate(),
  ];
  return (foil.first.widget as HoloFoilCard).enabled;
}

bool _isGold(DateTime day) =>
    find.byKey(DiaryCalendarMonthCellKeys.gold(day)).evaluate().isNotEmpty;

Future<void> _tapDay(WidgetTester tester, DateTime day) async {
  await tester.tap(find.byKey(DiaryCalendarMonthCellKeys.day(day)));
  await settle(tester);
}

/// Opens [day] from the calendar and compares its card with the calendar.
Future<void> _expectBothGold(
  WidgetTester tester,
  DateTime day, {
  required bool gold,
}) async {
  await openCalendar(tester);
  expect(_isGold(day), gold, reason: 'calendar on $day');
  await _tapDay(tester, day);
  expect(_cardIsGold(tester), gold, reason: 'card on $day');
}

Finder _section(DateTime monday) =>
    find.byKey(DiaryCalendarMonthGrid.sectionKey(monday));

Color _ringColor(WidgetTester tester, DateTime day) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byKey(DiaryCalendarMonthCellKeys.plan(day)),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as AppDashedFramePainter).color;
}

void main() {
  group('KA1', () {
    for (final (eaten, gold) in [
      (1900.0, true),
      (2100.0, true),
      (1899.0, false),
      (2101.0, false),
    ]) {
      testWidgets('KA1: budget 2.000, $eaten eaten: card and calendar are '
          '${gold ? '' : 'not '}gold', (tester) async {
        final day = december(9);
        await calendarAccount(
          eaten: {day: eaten},
          trainingDays: const {},
        ).pumpDiary(tester);

        await _expectBothGold(tester, day, gold: gold);
      });
    }

    for (final (eaten, mode, gold) in [
      (2310.0, WeekBalanceMode.carryover, true),
      (2310.0, WeekBalanceMode.show, true),
      (2350.0, WeekBalanceMode.carryover, true),
      (2350.0, WeekBalanceMode.show, false),
    ]) {
      testWidgets('KA1: "${mode.label}", Thursday with $eaten eaten: '
          '${gold ? '' : 'not '}gold', (tester) async {
        await DiaryAcceptanceHarness(
          now: morningOf(runDay(4)),
          eaten: {
            runDay(0): 1800,
            runDay(1): 2200,
            runDay(2): 2200,
            runDay(3): eaten,
          },
        ).pumpDiary(tester);
        if (mode != WeekBalanceMode.show) {
          await chooseModeInDiary(tester, mode);
        }

        await _expectBothGold(tester, runDay(3), gold: gold);
      });
    }

    testWidgets('KA1: a training day counts against its higher goal', (
      tester,
    ) async {
      // 250 kcal for the session: 2.250 is the budget of 9 December.
      await DiaryAcceptanceHarness(
        now: morningOf(december(14)),
        // No section is over yet, so no Rückblick opens over a past day.
        goalStart: december(8),
        goalKcal: 2000,
        eaten: {december(8): 2250, december(9): 2250},
        trainingDays: {december(9)},
      ).pumpDiary(tester);

      await _expectBothGold(tester, december(8), gold: false);
      await _expectBothGold(tester, december(9), gold: true);
    });

    testWidgets('KA1: a plan of a past day that was not eaten does not '
        'count', (tester) async {
      final day = december(9);
      await calendarAccount(
        eaten: {day: 1500},
        planned: {day: 500},
      ).pumpDiary(tester);

      await _expectBothGold(tester, day, gold: false);
    });
  });

  group('KA2', () {
    testWidgets('KA2: "6 von 10 Tagen" "im Ziel"; today is not gold', (
      tester,
    ) async {
      await calendarAccount().pumpDiary(tester);
      await openCalendar(tester);

      expect(leadText(tester), '6 von 10 Tagen');
      expect(find.text('im Ziel'), findsOneWidget);
      expect(
        decembersWith(DiaryCalendarMonthCellKeys.gold),
        decembers([1, 2, 4, 6, 7, 11]),
      );
    });

    testWidgets('KA2: one day reads "1 von 1 Tag"', (tester) async {
      await calendarAccount(eaten: {december(9): 2000}).pumpDiary(tester);
      await openCalendar(tester);

      expect(leadText(tester), '1 von 1 Tag');
    });

    testWidgets('KA2: the line follows the shown month', (tester) async {
      await calendarAccount(
        eaten: {
          DateTime(2026, 11, 28): 2000,
          DateTime(2026, 11, 29): 2600,
          december(9): 2000,
        },
      ).pumpDiary(tester);
      await openCalendar(tester);

      await tester.tap(find.byKey(DiaryCalendarOverviewKeys.previousMonth));
      await settle(tester);
      expect(leadText(tester), '1 von 2 Tagen');

      await tester.drag(
        find.byKey(DiaryCalendarOverviewKeys.pageView),
        const Offset(-450, 0),
      );
      await settle(tester);
      expect(leadText(tester), '1 von 1 Tag');
    });

    testWidgets('KA2: without a counted day "Noch kein Tag gezählt"', (
      tester,
    ) async {
      await calendarAccount(eaten: const {}).pumpDiary(tester);
      await openCalendar(tester);

      expect(leadText(tester), 'Noch kein Tag gezählt');
    });

    testWidgets('KA2: days before the goal counts do not count', (
      tester,
    ) async {
      await calendarAccount(
        goalStart: december(9),
        eaten: {
          for (final day in decembers([7, 8, 9, 10])) day: 2000,
        },
      ).pumpDiary(tester);
      await openCalendar(tester);

      expect(leadText(tester), '2 von 2 Tagen');
      expect(
        decembersWith(DiaryCalendarMonthCellKeys.gold),
        decembers([9, 10]),
      );
    });

    testWidgets('KA2: days while a new goal waits for its start do not '
        'count', (tester) async {
      await calendarAccount(
        eaten: {
          for (final day in decembers([7, 8, 9])) day: 2000,
          december(11): 2600,
        },
        goalChange: GoalChange(
          setOn: december(8),
          countsFrom: december(11),
          kcal: 2600,
        ),
      ).pumpDiary(tester);
      await openCalendar(tester);

      expect(leadText(tester), '2 von 2 Tagen');
      expect(
        decembersWith(DiaryCalendarMonthCellKeys.gold),
        decembers([7, 11]),
      );
    });

    testWidgets('KA2: food logged on a past day counts', (tester) async {
      final account = calendarAccount();
      await account.pumpDiary(tester);
      await account.eat(tester, december(10), 2000);
      await openCalendar(tester);

      expect(leadText(tester), '7 von 11 Tagen');
      expect(_isGold(december(10)), isTrue);
    });
  });

  for (final (name, theme, isDark) in [
    ('light', AppTheme.light(), false),
    ('dark', AppTheme.dark(), true),
  ]) {
    testWidgets('KA3: the gold of the foil with a dark number, $name', (
      tester,
    ) async {
      await calendarAccount().pumpDiary(tester, theme: theme);
      await openCalendar(tester);

      final disc = tester.widget<CustomPaint>(
        find.byKey(DiaryCalendarMonthCellKeys.gold(december(11))),
      );
      expect((disc.painter! as HoloFoilDiscPainter).isDark, isDark);
      final number = tester.widget<Text>(
        find.byKey(DiaryCalendarMonthCellKeys.number(december(11))),
      );
      expect(number.style!.color, HoloFoilColors.onDisc);
    });
  }

  testWidgets('KA3: a day over or under its budget has no sign', (
    tester,
  ) async {
    await calendarAccount(
      eaten: {december(3): 2600, december(5): 900},
      planned: const {},
    ).pumpDiary(tester);
    await openCalendar(tester);

    for (final day in [december(3), december(5)]) {
      // The day without the paint of its own tap surface.
      final face = find.descendant(
        of: find.byKey(DiaryCalendarMonthCellKeys.day(day)),
        matching: find.byType(Stack),
      );
      Finder inCell(Type type) =>
          find.descendant(of: face, matching: find.byType(type));
      expect(inCell(Text), findsOneWidget, reason: '$day');
      expect(inCell(Icon), findsNothing, reason: '$day');
      expect(inCell(CustomPaint), findsNothing, reason: '$day');
      expect(_isGold(day), isFalse, reason: '$day');
    }
  });

  testWidgets('KA4: without a training day "0 Trainingstage"', (tester) async {
    await calendarAccount(trainingDays: const {}).pumpDiary(tester);
    await openCalendar(tester);

    expect(
      textUnder(tester, find.byKey(DiaryCalendarHeadlineKeys.training)),
      '0 Trainingstage',
    );
  });

  testWidgets('KA4: a dumbbell under past training days and today, '
      '"6 Trainingstage"', (tester) async {
    await calendarAccount().pumpDiary(tester);
    await openCalendar(tester);

    expect({
      for (var day = 1; day <= 31; day += 1)
        if (signOf(tester, december(day)) == Icons.fitness_center_rounded)
          december(day),
    }, decembers([2, 4, 7, 9, 11, 14]));
    expect(
      textUnder(tester, find.byKey(DiaryCalendarHeadlineKeys.training)),
      '6 Trainingstage',
    );
  });

  testWidgets('KA5: a pause sign under past pause days; pause wins over '
      'training', (tester) async {
    await calendarAccount(trainingDays: decembers([2, 13])).pumpDiary(tester);
    await openCalendar(tester);

    expect({
      for (var day = 1; day <= 31; day += 1)
        if (signOf(tester, december(day)) == Icons.pause_rounded) december(day),
    }, decembers([12, 13]));
    expect(
      textUnder(tester, find.byKey(DiaryCalendarHeadlineKeys.training)),
      '1 Trainingstag',
    );
  });

  testWidgets('KA4, KA5: the signs under the days are as large as those '
      'beside the words', (tester) async {
    await calendarAccount().pumpDiary(tester);
    await openCalendar(tester);

    for (final (icon, day, words) in [
      (Icons.fitness_center_rounded, december(11), DiaryCalendarHeadline),
      (Icons.pause_rounded, december(12), DiaryCalendarLegend),
    ]) {
      final besideWords = find.descendant(
        of: find.byType(words),
        matching: find.byIcon(icon),
      );
      expect(
        tester.getSize(find.byKey(DiaryCalendarMonthCellKeys.sign(day))),
        tester.getSize(besideWords),
        reason: '$icon',
      );
    }
  });

  testWidgets('KA6: all numbers of a week stand at the same height', (
    tester,
  ) async {
    await calendarAccount().pumpDiary(tester);
    await openCalendar(tester);

    for (final monday in [7, 14, 21]) {
      expect(
        {
          for (var day = monday; day < monday + 7; day += 1)
            tester
                .getCenter(
                  find.byKey(DiaryCalendarMonthCellKeys.number(december(day))),
                )
                .dy,
        },
        hasLength(1),
        reason: 'week of $monday December',
      );
    }
  });

  group('KA7', () {
    testWidgets('KA7: a surface behind 11 to 13 and 14 to 17 December, '
        '"Abschnitt bis Do, 17. Dez."', (tester) async {
      await calendarAccount().pumpDiary(tester);
      await openCalendar(tester);

      Rect cell(int day) => tester.getRect(
        find.byKey(DiaryCalendarMonthCellKeys.day(december(day))),
      );
      final first = tester.getRect(_section(december(7)));
      expect(first.left, moreOrLessEquals(cell(11).left, epsilon: 0.5));
      expect(first.right, moreOrLessEquals(cell(13).right, epsilon: 0.5));
      final second = tester.getRect(_section(december(14)));
      expect(second.left, moreOrLessEquals(cell(14).left, epsilon: 0.5));
      expect(second.right, moreOrLessEquals(cell(17).right, epsilon: 0.5));
      expect(_section(december(21)), findsNothing);
      expect(
        textUnder(tester, find.byKey(DiaryCalendarLegend.sectionKey)),
        'Abschnitt bis Do, 17. Dez.',
      );
    });

    testWidgets('KA7: a month without the section shows no line, and the '
        'days stay in place', (tester) async {
      await calendarAccount().pumpDiary(tester);
      await openCalendar(tester);
      final top = tester.getTopLeft(
        find.byKey(DiaryCalendarOverviewKeys.pageView),
      );

      await tester.tap(find.byKey(DiaryCalendarOverviewKeys.previousMonth));
      await settle(tester);

      expect(find.byKey(DiaryCalendarLegend.sectionKey), findsNothing);
      expect(_section(DateTime(2026, 11, 23)), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(DiaryCalendarOverviewKeys.pageView)),
        top,
      );
    });

    testWidgets('KA7: no section while a new goal waits for its start', (
      tester,
    ) async {
      await calendarAccount(
        goalChange: GoalChange(
          setOn: december(14),
          countsFrom: december(16),
          kcal: 2200,
        ),
      ).pumpDiary(tester);
      await openCalendar(tester);

      expect(find.byKey(DiaryCalendarLegend.sectionKey), findsNothing);
      expect(_section(december(14)), findsNothing);
    });
  });

  testWidgets('KA8: dashed rings: plan colour ahead, red for a missed plan; '
      'the legend names them', (tester) async {
    await calendarAccount().pumpDiary(tester);
    await openCalendar(tester);

    expect(
      decembersWith(DiaryCalendarMonthCellKeys.plan),
      decembers([10, 15, 16]),
    );
    final context = tester.element(
      find.byKey(DiaryCalendarOverviewKeys.pageView),
    );
    final plan = FoodLabelColors.of(context).plan;
    expect(_ringColor(tester, december(15)), plan);
    expect(_ringColor(tester, december(16)), plan);
    expect(
      _ringColor(tester, december(10)),
      Theme.of(context).colorScheme.error,
    );
    expect(find.text('geplant'), findsOneWidget);
    expect(find.text('Plan offen'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);

    final legend = tester.getTopLeft(find.text('geplant'));
    for (final key in [
      DiaryCalendarOverviewKeys.previousMonth,
      DiaryCalendarOverviewKeys.nextMonth,
      DiaryCalendarOverviewKeys.nextMonth,
    ]) {
      await tester.tap(find.byKey(key));
      await settle(tester);
      expect(tester.getTopLeft(find.text('geplant')), legend);
    }
  });

  group('KA9', () {
    testWidgets('KA9: today keeps its firm ring, also with a plan', (
      tester,
    ) async {
      await calendarAccount(planned: {december(14): 500}).pumpDiary(tester);
      await openCalendar(tester);

      expect(decembersWith(DiaryCalendarMonthCellKeys.today), decembers([14]));
      expect(decembersWith(DiaryCalendarMonthCellKeys.plan), isEmpty);
    });

    testWidgets('KA9: a day opens, the cross keeps it, "Heute" goes back', (
      tester,
    ) async {
      // No section is over yet, so no Rückblick opens over a past day.
      final account = calendarAccount(goalStart: december(8));
      await account.pumpDiary(tester);
      String openDay() =>
          textUnder(tester, find.byKey(DiaryDayNavigatorKeys.label));

      await openCalendar(tester);
      await _tapDay(tester, december(9));
      final ninth = openDay();
      expect(ninth, contains('9. Dez'));

      await openCalendar(tester);
      expect(
        textUnder(tester, find.byKey(DiaryCalendarOverviewKeys.month)),
        'Dezember 2026',
      );
      await tester.tap(find.byKey(DiaryCalendarOverviewKeys.close));
      await settle(tester);
      expect(find.byKey(DiaryCalendarOverviewKeys.pageView), findsNothing);
      expect(openDay(), ninth);

      await openCalendar(tester);
      await tester.tap(find.byKey(DiaryCalendarOverviewKeys.today));
      await settle(tester);
      expect(openDay(), contains('14. Dez'));
    });

    testWidgets('KA9: the calendar opens on the month of the open day', (
      tester,
    ) async {
      await DiaryAcceptanceHarness(
        now: morningOf(december(2)),
        goalStart: DateTime(2026, 11, 27),
      ).pumpDiary(tester);
      await openCalendar(tester);
      await tester.tap(find.byKey(DiaryCalendarOverviewKeys.previousMonth));
      await settle(tester);
      await _tapDay(tester, DateTime(2026, 11, 28));
      await openCalendar(tester);

      expect(
        textUnder(tester, find.byKey(DiaryCalendarOverviewKeys.month)),
        'November 2026',
      );
    });

    testWidgets('KA9: days before the plan are greyed and cannot be '
        'tapped', (tester) async {
      await calendarAccount(goalStart: december(8)).pumpDiary(tester);
      await openCalendar(tester);
      Color color(int day) => tester
          .widget<Text>(
            find.byKey(DiaryCalendarMonthCellKeys.number(december(day))),
          )
          .style!
          .color!;
      expect(color(7).a, lessThan(color(8).a));

      await _tapDay(tester, december(7));
      expect(find.byKey(DiaryCalendarOverviewKeys.pageView), findsOneWidget);
    });

    testWidgets('KA9: more than 14 days ahead is greyed and cannot be '
        'tapped', (tester) async {
      await calendarAccount().pumpDiary(tester);
      await openCalendar(tester);
      Color color(int day) => tester
          .widget<Text>(
            find.byKey(DiaryCalendarMonthCellKeys.number(december(day))),
          )
          .style!
          .color!;
      expect(color(29).a, lessThan(color(28).a));

      await _tapDay(tester, december(29));
      expect(find.byKey(DiaryCalendarOverviewKeys.pageView), findsOneWidget);

      await _tapDay(tester, december(28));
      expect(find.byKey(DiaryCalendarOverviewKeys.pageView), findsNothing);
    });
  });
}
