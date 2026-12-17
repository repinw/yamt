// B1, B3, B11 and B12 of lib/features/diary/CRITERIA.md (#1006): the card's
// last row with "Nach Plan" at its left and "Details ⌄" at its right end,
// the round buttons gone, what "Nach Plan" does, and what the opened card
// shows. Example values from the criteria: budget 2.098, 630 kcal open plans.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'acceptance_harness.dart';

/// Thursday of the run, today in every test here.
final DateTime _today = runDay(3);

/// An account on Thursday with budget 2.098 and [eaten] kcal eaten today.
DiaryAcceptanceHarness _account({
  double eaten = 1198,
  Map<DateTime, double>? planned,
  Set<DateTime> pauseDays = const <DateTime>{},
}) => DiaryAcceptanceHarness(
  now: morningOf(_today),
  goalKcal: 2098,
  eaten: {_today: eaten},
  planned: planned ?? {_today: 630},
  pauseDays: pauseDays,
);

final Finder _afterPlan = find.byKey(DiaryBudgetCardKeys.afterPlanChip);
final Finder _details = find.byKey(DiaryBudgetCardKeys.detailsChip);

Finder _inChip(Finder chip, Finder what) =>
    find.descendant(of: chip, matching: what);

bool _isOn(WidgetTester tester) =>
    tester
        .getSemantics(_afterPlan)
        .getSemanticsData()
        .flagsCollection
        .isToggled ==
    Tristate.isTrue;

Future<void> _showEaten(WidgetTester tester) async {
  await tester.tap(find.byKey(DiaryBudgetCardKeys.viewSegment(eaten: true)));
  await settle(tester);
}

