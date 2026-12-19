// D6, D7, D8, D9, D28 of lib/features/diary/CRITERIA.md (#1061): the edit
// bar, "Zurücksetzen", no day turn in edit mode, the hint line, the back key.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';

import '../../../helpers/system_back_test_utils.dart';
import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

const _hint = 'Kachel antippen für Optionen · halten zum Verschieben';

void main() {
  group('D6', () {
    testWidgets('D6: the edit bar with "Zurücksetzen" left and "Fertig" '
        'right replaces the bottom navigation, and "Fertig" brings it back', (
      tester,
    ) async {
      await dashboardDay().pumpHome(tester);
      expect(find.byType(HomeBottomNavBar), findsOneWidget);

      await holdTile(tester, DiaryTileIds.steps);

      expect(find.byType(HomeBottomNavBar), findsNothing);
      final reset = tester.getRect(find.byKey(DiaryDashboardKeys.reset));
      final done = tester.getRect(find.byKey(DiaryDashboardKeys.done));
      expect(find.text('Zurücksetzen'), findsOneWidget);
      expect(find.text('Fertig'), findsOneWidget);
      expect(reset.center.dx, lessThan(done.center.dx));
      expect(done.bottom, greaterThan(1400), reason: 'at the screen bottom');
      expect(
        find.descendant(
          of: find.byKey(TileEditKeys.editBar),
          matching: find.byIcon(Icons.add),
        ),
        findsNothing,
        reason: 'no "+" in the edit bar',
      );

      await tapDone(tester);

      expect(inEditMode(), isFalse);
      expect(find.byType(HomeBottomNavBar), findsOneWidget);
      expect(menuOpen(tester), isFalse);
      expect(find.byKey(TileEditKeys.frame), findsNothing);
      expect(find.byKey(TileEditKeys.outline), findsNothing);
    });

    testWidgets('D6: a change made in edit mode is still there after '
        '"Fertig" and after a restart', (tester) async {
      final harness = dashboardDay();
      await harness.pumpHome(tester);
      await holdTile(tester, DiaryTileIds.steps);
      await tapMenuAction(tester, TileMenuAction.hide);
      expect(tileSlot(DiaryTileIds.steps), findsNothing);

      await tapDone(tester);
      expect(tileSlot(DiaryTileIds.steps), findsNothing);

      await harness.restartHome(tester);
      expect(tileSlot(DiaryTileIds.steps), findsNothing);
      expect(shownSlotIds(tester), [
        DiaryTileIds.budget,
        DiaryTileIds.week,
        DiaryTileIds.entries,
      ]);
    });
  });

  group('D7', () {
    testWidgets('D7: "Zurücksetzen" shows the layout of a never changed '
        'dashboard at once, stacks gone, and edit mode stays on', (
      tester,
    ) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.steps, stack: const [DiaryTileIds.week]),
        ],
        hidden: const [DiaryTileIds.entries],
      );
      await harness.pumpDiary(tester);
      expect(dotCount(tester, DiaryTileIds.steps), 2);
      await holdTile(tester, DiaryTileIds.budget);

      await tapReset(tester);
      await confirmReset(tester);

      expect(inEditMode(), isTrue);
      expect(shownSlotIds(tester), [
        DiaryTileIds.budget,
        DiaryTileIds.week,
        DiaryTileIds.steps,
        DiaryTileIds.entries,
      ]);
      expect(find.byKey(TileEditKeys.stackDots), findsNothing);
    });
  });

  group('D8', () {
    Future<DiaryAcceptanceHarness> weightLeft(WidgetTester tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
        hidden: const [DiaryTileIds.meals],
      );
      await harness.pumpDiary(tester);
      return harness;
    }

    testWidgets('D8: in edit mode a sideways swipe across a tile or beside '
        'a tile does not turn the day', (tester) async {
      await weightLeft(tester);
      await holdTile(tester, DiaryTileIds.steps);
      expect(dayLabelLines(tester), ['Heute', 'Do, 19. Nov.']);

      final steps = slotRect(tester, DiaryTileIds.steps);
      await swipeSideways(tester, steps.center, 300);
      expect(dayLabelLines(tester), ['Heute', 'Do, 19. Nov.']);
      await swipeSideways(tester, steps.center, -300);
      expect(dayLabelLines(tester), ['Heute', 'Do, 19. Nov.']);

      final weight = slotRect(tester, DiaryTileIds.weight);
      await swipeSideways(
        tester,
        Offset(weight.right + 120, weight.center.dy),
        300,
      );
      expect(dayLabelLines(tester), ['Heute', 'Do, 19. Nov.']);
      expect(inEditMode(), isTrue);
    });

    testWidgets('D8: in edit mode the header arrow changes the day and '
        'edit mode stays on', (tester) async {
      await weightLeft(tester);
      await holdTile(tester, DiaryTileIds.steps);

      await tester.tap(find.byKey(DiaryDayNavigatorKeys.previous));
      await settle(tester);

      expect(dayLabelLines(tester), ['Gestern', 'Mi, 18. Nov.']);
      expect(inEditMode(), isTrue);
    });

    testWidgets('D8: outside edit mode a swipe turns the day as before', (
      tester,
    ) async {
      await weightLeft(tester);

      final entries = slotRect(tester, DiaryTileIds.entries);
      await swipeSideways(tester, entries.center, 300);

      expect(dayLabelLines(tester), ['Gestern', 'Mi, 18. Nov.']);
    });
  });

  group('D9', () {
    testWidgets('D9: the hint line stands above the tiles on entering edit '
        'mode and goes once I tap another tile, for good until the app '
        'starts again', (tester) async {
      final harness = dashboardDay();
      await harness.pumpDiary(tester);

      await holdTile(tester, DiaryTileIds.steps);
      expect(find.text(_hint), findsOneWidget);
      expect(
        tester.getRect(find.text(_hint)).bottom,
        lessThanOrEqualTo(slotRect(tester, DiaryTileIds.budget).top + 1),
        reason: 'above the tiles',
      );

      await tapTile(tester, DiaryTileIds.week);
      expect(find.text(_hint), findsNothing);

      await leaveEditMode(tester);
      await holdTile(tester, DiaryTileIds.week);
      expect(find.text(_hint), findsNothing);

      await leaveEditMode(tester);
      await harness.restart(tester);
      await holdTile(tester, DiaryTileIds.week);
      expect(find.text(_hint), findsOneWidget, reason: 'after a new start');
    });
  });

  group('D28', () {
    testWidgets('D28: the back key ends edit mode like "Fertig" and the app '
        'stays open on the diary', (tester) async {
      await dashboardDay().pumpHome(tester);
      await holdTile(tester, DiaryTileIds.steps);
      expect(inEditMode(), isTrue);

      await pressSystemBack(tester);
      await settle(tester);

      expect(inEditMode(), isFalse);
      expect(find.byType(HomeBottomNavBar), findsOneWidget);
      expect(find.byKey(TileEditKeys.frame), findsNothing);
      expect(menuOpen(tester), isFalse);
      expect(dayLabelLines(tester), ['Heute', 'Do, 19. Nov.']);
      expect(tileSlot(DiaryTileIds.budget), findsOneWidget);
    });
  });
}
