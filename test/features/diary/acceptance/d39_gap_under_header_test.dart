// D39 of lib/features/diary/CRITERIA.md (#1061): the first tile stands as
// close under the page header as the tiles stand to each other.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/activity/presentation/widgets/weight_card/diary_weight_missing_prompt_card.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_background.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_home_shell_top_chrome.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_weekly_checkin_hint_card/diary_weekly_checkin_hint_card.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

const _hint = 'Kachel antippen für Optionen · halten zum Verschieben';

/// Opens the diary with [first] and [second] as its first tiles. Unless
/// [weightMissing], today has a weight, so no notice card shows.
Future<void> _pump(
  WidgetTester tester, {
  String first = DiaryTileIds.budget,
  String second = DiaryTileIds.week,
  bool background = true,
  bool weightMissing = false,
}) async {
  final harness = dashboardDay();
  final layout = DiaryDashboardLayout(
    tiles: [place(first), place(second)],
    hidden: const [DiaryTileIds.kcal],
  ).withBackground(first, on: background);
  await harness.preferences.setString(
    savedLayoutKey,
    jsonEncode(layout.toJson()),
  );
  if (!weightMissing) {
    harness.weights.entries.add(
      ManualHealthWeightEntry(
        day: harness.now,
        weightKg: 80,
        recordedAt: harness.now,
        id: 'today',
      ),
    );
  }
  await harness.pumpDiary(tester);
  expect(
    find.byType(DiaryWeightMissingPromptCard),
    weightMissing ? findsOneWidget : findsNothing,
  );
}

double _barBottom(WidgetTester tester) =>
    tester.getRect(find.byType(DiaryHomeShellTopChrome)).bottom;

/// The gap between the first two tiles.
double _tileGap(WidgetTester tester, String first, String second) =>
    slotRect(tester, second).top - slotRect(tester, first).bottom;

void _expectGapOfTiles(
  WidgetTester tester, {
  String first = DiaryTileIds.budget,
  String second = DiaryTileIds.week,
}) {
  expect(
    slotRect(tester, first).top - _barBottom(tester),
    closeTo(_tileGap(tester, first, second), 0.5),
    reason: 'header to first tile, as between two tiles',
  );
}

