// D25, D26, D27 of lib/features/diary/CRITERIA.md (#1061): the size
// standard, the caption beside the number, and "Einstellungen" of the tiles.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

const _stepsMenu = ValueKey<String>('diary-steps-menu');
const _stepsShow = ValueKey<String>('diary-steps-menu-show');

DiaryTileSpec _spec(String id) =>
    diaryDashboardTileSpecs.firstWhere((s) => s.id == id);

void main() {
  group('D25', () {
    test('D25: Wochenzielbalance and Schritte offer 4×1 only', () {
      expect(_spec(DiaryTileIds.week).sizes, [DiaryTileSize.s4x1]);
      expect(_spec(DiaryTileIds.steps).sizes, [DiaryTileSize.s4x1]);
      expect(_spec(DiaryTileIds.week).defaultSize, DiaryTileSize.s4x1);
      expect(_spec(DiaryTileIds.steps).defaultSize, DiaryTileSize.s4x1);
    });

    test('D25: no tile offers 3×1', () {
      for (final spec in diaryDashboardTileSpecs) {
        for (final size in spec.sizes) {
          expect(
            size.columns,
            isNot(3),
            reason: '${spec.id} offers ${size.columns}×${size.rows}',
          );
        }
      }
    });

    testWidgets('D25: week and steps stand as full-width rows lower than a '
        'cell is wide, with their content inside', (tester) async {
      await dashboardDay().pumpDiary(tester);

      for (final id in [DiaryTileIds.week, DiaryTileIds.steps]) {
        final slot = slotRect(tester, id);
        final cell = slot.width / 4;
        expect(slot.height, lessThan(cell), reason: '${tileNames[id]} 4×1');
        for (final element
            in find
                .descendant(of: tileSlot(id), matching: find.byType(Text))
                .evaluate()) {
          final rect = tester.getRect(find.byWidget(element.widget).first);
          expect(
            slot.inflate(1).contains(rect.topLeft) &&
                slot.inflate(1).contains(rect.bottomRight),
            isTrue,
            reason: 'a text of ${tileNames[id]} is cut off: $rect in $slot',
          );
        }
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('D25: a half-width tile is lower than a cell is wide too '
        '(D-Q1, as in the prototype)', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
      );
      await harness.pumpDiary(tester);

      final weight = slotRect(tester, DiaryTileIds.weight);
      expect(weight.height, lessThan(weight.width / 2));
    });
  });

  group('D26', () {
    Future<DiaryAcceptanceHarness> kcalTile(
      WidgetTester tester,
      DiaryTileSize size,
    ) async {
      final harness = DiaryAcceptanceHarness(
        now: morningOf(runDay(3)),
        eaten: {runDay(3): 1300},
      );
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.kcal, size: size, mode: DiaryTileModes.number),
        ],
      );
      await harness.pumpDiary(tester);
      // A phone's width (400 logical pixels): a row is then too low for a
      // caption line under the number.
      tester.view.physicalSize = const Size(1000, 4000);
      await settle(tester);
      return harness;
    }

    testWidgets('D26: Kalorien 4×1 "Zahl" shows "900" with "kcal übrig" '
        'beside it in one line', (tester) async {
      await kcalTile(tester, DiaryTileSize.s4x1);

      final number = find.descendant(
        of: tileSlot(DiaryTileIds.kcal),
        matching: find.text('900'),
      );
      final caption = find.descendant(
        of: tileSlot(DiaryTileIds.kcal),
        matching: find.text('kcal übrig'),
      );
      expect(number, findsOneWidget);
      expect(caption, findsOneWidget);
      final n = tester.getRect(number);
      final c = tester.getRect(caption);
      expect(
        c.left >= n.right - 1 || c.right <= n.left + 1,
        isTrue,
        reason: 'beside the number, not over or under it',
      );
      expect(
        (c.center.dy - n.center.dy).abs(),
        lessThan(n.height / 2),
        reason: 'one line',
      );
    });

    testWidgets('D26: Kalorien 2×1 "Zahl" shows "900" without a caption', (
      tester,
    ) async {
      await kcalTile(tester, DiaryTileSize.s2x1);

      final slot = tileSlot(DiaryTileIds.kcal);
      expect(
        find.descendant(of: slot, matching: find.text('900')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: slot, matching: find.textContaining('kcal')),
        findsNothing,
        reason: 'no caption, and no caption cut off with "…"',
      );
      expect(
        find.descendant(of: slot, matching: find.textContaining('…')),
        findsNothing,
      );
    });
  });

  group('D27', () {
    testWidgets('D27: Tagesbudget "Einstellungen" opens the budget '
        'settings headed "Tagesbudget"', (tester) async {
      await dashboardDay().pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.budget);

      await tapMenuAction(tester, TileMenuAction.settings);

      expect(find.byKey(DiaryBudgetCardKeys.menu), findsOneWidget);
      expect(
        find.descendant(of: openSheet, matching: find.text('Tagesbudget')),
        findsOneWidget,
        reason: 'the sheet is headed with the tile name',
      );
    });

    testWidgets('D27: Schritte "Einstellungen" opens the steps settings '
        'headed "Schritte"', (tester) async {
      await dashboardDay().pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.steps);

      await tapMenuAction(tester, TileMenuAction.settings);

      expect(find.byKey(_stepsMenu), findsOneWidget);
      expect(
        find.descendant(of: openSheet, matching: find.text('Schritte')),
        findsOneWidget,
        reason: 'the sheet is headed with the tile name',
      );
    });

    testWidgets('D27: Wochenzielbalance "Einstellungen" opens the three '
        'modes without the line "Später ändern"', (tester) async {
      await dashboardDay().pumpDiary(tester);

      await openWeekCardMenu(tester);

      expect(find.byKey(WeekCardKeys.menu), findsOneWidget);
      expect(
        find.descendant(
          of: openSheet,
          matching: find.text('Wochenzielbalance'),
        ),
        findsOneWidget,
        reason: 'the sheet is headed with the tile name',
      );
      for (final mode in WeekBalanceMode.values) {
        expect(find.byKey(WeekCardKeys.modeOption(mode)), findsOneWidget);
      }
      expect(find.text('Später ändern: in den Einstellungen.'), findsNothing);
    });

    testWidgets('D27: "Aus" in the week settings: in edit mode the tile '
        'keeps its place with only its name, outside it takes no room', (
      tester,
    ) async {
      await dashboardDay().pumpDiary(tester);
      final before = slotRect(tester, DiaryTileIds.week);
      await openWeekCardMenu(tester);

      await pickMode(tester, WeekBalanceMode.off);

      expect(
        find.byKey(WeekCardKeys.menu),
        findsNothing,
        reason: 'sheet closed',
      );
      expect(inEditMode(), isTrue);
      final week = tileSlot(DiaryTileIds.week);
      expect(week, findsOneWidget, reason: 'keeps its place in edit mode');
      expect(slotRect(tester, DiaryTileIds.week).height, greaterThan(0));
      expect(
        slotRect(tester, DiaryTileIds.week).top,
        greaterThanOrEqualTo(slotRect(tester, DiaryTileIds.budget).bottom - 1),
      );
      expect(
        slotRect(tester, DiaryTileIds.week).bottom,
        lessThanOrEqualTo(slotRect(tester, DiaryTileIds.steps).top + 1),
      );
      expect(find.byKey(WeekCardKeys.card), findsNothing);
      expect(
        find.descendant(of: week, matching: find.text('Wochenzielbalance')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: week, matching: find.byKey(WeekCardKeys.day(0))),
        findsNothing,
      );
      expect(before.height, greaterThan(0));

      await leaveEditMode(tester);
      expect(
        tileSlot(DiaryTileIds.week).evaluate().isEmpty ||
            slotRect(tester, DiaryTileIds.week).height == 0,
        isTrue,
        reason: 'outside edit mode it takes no room',
      );
    });

    testWidgets('D27: with "Schritte im Tagebuch" off, the steps tile keeps '
        'its place with only its name in edit mode and takes no room '
        'outside it', (tester) async {
      await dashboardDay().pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.steps);
      await tapMenuAction(tester, TileMenuAction.settings);
      final show = find.byKey(_stepsShow);
      expect(show, findsOneWidget);

      await tester.tap(show);
      await settle(tester);
      if (find.byKey(_stepsMenu).evaluate().isNotEmpty) {
        await tester.tapAt(const Offset(10, 10));
        await settle(tester);
      }

      expect(inEditMode(), isTrue);
      final steps = tileSlot(DiaryTileIds.steps);
      expect(steps, findsOneWidget);
      expect(slotRect(tester, DiaryTileIds.steps).height, greaterThan(0));
      expect(
        find.descendant(of: steps, matching: find.textContaining('Schritte')),
        findsOneWidget,
        reason: 'only its name',
      );
      expect(
        find.descendant(of: steps, matching: find.textContaining('8.432')),
        findsNothing,
      );

      await leaveEditMode(tester);
      expect(
        tileSlot(DiaryTileIds.steps).evaluate().isEmpty ||
            slotRect(tester, DiaryTileIds.steps).height == 0,
        isTrue,
        reason: 'outside edit mode it takes no room',
      );
    });
  });
}
