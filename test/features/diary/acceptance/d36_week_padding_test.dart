// D36 and K29 (tap area) of lib/features/diary/CRITERIA.md (#1061): with the
// background on, the week tile's content has the budget card's side padding,
// and on a phone a day is high enough for the thumb.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'acceptance_contract.dart';
import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

/// The left and right edge of the week strip's day fields.
(double, double) _weekContent(WidgetTester tester) {
  final days = [
    for (var i = 0; i < 7; i += 1)
      if (find.byKey(WeekCardKeys.day(i)).evaluate().isNotEmpty)
        tester.getRect(find.byKey(WeekCardKeys.day(i))),
  ];
  expect(days, isNotEmpty, reason: 'the week strip is shown');
  return (days.first.left, days.last.right);
}

/// The left and right edge of the budget card's content: its left column
/// and its macro column.
(double, double) _budgetContent(WidgetTester tester) => (
  tester.getRect(find.byKey(DiaryBudgetCardKeys.kcalColumn)).left,
  tester
      .getRect(find.byKey(BudgetCardKeys.macroBar(DiaryBudgetMacroKind.fat)))
      .right,
);

/// The first day field is painted smaller than it is laid out: the strip
/// is scaled down.
void _expectScaledDown(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(find.byKey(WeekCardKeys.day(0)));
  final painted = tester.getRect(find.byKey(WeekCardKeys.day(0))).height;
  expect(
    painted,
    lessThan(box.size.height - 0.5),
    reason:
        'the week strip is scaled down (painted $painted of '
        '${box.size.height})',
  );
}

void _expectLinedUp(WidgetTester tester) {
  final (weekLeft, weekRight) = _weekContent(tester);
  final (budgetLeft, budgetRight) = _budgetContent(tester);
  expect(weekLeft, closeTo(budgetLeft, 1), reason: 'left edges of contents');
  expect(weekRight, closeTo(budgetRight, 1), reason: 'right edges of contents');
}

/// The width of the dashboard on a phone, where the strip is scaled down to
/// fit (D25): 29 dp against 20 dp were measured there.
const _phoneWidth = 328.0;

void main() {
  testWidgets('K29: on a 360 wide phone the tap area of a day is at least 48 '
      'high', (tester) async {
    await dashboardDay().pumpDiary(tester);
    await setGridWidth(tester, _phoneWidth);

    final card = tester.getRect(find.byKey(WeekCardKeys.card));
    expect(card.height, greaterThanOrEqualTo(48));
  });

  for (final width in <double?>[null, _phoneWidth]) {
    final where = width == null ? 'wide dashboard' : 'phone width $width';

    testWidgets('D36: alone with background on, the week strip lines up '
        'with the budget card content, left and right ($where)', (
      tester,
    ) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [place(DiaryTileIds.budget), place(DiaryTileIds.week)],
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      if (width != null) {
        await setGridWidth(tester, width);
      }

      if (width != null) {
        _expectScaledDown(tester);
      }
      _expectLinedUp(tester);
    });

    testWidgets('D36: in front of a stack with background on, the same '
        '($where)', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.steps, stack: const [DiaryTileIds.week]),
        ],
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      if (width != null) {
        await setGridWidth(tester, width);
      }
      await swipeSideways(
        tester,
        slotRect(tester, DiaryTileIds.steps).center,
        -300,
      );

      if (width != null) {
        _expectScaledDown(tester);
      }
      _expectLinedUp(tester);
    });
  }
}
