// B2, B4 and B5 of lib/features/diary/CRITERIA.md (#1006): the kcal block
// stands centered beside the macro column, the big number fills its column
// up to 64, and the bars keep their thickness. How calm it looks is "Phone
// only".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';

final DateTime _today = runDay(3);

/// Thursday, budget 2.098, [eaten] kcal eaten, [planned] kcal per day.
DiaryAcceptanceHarness _account(
  double eaten, {
  Set<DateTime> pauseDays = const <DateTime>{},
  Map<DateTime, double> planned = const {},
}) => DiaryAcceptanceHarness(
  now: morningOf(_today),
  goalKcal: 2098,
  eaten: {_today: eaten},
  pauseDays: pauseDays,
  planned: planned,
);

Finder get _kcalBar => find.byKey(BudgetCardKeys.kcalBar);
Finder get _fatBar =>
    find.byKey(BudgetCardKeys.macroBar(DiaryBudgetMacroKind.fat));

Future<void> _showEaten(WidgetTester tester) async {
  await tester.tap(find.byKey(DiaryBudgetCardKeys.viewSegment(eaten: true)));
  await settle(tester);
}

/// Sets the logical width of the screen, as another phone has.
Future<void> _setWidth(WidgetTester tester, double logical) async {
  tester.view.physicalSize = Size(logical * 2.5, 4000);
  await settle(tester);
}

Finder get _proteinLabel => find.descendant(
  of: find.byKey(DiaryBudgetCardKeys.card),
  matching: find.text('Eiweiß'),
);

/// The block (number, words, kcal bar and its line, if any) is centered
/// vertically beside the macro column: with details closed from the top of
/// "Eiweiß" to the Fett bar's lower edge, open to the lower edge of the
/// line under the Fett bar.
void _expectBlockCentered(
  WidgetTester tester, {
  required bool open,
  required bool lineUnderBar,
  required String reason,
}) {
  final value = globalRect(tester, find.byKey(DiaryBudgetCardKeys.kcalValue));
  final bar = globalRect(tester, _kcalBar);
  final blockBottom = lineUnderBar
      ? globalRect(tester, find.byKey(DiaryBudgetCardKeys.kcalTotal)).bottom
      : bar.bottom;
  final blockMiddle = (value.top + blockBottom) / 2;
  final columnTop = globalRect(tester, _proteinLabel).top;
  final columnBottom = open
      ? globalRect(
          tester,
          find.byKey(DiaryBudgetCardKeys.macroTotal(DiaryBudgetMacroKind.fat)),
        ).bottom
      : globalRect(tester, _fatBar).bottom;
  expect(
    blockMiddle,
    closeTo((columnTop + columnBottom) / 2, 1.5),
    reason: 'the kcal block is centered beside the macro column: $reason',
  );
}