void main() {
  group('B1', () {
    testWidgets('B1: the card ends with one row: "Nach Plan" left, '
        '"Details" with a down arrow right', (tester) async {
      await _account().pumpDiary(tester);

      final card = globalRect(tester, find.byKey(DiaryBudgetCardKeys.card));
      final row = find.byKey(BudgetCardKeys.lastRow);
      expect(row, findsOneWidget, reason: 'the last row has its key');
      expect(
        _inChip(row, _details),
        findsOneWidget,
        reason: '"Details" stands in the last row',
      );
      expect(_inChip(row, _afterPlan), findsOneWidget);
      expect(_inChip(_details, find.text('Details')), findsOneWidget);
      expect(_inChip(_afterPlan, find.text('Nach Plan')), findsOneWidget);
      expect(
        _inChip(_details, find.byKey(BudgetCardKeys.detailsArrow)),
        findsOneWidget,
        reason: 'the arrow belongs to "Details"',
      );
      expect(
        arrowPointsDown(tester, find.byKey(BudgetCardKeys.detailsArrow)),
        isTrue,
        reason: 'closed: the arrow points down',
      );

      final details = globalRect(tester, _details);
      final afterPlan = globalRect(tester, _afterPlan);
      expect(details.center.dx, greaterThan(card.center.dx));
      expect(afterPlan.center.dx, lessThan(card.center.dx));
      expect(
        (details.center.dy - afterPlan.center.dy).abs(),
        lessThan(2),
        reason: 'both stand in one row',
      );

      // Nothing else of the card stands below or beside the last row: the
      // row is the last thing, under the bars and under the top row.
      final lastRow = globalRect(tester, row);
      for (final text
          in find
              .descendant(
                of: find.byKey(DiaryBudgetCardKeys.card),
                matching: find.byType(Text),
              )
              .evaluate()) {
        if (find
            .descendant(of: row, matching: find.byWidget(text.widget))
            .evaluate()
            .isNotEmpty) {
          continue;
        }
        final rect = globalRect(tester, find.byWidget(text.widget));
        expect(
          rect.bottom,
          lessThanOrEqualTo(lastRow.top + 0.5),
          reason: 'text "${(text.widget as Text).data}" is above the row',
        );
      }
      expect(
        lastRow.top,
        greaterThanOrEqualTo(
          globalRect(tester, find.byKey(BudgetCardKeys.kcalBar)).bottom,
        ),
        reason: 'not under the big number or beside the kcal bar',
      );
    });

    testWidgets('B1: opening puts the content above the row and turns the '
        'arrow up; tapping again closes it', (tester) async {
      await _account().pumpDiary(tester);
      final arrow = find.byKey(BudgetCardKeys.detailsArrow);

      await tester.tap(_details);
      await settle(tester);

      expect(find.byKey(DiaryBudgetCardKeys.ledger), findsOneWidget);
      final lastRow = globalRect(tester, find.byKey(BudgetCardKeys.lastRow));
      expect(
        lastRow.top,
        greaterThanOrEqualTo(
          globalRect(tester, find.byKey(DiaryBudgetCardKeys.ledger)).bottom,
        ),
        reason: 'the row stays below the ledger',
      );
      expect(
        lastRow.top,
        greaterThanOrEqualTo(
          globalRect(tester, find.byKey(DiaryBudgetCardKeys.weekStrip)).bottom,
        ),
        reason: 'the row stays below the strip "Tagesarten im Abschnitt"',
      );
      expect(arrowPointsDown(tester, arrow), isFalse, reason: 'open: up');

      await tester.tap(_details);
      await settle(tester);

      expect(find.byKey(DiaryBudgetCardKeys.ledger), findsNothing);
      expect(arrowPointsDown(tester, arrow), isTrue, reason: 'closed: down');
    });
  });

  group('B11', () {
    testWidgets('B11: the top row keeps "Übrig" / "Gegessen" and the '
        'day-type buttons; "Details" and "Nach Plan" are no round buttons', (
      tester,
    ) async {
      await _account().pumpDiary(tester);

      final left = find.byKey(DiaryBudgetCardKeys.viewSegment(eaten: false));
      final eaten = find.byKey(DiaryBudgetCardKeys.viewSegment(eaten: true));
      expect(textUnder(tester, left), 'Übrig');
      expect(textUnder(tester, eaten), 'Gegessen');
      final training = find.byKey(
        DiaryBudgetCardKeys.dayTypeButton(DiaryDayType.training),
      );
      final pause = find.byKey(
        DiaryBudgetCardKeys.dayTypeButton(DiaryDayType.pause),
      );
      expect(training, findsOneWidget);
      expect(pause, findsOneWidget);
      expect(
        globalRect(tester, eaten).center.dx,
        lessThan(globalRect(tester, training).center.dx),
        reason: 'the switch is on the left, the day-type buttons on the right',
      );

      final topRowBottom = [
        globalRect(tester, left).bottom,
        globalRect(tester, training).bottom,
        globalRect(tester, pause).bottom,
      ].reduce((a, b) => a > b ? a : b);
      expect(
        globalRect(tester, _details).top,
        greaterThanOrEqualTo(topRowBottom - 0.5),
        reason: 'no "Details" button in the top row',
      );

      for (final chip in [_details, _afterPlan]) {
        final round = find.descendant(
          of: chip,
          matching: find.byWidgetPredicate(
            (w) =>
                (w is DecoratedBox &&
                    w.decoration is ShapeDecoration &&
                    (w.decoration as ShapeDecoration).shape is CircleBorder) ||
                (w is DecoratedBox &&
                    w.decoration is BoxDecoration &&
                    (w.decoration as BoxDecoration).shape == BoxShape.circle),
          ),
        );
        expect(round, findsNothing, reason: 'a plain text button, not round');
        expect(
          find.descendant(of: chip, matching: find.byType(Text)),
          findsWidgets,
          reason: 'the button is a text button',
        );
      }
    });
  });

  group('B12: icon size', () {
    testWidgets('B12: the calendar icon of "Nach Plan" is smaller than the '
        'arrow of "Details", and both texts are as large', (tester) async {
      await _account().pumpDiary(tester);

      final planIcon = find.descendant(
        of: _afterPlan,
        matching: find.byType(Icon),
      );
      expect(planIcon, findsOneWidget, reason: '"Nach Plan" has its icon');
      final arrow = find.byKey(BudgetCardKeys.detailsArrow);
      expect(
        tester.widget<Icon>(planIcon).size,
        lessThan(tester.widget<Icon>(arrow).size!),
        reason: 'the calendar icon size is smaller than the arrow icon size',
      );
      expect(
        drawnFontSize(tester, _inChip(_afterPlan, find.text('Nach Plan'))),
        closeTo(
          drawnFontSize(tester, _inChip(_details, find.text('Details'))),
          0.01,
        ),
      );
    });
  });

  group('B12: where "Nach Plan" shows', () {
    testWidgets('B12: today with open plans: shows, in both views', (
      tester,
    ) async {
      await _account().pumpDiary(tester);
      expect(_afterPlan, findsOneWidget);
      await _showEaten(tester);
      expect(_afterPlan, findsOneWidget);
    });

    testWidgets('B12: today over its budget (2.211 eaten) with open plans: '
        'shows', (tester) async {
      await _account(eaten: 2211).pumpDiary(tester);
      expect(_afterPlan, findsOneWidget);
    });

    testWidgets('B12: today as a pause day with open plans: shows', (
      tester,
    ) async {
      await _account(pauseDays: {_today}).pumpDiary(tester);
      expect(_afterPlan, findsOneWidget);
    });

    testWidgets('B12: tomorrow after a closed today (K39) with open plans: '
        'shows; before closing it does not', (tester) async {
      final harness = DiaryAcceptanceHarness(
        now: morningOf(_today),
        goalKcal: 2098,
        eaten: {_today: 1198},
        planned: {runDay(4): 630},
      );
      await harness.pumpDiary(tester);
      await chooseModeInDiary(tester, WeekBalanceMode.carryover);
      await nextDay(tester);
      expect(
        _afterPlan,
        findsNothing,
        reason: 'a coming day that is still planned',
      );

      await closeToday(tester);

      expect(_afterPlan, findsOneWidget);
    });

    testWidgets('B12: today without open plans: does not show', (tester) async {
      await _account(planned: const {}).pumpDiary(tester);
      expect(_afterPlan, findsNothing);
      expect(_details, findsOneWidget);
    });

    testWidgets('B12: a past day with plans: does not show', (tester) async {
      await _account(planned: {runDay(2): 630}).pumpDiary(tester);
      await previousDay(tester);
      expect(_afterPlan, findsNothing);
    });

    testWidgets('B12: a coming day that is still planned: does not show', (
      tester,
    ) async {
      await _account(planned: {runDay(5): 630}).pumpDiary(tester);
      await nextDay(tester, times: 2);
      expect(_afterPlan, findsNothing);
    });

    testWidgets('B12: a practice day with open plans: does not show', (
      tester,
    ) async {
      // K49: the goal set on Thursday counts from Saturday, so Thursday is
      // a practice day of no run.
      await DiaryAcceptanceHarness(
        now: morningOf(_today),
        goalKcal: 2098,
        goalChange: GoalChange(
          setOn: _today,
          countsFrom: runDay(5),
          kcal: 2000,
        ),
        eaten: {runDay(0): 2200, runDay(1): 1900, runDay(2): 3000},
        planned: {_today: 630},
      ).pumpDiary(tester);
      expect(_afterPlan, findsNothing);
    });
  });

  group('B12: what "Nach Plan" does', () {
    testWidgets('B12: it is on each time the diary opens, reports itself '
        'pressed, and turning it off is not kept', (tester) async {
      final semantics = tester.ensureSemantics();
      final harness = _account();
      await harness.pumpDiary(tester);

      expect(budgetKcalText(tester), '270', reason: 'on at the start');
      expect(_isOn(tester), isTrue, reason: 'aria-pressed true');
      final word = _inChip(_afterPlan, find.text('Nach Plan'));
      expect(word, findsOneWidget, reason: 'a text button "Nach Plan"');
      final onColor = textColorOf(tester, word);

      await tester.tap(_afterPlan);
      await settle(tester);

      expect(budgetKcalText(tester), '900');
      expect(_isOn(tester), isFalse, reason: 'aria-pressed false');
      expect(
        textColorOf(tester, _inChip(_afterPlan, find.text('Nach Plan'))),
        isNot(onColor),
        reason: 'off shows in the muted colour',
      );

      await tester.tap(_afterPlan);
      await settle(tester);
      expect(budgetKcalText(tester), '270');
      expect(_isOn(tester), isTrue);

      await tester.tap(_afterPlan);
      await settle(tester);
      await harness.restart(tester);

      expect(budgetKcalText(tester), '270', reason: 'on again after reopening');
      expect(_isOn(tester), isTrue);
      semantics.dispose();
    });

    // eaten, view eaten?, "Nach Plan" on, number, words
    const rows = <(double, bool, bool, String, String)>[
      (1198, false, true, '270', 'kcal übrig nach Plan'),
      (1198, false, false, '900', 'kcal übrig'),
      (1198, true, true, '1.828', 'kcal mit Plan von 2.098'),
      (1198, true, false, '1.198', 'kcal gegessen von 2.098'),
      (2211, false, true, '+743', 'kcal drüber'),
      (2211, false, false, '+113', 'kcal drüber'),
      (1600, false, true, '+132', 'kcal drüber'),
      (1600, false, false, '498', 'kcal übrig'),
    ];
    for (final (eaten, eatenView, on, number, words) in rows) {
      testWidgets('B12: ${de(eaten)} eaten, view '
          '${eatenView ? 'Gegessen' : 'Übrig'}, "Nach Plan" '
          '${on ? 'on' : 'off'}: "$number" "$words"', (tester) async {
        await _account(eaten: eaten).pumpDiary(tester);
        if (eatenView) await _showEaten(tester);
        if (!on) {
          await tester.tap(_afterPlan);
          await settle(tester);
        }

        expect(budgetKcalText(tester), number);
        // A line break inside the words is a layout detail.
        expect(budgetUnitText(tester).replaceAll(RegExp(r'\s+'), ' '), words);
      });
    }

    testWidgets('B12: a pause day with 1.198 eaten shows "Pausentag" with '
        '"Nach Plan" on and off', (tester) async {
      await _account(pauseDays: {_today}).pumpDiary(tester);
      expect(budgetKcalText(tester), 'Pausentag');

      await tester.tap(_afterPlan);
      await settle(tester);

      expect(budgetKcalText(tester), 'Pausentag');
    });
  });

  group('B3', () {
    testWidgets('B3: closed, no "eaten / target" line, ledger or strip '
        'shows; open, they all show', (tester) async {
      await _account(planned: const {}).pumpDiary(tester);

      expect(find.byKey(DiaryBudgetCardKeys.kcalTotal), findsNothing);
      for (final kind in DiaryBudgetMacroKind.values) {
        expect(find.byKey(DiaryBudgetCardKeys.macroTotal(kind)), findsNothing);
      }
      expect(find.byKey(DiaryBudgetCardKeys.ledger), findsNothing);
      expect(find.byKey(DiaryBudgetCardKeys.allDaysLink), findsNothing);
      expect(find.byKey(DiaryBudgetCardKeys.weekStrip), findsNothing);
      expect(budgetCardText(tester), isNot(contains('Alle Tage')));
      expect(
        budgetCardText(tester),
        isNot(contains('Tagesarten im Abschnitt')),
      );

      await toggleDetails(tester);

      expect(
        textUnder(tester, find.byKey(DiaryBudgetCardKeys.kcalTotal)),
        '1.198 / 2.098 kcal',
      );
      for (final kind in DiaryBudgetMacroKind.values) {
        expect(
          textUnder(tester, find.byKey(DiaryBudgetCardKeys.macroTotal(kind))),
          matches(RegExp(r'^[\d.,]+ / [\d.,]+ g$')),
          reason: '$kind',
        );
      }
      expect(find.byKey(DiaryBudgetCardKeys.ledger), findsOneWidget);
      expect(budgetCardText(tester), contains('Alle Tage'));
      expect(find.byKey(DiaryBudgetCardKeys.weekStrip), findsOneWidget);
      expect(budgetCardText(tester), contains('Tagesarten im Abschnitt'));
    });
  });
}
