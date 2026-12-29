// D11 of lib/features/diary/CRITERIA.md (#1061), changed 2026-12-17: every
// other tile is dimmed to the same degree while the menu is open.
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_burn_week_card/diary_balance_card_keys.dart';

import 'acceptance_harness.dart';
import 'tdee_load_error_harness.dart';
import 'tile_edit_harness.dart';
import 'tile_edit_pixels.dart';

/// Luminance with the menu over luminance without it, for [rect], leaving
/// out the part of it under the open menu.
double? _ratio(ScreenShot open, ScreenShot closed, Rect rect, Rect menu) {
  final a = open.meanLuminanceOutside(rect, menu);
  final b = closed.meanLuminanceOutside(rect, menu);
  if (a == null || b == null || b < 0.002) {
    return null;
  }
  return a / b;
}

List<Rect> _rectsOf(WidgetTester tester, String id, Type type) => [
  for (final e
      in find
          .descendant(of: tileSlot(id), matching: find.byType(type))
          .evaluate())
    tester.getRect(find.byWidget(e.widget).first),
];

void main() {
  testWidgets('D11: Schritte, Essensliste (over its whole height, texts '
      'included) and a tile without background are dimmed to the same '
      'degree', (tester) async {
    final harness = dashboardDay();
    final layout = DiaryDashboardLayout(
      tiles: [
        place(DiaryTileIds.budget),
        place(DiaryTileIds.steps),
        place(DiaryTileIds.week),
        place(DiaryTileIds.entries, mode: FoodListView.list.id),
        place(DiaryTileIds.weight),
      ],
      hidden: const [DiaryTileIds.kcal],
      noBackground: const [DiaryTileIds.week],
    );
    await harness.preferences.setString(
      savedLayoutKey,
      jsonEncode(layout.toJson()),
    );
    await harness.pumpDiary(tester);
    await holdTile(tester, DiaryTileIds.weight);
    expect(menuTitled(tester, 'Gewicht'), isTrue, reason: 'the menu is open');
    final menu = menuRect(tester).inflate(4);
    final entries = slotRect(tester, DiaryTileIds.entries);
    final texts = _rectsOf(tester, DiaryTileIds.entries, Text);
    expect(texts, isNotEmpty, reason: 'the setup: the list shows entries');
    final open = await takeScreenShot(tester);

    // A tap beside the menu closes it (D12): nothing is dimmed then.
    final weight = slotRect(tester, DiaryTileIds.weight);
    await tester.tapAt(
      Offset(dashboardRect(tester).right - 3, weight.center.dy),
    );
    await settle(tester);
    expect(menuOpen(tester), isFalse, reason: 'the menu is closed');
    expect(find.byKey(TileEditKeys.dim), findsNothing);
    final closed = await takeScreenShot(tester);

    final reference = _ratio(
      open,
      closed,
      slotRect(tester, DiaryTileIds.steps),
      menu,
    )!;
    expect(reference, lessThanOrEqualTo(0.45), reason: 'Schritte is dimmed');
    final report = StringBuffer('Schritte ratio $reference');

    var measured = 0;
    void expectSame(String what, Rect rect) {
      final ratio = _ratio(open, closed, rect, menu);
      if (ratio == null) {
        return; // fully under the menu or black: nothing to measure
      }
      measured += 1;
      report.write('; $what $ratio');
      expect(
        (ratio - reference).abs(),
        lessThanOrEqualTo(0.08),
        reason: '$what is dimmed like Schritte ($report)',
      );
    }

    final budget = slotRect(tester, DiaryTileIds.budget);
    final arrow = tester.getRect(find.byKey(DiaryBudgetCardKeys.detailsCircle));
    expectSame(
      'the arrow past the edge of Tagesbudget',
      Rect.fromLTRB(
        arrow.center.dx - 6,
        budget.bottom,
        arrow.center.dx + 6,
        arrow.bottom - 1,
      ),
    );
    expectSame(
      'Wochenzielbalance without background',
      slotRect(tester, DiaryTileIds.week),
    );
    final third = entries.height / 3;
    for (var i = 0; i < 3; i += 1) {
      expectSame(
        'Essensliste band $i',
        Rect.fromLTWH(
          entries.left,
          entries.top + i * third,
          entries.width,
          third,
        ),
      );
    }
    for (final (i, rect) in texts.indexed) {
      expectSame('Essensliste text $i', rect);
    }

    // A null ratio skips silently, so count what was really measured.
    expect(
      measured,
      greaterThan(0),
      reason: 'something was measured ($report)',
    );
  });

  testWidgets('D11: a Tagesbudget that failed to load has no arrow, so the '
      'dark layer ends at its edge', (tester) async {
    final harness = TdeeLoadHarness(
      entriesSinceRunStart: Stream.error(StateError('entries failed')),
    );
    final layout = DiaryDashboardLayout(
      tiles: [
        place(DiaryTileIds.budget),
        place(DiaryTileIds.steps),
        place(DiaryTileIds.weight),
      ],
      hidden: const [
        DiaryTileIds.kcal,
        DiaryTileIds.week,
        DiaryTileIds.entries,
      ],
    );
    await harness.preferences.setString(
      savedLayoutKey,
      jsonEncode(layout.toJson()),
    );
    await harness.pumpDiary(tester);
    await holdTile(tester, DiaryTileIds.weight);
    expect(menuTitled(tester, 'Gewicht'), isTrue, reason: 'the menu is open');
    expect(find.byKey(DiaryBalanceCardKeys.retryButton), findsOneWidget);
    expect(find.byKey(DiaryBudgetCardKeys.detailsCircle), findsNothing);

    final budget = slotRect(tester, DiaryTileIds.budget);
    Rect below(double x) =>
        Rect.fromLTRB(x - 6, budget.bottom + 1, x + 6, budget.bottom + 6);
    final shot = await takeScreenShot(tester);
    final menu = menuRect(tester).inflate(4);
    final middle = shot.meanLuminanceOutside(below(budget.center.dx), menu)!;
    final beside = shot.meanLuminanceOutside(
      below(budget.center.dx - 80),
      menu,
    )!;
    expect(middle, closeTo(beside, 0.01), reason: 'only the page shows');
  });
}