void main() {
  setUpAll(loadRealFonts);

  group('D39', () {
    for (final background in [true, false]) {
      testWidgets(
        'D39: the budget card, background ${background ? 'on' : 'off'}'
        ', stands under the header as close as the tiles to each other, '
        'closed and with details',
        (tester) async {
          await _pump(tester, background: background);
          _expectGapOfTiles(tester);

          await toggleDetails(tester);
          _expectGapOfTiles(tester);
        },
      );
    }

    testWidgets('D39: the same on the day before', (tester) async {
      await _pump(tester);
      await tester.tap(find.byKey(DiaryDayNavigatorKeys.previous));
      await settle(tester);
      expect(dayLabelLines(tester).first, 'Gestern');

      _expectGapOfTiles(tester);
    });

    testWidgets('D39: the same on a later day', (tester) async {
      await _pump(tester);
      await tester.tap(find.byKey(DiaryDayNavigatorKeys.next));
      await settle(tester);
      expect(dayLabelLines(tester).first, 'Morgen');

      _expectGapOfTiles(tester);
    });

    testWidgets('D39: the same with another tile in the first place', (
      tester,
    ) async {
      await _pump(
        tester,
        first: DiaryTileIds.week,
        second: DiaryTileIds.budget,
      );

      _expectGapOfTiles(
        tester,
        first: DiaryTileIds.week,
        second: DiaryTileIds.budget,
      );
    });

    testWidgets('D39: the same at large text', (tester) async {
      setTextScale(tester, 1.6);
      await _pump(tester);

      _expectGapOfTiles(tester);
    });

    testWidgets('D39: a notice card keeps a gap to the header and has the gap '
        'of the tiles below it', (tester) async {
      await _pump(tester, weightMissing: true);
      final card = tester.getRect(find.byType(DiaryWeightMissingPromptCard));

      expect(card.top, greaterThan(_barBottom(tester)));
      expect(
        slotRect(tester, DiaryTileIds.budget).top - card.bottom,
        closeTo(_tileGap(tester, DiaryTileIds.budget, DiaryTileIds.week), 0.5),
      );
    });

    testWidgets('D39: the card of the 7-Tage-Rückblick has the same gaps', (
      tester,
    ) async {
      final harness = DiaryAcceptanceHarness(
        now: morningOf(runDay(7)),
        eaten: {for (var i = 0; i < 7; i += 1) runDay(i): 2000},
      );
      await saveLayout(
        harness,
        tiles: [place(DiaryTileIds.budget), place(DiaryTileIds.week)],
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      final card = tester.getRect(find.byType(DiaryWeeklyCheckInHintCard));

      expect(card.top, greaterThan(_barBottom(tester)));
      expect(
        slotRect(tester, DiaryTileIds.budget).top - card.bottom,
        closeTo(_tileGap(tester, DiaryTileIds.budget, DiaryTileIds.week), 0.5),
      );
    });

    testWidgets('D39: holding a tile near its top edge with a slightly '
        'moving finger moves no tile and keeps the order', (tester) async {
      await _pump(tester);
      final budget = slotRect(tester, DiaryTileIds.budget);
      final week = slotRect(tester, DiaryTileIds.week);
      final finger = await tester.startGesture(
        week.topCenter + const Offset(0, 4),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await settle(tester);
      expect(inEditMode(), isTrue);
      expect(slotRect(tester, DiaryTileIds.budget), budget);
      expect(slotRect(tester, DiaryTileIds.week), week);

      await finger.moveBy(const Offset(0, 2));
      await settle(tester);
      await finger.up();
      await settle(tester);

      expect(shownSlotIds(tester).take(2), [
        DiaryTileIds.budget,
        DiaryTileIds.week,
      ]);
      expect(find.text(_hint), findsOneWidget);
    });

    testWidgets('D39: the room stays open when a tile is held again in edit '
        'mode', (tester) async {
      await _pump(tester);
      await holdTile(tester, DiaryTileIds.budget);
      final budget = slotRect(tester, DiaryTileIds.budget);
      final week = slotRect(tester, DiaryTileIds.week);

      final finger = await tester.startGesture(
        pointOnTile(tester, DiaryTileIds.week),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await settle(tester);
      // Lifted: the slot shows the gap in place of the tile's outline.
      expect(
        find.descendant(
          of: tileSlot(DiaryTileIds.week),
          matching: find.byKey(DiaryTileEditKeys.outline),
        ),
        findsNothing,
      );
      expect(slotRect(tester, DiaryTileIds.budget), budget);
      expect(slotRect(tester, DiaryTileIds.week), week);

      await finger.moveBy(const Offset(0, 2));
      await settle(tester);
      await finger.up();
      await settle(tester);
      expect(inEditMode(), isTrue);
      expect(slotRect(tester, DiaryTileIds.budget), budget);
      expect(shownSlotIds(tester).take(2), [
        DiaryTileIds.budget,
        DiaryTileIds.week,
      ]);
    });

    testWidgets('D39: in edit mode the hint line shows whole below the header, '
        'and no tile moves when it goes', (tester) async {
      await _pump(tester);
      await holdTile(tester, DiaryTileIds.budget);

      final hint = tester.getRect(find.text(_hint));
      final budget = slotRect(tester, DiaryTileIds.budget);
      expect(hint.top, greaterThanOrEqualTo(_barBottom(tester)));
      expect(hint.bottom, lessThanOrEqualTo(budget.top));

      // Closes the menu, which lies over the week tile, then taps that tile.
      await tester.tapAt(budget.topLeft + const Offset(2, -2));
      await settle(tester);
      await tapTile(tester, DiaryTileIds.week);
      expect(find.text(_hint), findsNothing);
      expect(slotRect(tester, DiaryTileIds.budget), budget);

      await tapDone(tester);
      _expectGapOfTiles(tester);
    });
  });
}