void main() {
  setUpAll(loadAppFonts);

  group('B2', () {
    // view eaten?, details open?, eaten kcal, pause day?, name
    const rows = <(bool, bool, double, bool, String)>[
      (false, false, 1198, false, 'Übrig, closed, unter'),
      (false, false, 2211, false, 'Übrig, closed, drüber'),
      (true, false, 1198, false, 'Gegessen, closed, unter'),
      (false, false, 2211, false, 'Übrig, closed, drüber, shrunk number'),
      (false, false, 1198, true, 'pause day, closed'),
      (false, true, 1198, false, 'Übrig, open, unter'),
      (false, true, 2211, false, 'Übrig, open, drüber'),
      (true, true, 1198, false, 'Gegessen, open, unter'),
      (false, true, 1198, true, 'pause day, open'),
    ];
    for (final (eatenView, open, eaten, pause, name) in rows) {
      testWidgets('B2: $name: the kcal block is centered beside the macro '
          'column', (tester) async {
        await _account(
          eaten,
          pauseDays: pause ? {_today} : const <DateTime>{},
        ).pumpDiary(tester);
        if (eatenView) await _showEaten(tester);
        if (open) await toggleDetails(tester);

        final total = find.byKey(DiaryBudgetCardKeys.kcalTotal);
        final line = open && !eatenView && !pause;
        if (line) {
          expect(total, findsOneWidget, reason: name);
          expect(
            globalRect(tester, total).top,
            greaterThanOrEqualTo(globalRect(tester, _kcalBar).bottom - 0.5),
            reason: 'the line stands under the kcal bar',
          );
        } else {
          expect(total, findsNothing, reason: 'no line, no invisible line');
        }
        _expectBlockCentered(
          tester,
          open: open,
          lineUnderBar: line,
          reason: name,
        );
      });
    }

    testWidgets('B2: Übrig, open, drüber: the line under the bar reads '
        '"2.211 / 2.098 kcal"', (tester) async {
      await _account(2211).pumpDiary(tester);
      await toggleDetails(tester);

      expect(
        textUnder(tester, find.byKey(DiaryBudgetCardKeys.kcalTotal)),
        '2.211 / 2.098 kcal',
      );
    });

    testWidgets('B2: Übrig, open, drüber: "+113" and its words stand '
        'together above the kcal bar', (tester) async {
      await _account(2211).pumpDiary(tester);

      final value = globalRect(
        tester,
        find.byKey(DiaryBudgetCardKeys.kcalValue),
      );
      final unit = globalRect(tester, find.byKey(DiaryBudgetCardKeys.kcalUnit));
      final bar = globalRect(tester, _kcalBar);
      expect(value.bottom, lessThanOrEqualTo(unit.top + 1));
      expect(unit.bottom, lessThanOrEqualTo(bar.top + 1));
      expect(value.left, closeTo(bar.left, 1), reason: 'one left column');
    });

    testWidgets('B2: Übrig, open, mode "Mit Übertrag" with carryover: the '
        'line reads "<eaten> / <budget> kcal", block centered', (tester) async {
      // K10: Mo 2.200, Tu 1.900, We 3.000 → Thursday's budget is 2.075.
      await DiaryAcceptanceHarness(
        now: morningOf(_today),
        eaten: {
          runDay(0): 2200,
          runDay(1): 1900,
          runDay(2): 3000,
          _today: 1198,
        },
      ).pumpDiary(tester);
      await chooseModeInDiary(tester, WeekBalanceMode.carryover);
      await toggleDetails(tester);

      expect(
        textUnder(tester, find.byKey(DiaryBudgetCardKeys.kcalTotal)),
        '1.198 / 2.075 kcal',
      );
      _expectBlockCentered(
        tester,
        open: true,
        lineUnderBar: true,
        reason: 'Mit Übertrag',
      );
    });
  });

  group('B2 with "Nach Plan"', () {
    testWidgets('B2: with "Nach Plan" the button and the kcal block are '
        'centered together', (tester) async {
      await _account(1198, planned: {_today: 630}).pumpDiary(tester);

      final top = globalRect(
        tester,
        find.byKey(DiaryBudgetCardKeys.afterPlanChip),
      ).top;
      final middle = (top + globalRect(tester, _kcalBar).bottom) / 2;
      final column =
          (globalRect(tester, _proteinLabel).top +
              globalRect(tester, _fatBar).bottom) /
          2;
      expect(middle, closeTo(column, 1.5));
    });
  });

  group('B13', () {
    testWidgets('B13: the closed card is lower than the 278 it had before, '
        'and no higher without open plans than with them', (tester) async {
      double height() =>
          globalRect(tester, find.byKey(DiaryBudgetCardKeys.card)).height;
      await _account(1198, planned: {_today: 630}).pumpDiary(tester);
      final withPlans = height();
      await _account(1198).pumpDiary(tester);

      expect(withPlans, lessThan(278 * 0.92));
      expect(height(), lessThanOrEqualTo(withPlans + 0.5));
    });
  });

  group('B4', () {
    // eaten kcal, "Gegessen" view?, number, always 64?
    const rows = <(double, bool, String, bool)>[
      (1198, false, '900', true),
      (2211, false, '+113', true),
      (2098, false, '0', true),
      (2211, true, '2.211', false),
      (848, false, '1.250', false),
      (3348, false, '+1.250', false),
    ];
    for (final width in [360.0, 560.0]) {
      for (final (eaten, eatenView, number, always64) in rows) {
        testWidgets('B4 (${width.round()} wide): "$number" fills its column '
            'and is at most 64', (tester) async {
          await _account(eaten).pumpDiary(tester);
          if (eatenView) await _showEaten(tester);
          await _setWidth(tester, width);

          expect(budgetKcalText(tester), number);
          final value = find.byKey(DiaryBudgetCardKeys.kcalValue);
          final column = globalRect(
            tester,
            find.byKey(BudgetCardKeys.kcalColumn),
          );
          final rect = globalRect(tester, value);
          final size = drawnFontSize(tester, value);
          expect(size, lessThanOrEqualTo(64.01));
          // "+113" is about 5 % wider than the column at 64 on 360: there it
          // is the largest size that fits (the fill check below).
          final fitsAt64 = always64 && !(number == '+113' && width < 400);
          if (fitsAt64) expect(size, closeTo(64, 0.1));
          expect(rect.left, greaterThanOrEqualTo(column.left - 0.5));
          expect(rect.right, lessThanOrEqualTo(column.right + 0.5));
          expect(rect.height, lessThan(size * 1.6), reason: 'one line');
          if (size < 63.9) {
            expect(
              rect.width,
              greaterThanOrEqualTo(column.width - 3),
              reason: 'smaller than 64 only when it fills the column',
            );
          }
        });
      }

      testWidgets('B4 (${width.round()} wide): "+12.500" shrinks only when '
          'it does not fit at 64 and fits the column', (tester) async {
        final harness = _account(3348);
        await harness.pumpDiary(tester);
        await _setWidth(tester, width);
        final value = find.byKey(DiaryBudgetCardKeys.kcalValue);
        expect(budgetKcalText(tester), '+1.250');
        final short = drawnFontSize(tester, value);

        await harness.changeEaten(tester, _today, 14598);

        expect(budgetKcalText(tester), '+12.500');
        final column = globalRect(
          tester,
          find.byKey(BudgetCardKeys.kcalColumn),
        );
        final rect = globalRect(tester, value);
        final long = drawnFontSize(tester, value);
        expect(long, lessThanOrEqualTo(short + 0.01));
        if (long < 63.9) {
          expect(
            rect.width,
            greaterThanOrEqualTo(column.width - 3),
            reason: 'smaller than 64 only when it fills the column',
          );
        } else {
          expect(long, closeTo(64, 0.1), reason: 'it fits, so it stays 64');
        }
        if (width < 400) expect(long, lessThan(short));
        expect(rect.right, lessThanOrEqualTo(column.right + 0.5));
        expect(rect.left, greaterThanOrEqualTo(column.left - 0.5));
      });
    }

    testWidgets('B4: a wider screen never makes "900" larger than 64', (
      tester,
    ) async {
      await _account(1198).pumpDiary(tester);
      await _setWidth(tester, 1100);

      expect(budgetKcalText(tester), '900');
      expect(
        drawnFontSize(tester, find.byKey(DiaryBudgetCardKeys.kcalValue)),
        closeTo(64, 0.1),
      );
    });
  });

  group('B5', () {
    testWidgets('B5: the kcal bar is 10 thick and each macro bar 7', (
      tester,
    ) async {
      await _account(1198).pumpDiary(tester);

      expect(globalRect(tester, _kcalBar).height, closeTo(10, 0.25));
      for (final kind in DiaryBudgetMacroKind.values) {
        expect(
          globalRect(tester, find.byKey(BudgetCardKeys.macroBar(kind))).height,
          closeTo(7, 0.25),
          reason: '$kind',
        );
      }
    });
  });
}
