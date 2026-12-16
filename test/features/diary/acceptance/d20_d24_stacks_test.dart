// D20, D21, D22, D23, D24 of lib/features/diary/CRITERIA.md (#1061): making
// a stack, swiping it, views inside a stack, "Ausblenden" on a stack, the
// front tile after "Fertig".
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Text;
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

Finder get _stackSheet => find.byKey(TileEditKeys.stackSheet);
Finder get _addSheet => find.byKey(TileEditKeys.addSheet);

/// Selects the tile of [id] in edit mode (holds it first when edit mode is
/// off) and leaves its menu open.
Future<void> _select(WidgetTester tester, String id) async {
  if (!inEditMode()) {
    await holdTile(tester, id);
    return;
  }
  await tapTile(tester, id);
  if (!menuOpen(tester)) {
    await tapTile(tester, id);
  }
}

/// Whether the week card is the front tile of the stack slot [slot].
bool _weekInFront(WidgetTester tester, String slot) =>
    standsIn(tester, find.byKey(WeekCardKeys.card), tileSlot(slot));

void main() {
  group('D20', () {
    testWidgets('D20: "Stapel erstellen" lists the tiles that offer 4×1, '
        'shown and hidden, and not Tagesbudget, Essensliste, Tagesart', (
      tester,
    ) async {
      await dashboardDay().pumpDiary(tester);
      await _select(tester, DiaryTileIds.steps);

      await tapMenuAction(tester, TileMenuAction.createStack);

      expect(_stackSheet, findsOneWidget);
      Finder inSheet(String name) =>
          find.descendant(of: _stackSheet, matching: find.text(name));
      expect(inSheet('Stapel erstellen'), findsOneWidget);
      expect(inSheet('Wochenzielbalance'), findsOneWidget);
      expect(inSheet('Kalorien'), findsOneWidget);
      expect(inSheet('Tagesbudget'), findsNothing);
      expect(inSheet('Essensliste'), findsNothing);
      expect(inSheet('Tagesart'), findsNothing);
    });

    testWidgets('D20: picking "Wochenzielbalance" lays it on "Schritte" as '
        'the last tile, "Schritte" stays in front, and the menu then reads '
        '"Zum Stapel"', (tester) async {
      await dashboardDay().pumpDiary(tester);
      await _select(tester, DiaryTileIds.steps);
      await tapMenuAction(tester, TileMenuAction.createStack);

      await tester.tap(
        find.descendant(
          of: _stackSheet,
          matching: find.text('Wochenzielbalance'),
        ),
      );
      await settle(tester);

      expect(
        tileSlot(DiaryTileIds.week),
        findsNothing,
        reason: 'left its place',
      );
      expect(dotCount(tester, DiaryTileIds.steps), 2);
      expect(_weekInFront(tester, DiaryTileIds.steps), isFalse);
      expect(markedDot(tester, DiaryTileIds.steps), 0);

      await _select(tester, DiaryTileIds.steps);
      expect(menuActions(tester), contains(TileMenuAction.addToStack));
      expect(menuActions(tester), isNot(contains(TileMenuAction.createStack)));
      await tapMenuAction(tester, TileMenuAction.addToStack);
      expect(
        find.descendant(of: _stackSheet, matching: find.text('Zum Stapel')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: _stackSheet, matching: find.text('Kalorien')),
      );
      await settle(tester);

      expect(dotCount(tester, DiaryTileIds.steps), 3);
      final slot = slotRect(tester, DiaryTileIds.steps);
      await swipeSideways(tester, slot.center, -300);
      expect(
        _weekInFront(tester, DiaryTileIds.steps),
        isTrue,
        reason: 'second',
      );
      await swipeSideways(tester, slot.center, -300);
      expect(markedDot(tester, DiaryTileIds.steps), 2, reason: 'Kalorien last');
    });

    testWidgets('D20: Tagesbudget and Essensliste never offer a stack '
        'action', (tester) async {
      await dashboardDay().pumpDiary(tester);

      await holdTile(tester, DiaryTileIds.budget);
      expect(menuActions(tester), isNot(contains(TileMenuAction.createStack)));
      expect(menuActions(tester), isNot(contains(TileMenuAction.addToStack)));

      await _select(tester, DiaryTileIds.entries);
      expect(menuActions(tester), isNot(contains(TileMenuAction.createStack)));
      expect(menuActions(tester), isNot(contains(TileMenuAction.addToStack)));
    });
  });

  group('D21', () {
    Future<DiaryAcceptanceHarness> stack(WidgetTester tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.steps, stack: const [DiaryTileIds.week]),
          place(DiaryTileIds.entries),
        ],
      );
      await harness.pumpDiary(tester);
      return harness;
    }

    testWidgets('D21: a stack of two shows two dots, the first marked', (
      tester,
    ) async {
      await stack(tester);

      expect(dotCount(tester, DiaryTileIds.steps), 2);
      expect(markedDot(tester, DiaryTileIds.steps), 0);
    });

    testWidgets('D21: swiping the stack outside edit mode brings '
        '"Wochenzielbalance" in front and does not turn the day', (
      tester,
    ) async {
      await stack(tester);
      final slot = slotRect(tester, DiaryTileIds.steps);

      await swipeSideways(tester, slot.center, -300);

      expect(_weekInFront(tester, DiaryTileIds.steps), isTrue);
      expect(markedDot(tester, DiaryTileIds.steps), 1);
      expect(dayLabelLines(tester), ['Heute', 'Do, 19. Nov.']);
    });

    testWidgets('D21: swiping the stack in edit mode does the same', (
      tester,
    ) async {
      await stack(tester);
      await holdTile(tester, DiaryTileIds.budget);
      // D11: the budget tile's menu covers part of the stack; start the swipe
      // on a point of the stack that it does not cover.
      final from = pointOnTile(tester, DiaryTileIds.steps, inset: 40);

      await swipeSideways(tester, from, -300);

      expect(_weekInFront(tester, DiaryTileIds.steps), isTrue);
      expect(markedDot(tester, DiaryTileIds.steps), 1);
      expect(dayLabelLines(tester), ['Heute', 'Do, 19. Nov.']);
    });

    testWidgets('D21: the dots stand clear of the last line of the front '
        'tile', (tester) async {
      await stack(tester);

      for (var front = 0; front < 2; front += 1) {
        final slot = slotRect(tester, DiaryTileIds.steps);
        final dots = tester.getRect(
          find.descendant(
            of: tileSlot(DiaryTileIds.steps),
            matching: find.byKey(TileEditKeys.stackDots),
          ),
        );
        var lowest = slot.top;
        for (final element
            in find
                .descendant(
                  of: tileSlot(DiaryTileIds.steps),
                  matching: find.byType(Text),
                )
                .evaluate()) {
          final rect = tester.getRect(find.byWidget(element.widget).first);
          if (rect.center.dx >= slot.left &&
              rect.center.dx <= slot.right &&
              rect.top < dots.top) {
            lowest = lowest > rect.bottom ? lowest : rect.bottom;
          }
        }
        expect(
          lowest,
          lessThanOrEqualTo(dots.top + 0.5),
          reason: 'front $front',
        );
        await swipeSideways(tester, slot.center, -300);
      }
    });
  });

  group('D22', () {
    Future<DiaryAcceptanceHarness> weightWithKcal(WidgetTester tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(
            DiaryTileIds.weight,
            column: 0,
            stack: const [DiaryTileIds.kcal],
            stackModes: const {DiaryTileIds.kcal: DiaryTileModes.ring},
          ),
        ],
      );
      await harness.pumpHome(tester);
      return harness;
    }

    Finder sizeChoices() => find.byWidgetPredicate(
      (w) => (w.key?.toString() ?? '').contains('diary_dashboard_size_'),
    );

    testWidgets('D22: the front tile Kalorien offers its own views and no '
        'sizes', (tester) async {
      await weightWithKcal(tester);
      final slot = slotRect(tester, DiaryTileIds.weight);
      await holdTile(tester, DiaryTileIds.weight);
      await swipeSideways(tester, slot.center, -300);
      await _select(tester, DiaryTileIds.weight);
      expect(menuActions(tester), contains(TileMenuAction.view));

      await tapMenuAction(tester, TileMenuAction.view);

      final view = find.byKey(TileEditKeys.viewSheet);
      for (final label in ['Zahl', 'Balken', 'Ring']) {
        expect(
          find.descendant(of: view, matching: find.text(label)),
          findsOneWidget,
          reason: 'Kalorien offers "$label"',
        );
      }
      expect(
        sizeChoices(),
        findsNothing,
        reason: 'a tile on a stack: no sizes',
      );
    });

    testWidgets('D22: a view picked on Kalorien stays on Kalorien and '
        'Gewicht keeps its own, also after "Fertig" and a restart', (
      tester,
    ) async {
      final harness = await weightWithKcal(tester);
      final slot = slotRect(tester, DiaryTileIds.weight);
      await holdTile(tester, DiaryTileIds.weight);
      await swipeSideways(tester, slot.center, -300);
      await _select(tester, DiaryTileIds.weight);
      await tapMenuAction(tester, TileMenuAction.view);
      await tester.tap(
        find.descendant(
          of: find.byKey(TileEditKeys.viewSheet),
          matching: find.text('Balken'),
        ),
      );
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byKey(TileEditKeys.viewSheet),
          matching: find.text('Fertig'),
        ),
      );
      await settle(tester);

      await tapDone(tester);
      await harness.restartHome(tester);
      final again = slotRect(tester, DiaryTileIds.weight);
      await swipeSideways(tester, again.center, -300);
      await holdTile(tester, DiaryTileIds.weight);
      await tapMenuAction(tester, TileMenuAction.view);

      final selected = find.descendant(
        of: find.byKey(TileEditKeys.viewSheet),
        matching: find.byKey(TileEditKeys.viewSelected),
      );
      expect(selected, findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(DiaryDashboardKeys.mode(DiaryTileModes.bar)),
          matching: find.byKey(TileEditKeys.viewSelected),
        ),
        findsOneWidget,
        reason: 'Kalorien keeps "Balken"',
      );
    });

    testWidgets('D22: the bottom tile Gewicht in front offers its views '
        'and its sizes', (tester) async {
      await weightWithKcal(tester);
      await holdTile(tester, DiaryTileIds.weight);
      expect(menuActions(tester), contains(TileMenuAction.view));

      await tapMenuAction(tester, TileMenuAction.view);

      final view = find.byKey(TileEditKeys.viewSheet);
      expect(
        find.descendant(of: view, matching: find.text('Zahl')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: view, matching: find.text('Verlauf')),
        findsOneWidget,
      );
      expect(sizeChoices(), findsWidgets);
    });
  });

  group('D23', () {
    Future<DiaryAcceptanceHarness> threeStack(WidgetTester tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(
            DiaryTileIds.steps,
            stack: const [DiaryTileIds.week, DiaryTileIds.kcal],
          ),
          place(DiaryTileIds.entries),
        ],
      );
      await harness.pumpDiary(tester);
      return harness;
    }

    Future<void> twoOf(WidgetTester tester, String bottom, String top) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(bottom, stack: [top]),
          place(DiaryTileIds.entries),
        ],
      );
      await harness.pumpDiary(tester);
    }

    Future<void> openHiddenSheetHas(WidgetTester tester, String name) async {
      final plus = find.byKey(TileEditKeys.plusTile);
      await tester.ensureVisible(plus);
      await settle(tester);
      await tester.tap(plus);
      await settle(tester);
      expect(
        find.descendant(of: _addSheet, matching: find.text(name)),
        findsOneWidget,
        reason: '$name is listed in "Kachel hinzufügen"',
      );
    }

    testWidgets('D23: Schritte, Woche, Kalorien with Woche in front: Woche '
        'goes, the stack Schritte + Kalorien stays selected', (tester) async {
      await threeStack(tester);
      final slot = slotRect(tester, DiaryTileIds.steps);
      await swipeSideways(tester, slot.center, -300);
      await _select(tester, DiaryTileIds.steps);

      await tapMenuAction(tester, TileMenuAction.hide);

      expect(dotCount(tester, DiaryTileIds.steps), 2);
      expect(_weekInFront(tester, DiaryTileIds.steps), isFalse);
      expect(frameIn(DiaryTileIds.steps), findsOneWidget, reason: 'the stack');
      await openHiddenSheetHas(tester, 'Wochenzielbalance');
    });

    testWidgets('D23: Schritte, Woche, Kalorien with Schritte in front: '
        'Schritte goes, Woche + Kalorien stand in its place, Woche '
        'selected', (tester) async {
      await threeStack(tester);
      final place0 = slotRect(tester, DiaryTileIds.steps);
      await _select(tester, DiaryTileIds.steps);

      await tapMenuAction(tester, TileMenuAction.hide);

      expect(tileSlot(DiaryTileIds.steps), findsNothing);
      expect(dotCount(tester, DiaryTileIds.week), 2);
      expect(slotRect(tester, DiaryTileIds.week).top, closeTo(place0.top, 2));
      expect(frameIn(DiaryTileIds.week), findsOneWidget);
      await openHiddenSheetHas(tester, 'Schritte');
    });

    testWidgets('D23: Schritte, Woche with Woche in front: Schritte stays '
        'alone, no dots, selected', (tester) async {
      await twoOf(tester, DiaryTileIds.steps, DiaryTileIds.week);
      final slot = slotRect(tester, DiaryTileIds.steps);
      await swipeSideways(tester, slot.center, -300);
      await _select(tester, DiaryTileIds.steps);

      await tapMenuAction(tester, TileMenuAction.hide);

      expect(dotCount(tester, DiaryTileIds.steps), 0);
      expect(tileSlot(DiaryTileIds.steps), findsOneWidget);
      expect(frameIn(DiaryTileIds.steps), findsOneWidget);
      expect(_weekInFront(tester, DiaryTileIds.steps), isFalse);
      await openHiddenSheetHas(tester, 'Wochenzielbalance');
    });

    testWidgets('D23: Schritte, Woche with Schritte in front: Woche stays '
        'alone in the same place, no dots, selected', (tester) async {
      await twoOf(tester, DiaryTileIds.steps, DiaryTileIds.week);
      final place0 = slotRect(tester, DiaryTileIds.steps);
      await _select(tester, DiaryTileIds.steps);

      await tapMenuAction(tester, TileMenuAction.hide);

      expect(tileSlot(DiaryTileIds.steps), findsNothing);
      expect(tileSlot(DiaryTileIds.week), findsOneWidget);
      expect(dotCount(tester, DiaryTileIds.week), 0);
      expect(slotRect(tester, DiaryTileIds.week).top, closeTo(place0.top, 2));
      expect(frameIn(DiaryTileIds.week), findsOneWidget);
      await openHiddenSheetHas(tester, 'Schritte');
    });
  });

  group('D24', () {
    testWidgets('D24: a stack keeps its front tile when edit mode ends', (
      tester,
    ) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.steps, stack: const [DiaryTileIds.week]),
        ],
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.budget);
      final from = pointOnTile(tester, DiaryTileIds.steps, inset: 40);
      await swipeSideways(tester, from, -300);
      expect(_weekInFront(tester, DiaryTileIds.steps), isTrue);

      await leaveEditMode(tester);

      expect(inEditMode(), isFalse);
      expect(_weekInFront(tester, DiaryTileIds.steps), isTrue);
      expect(markedDot(tester, DiaryTileIds.steps), 1);
    });
  });
}
