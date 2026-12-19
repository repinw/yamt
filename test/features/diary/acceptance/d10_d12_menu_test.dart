// D10, D11, D12 of lib/features/diary/CRITERIA.md (#1061): the selected tile
// with its frame and menu, where the menu sits, and how taps move it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BottomSheet;
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

const _stepsMenu = ValueKey<String>('diary-steps-menu');

Future<DiaryAcceptanceHarness> _pump(
  WidgetTester tester,
  List<DiaryTilePlacement>? tiles, {
  List<String> hidden = const [],
}) async {
  final harness = dashboardDay();
  if (tiles != null) {
    await saveLayout(harness, tiles: tiles, hidden: hidden);
  }
  await harness.pumpDiary(tester);
  return harness;
}

void main() {
  group('D10', () {
    Future<void> expectMenu(
      WidgetTester tester,
      String slot,
      String title,
      List<TileMenuAction> actions,
    ) async {
      await holdTile(tester, slot);
      expect(menuOpen(tester), isTrue);
      expect(menuTitled(tester, title), isTrue, reason: 'title "$title"');
      expect(menuActions(tester), actions);
    }

    testWidgets('D10: Tagesbudget offers Einstellungen, Ausblenden', (
      tester,
    ) async {
      await _pump(tester, null);
      await expectMenu(tester, DiaryTileIds.budget, 'Tagesbudget', [
        TileMenuAction.settings,
        TileMenuAction.hide,
      ]);
    });

    testWidgets('D10: Wochenzielbalance without a stack offers '
        'Einstellungen, Stapel erstellen, Ausblenden', (tester) async {
      await _pump(tester, null);
      await expectMenu(tester, DiaryTileIds.week, 'Wochenzielbalance', [
        TileMenuAction.settings,
        TileMenuAction.createStack,
        TileMenuAction.hide,
      ]);
    });

    testWidgets('D10: a stack Schritte + Woche with Schritte in front '
        'offers Einstellungen, Zum Stapel, Ausblenden', (tester) async {
      await _pump(tester, [
        place(DiaryTileIds.budget),
        place(DiaryTileIds.steps, stack: const [DiaryTileIds.week]),
        place(DiaryTileIds.entries),
      ]);
      await expectMenu(tester, DiaryTileIds.steps, 'Schritte', [
        TileMenuAction.settings,
        TileMenuAction.addToStack,
        TileMenuAction.hide,
      ]);
    });

    testWidgets('D10: Essensliste offers Ansicht, Ausblenden (since #1015 '
        'step 2 it has more than one view, M1)', (tester) async {
      await _pump(tester, null);
      await expectMenu(tester, DiaryTileIds.entries, 'Essensliste', [
        TileMenuAction.view,
        TileMenuAction.hide,
      ]);
    });

    testWidgets('D10: Gewicht 2×1 offers Ansicht, Einstellungen, '
        'Stapel erstellen, Ausblenden', (tester) async {
      await _pump(
        tester,
        [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
        hidden: const [DiaryTileIds.kcal],
      );
      await expectMenu(tester, DiaryTileIds.weight, 'Gewicht', [
        TileMenuAction.view,
        TileMenuAction.settings,
        TileMenuAction.createStack,
        TileMenuAction.hide,
      ]);
    });

    testWidgets('D10: the menu card carries the key of the contract', (
      tester,
    ) async {
      await _pump(tester, null);

      await holdTile(tester, DiaryTileIds.week);

      expect(find.byKey(TileEditKeys.menu), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(TileEditKeys.menu),
          matching: find.text('Wochenzielbalance'),
        ),
        findsOneWidget,
        reason: 'the title is inside the card',
      );
    });

    testWidgets('D10: every tile has a thin outline, only the selected one '
        'has a frame, and no tile has buttons of its own', (tester) async {
      await _pump(tester, null);
      expect(find.byKey(TileEditKeys.outline), findsNothing);

      await holdTile(tester, DiaryTileIds.week);

      for (final id in shownSlotIds(tester)) {
        expect(
          find.descendant(
            of: tileSlot(id),
            matching: find.byKey(TileEditKeys.outline),
          ),
          findsOneWidget,
          reason: 'outline on ${tileNames[id]}',
        );
        expect(
          frameIn(id),
          id == DiaryTileIds.week ? findsOneWidget : findsNothing,
        );
        for (final word in ['Ausblenden', 'Einstellungen']) {
          expect(
            find.descendant(of: tileSlot(id), matching: find.text(word)),
            findsNothing,
            reason: 'no "$word" button of its own on ${tileNames[id]}',
          );
        }
      }
    });

    testWidgets('D10: the frame has four thick corners on a tile with more '
        'than one size and none on a tile with one size', (tester) async {
      await _pump(
        tester,
        [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
        hidden: const [DiaryTileIds.kcal],
      );

      await holdTile(tester, DiaryTileIds.weight);
      for (var i = 0; i < 4; i += 1) {
        expect(
          find.descendant(
            of: frameIn(DiaryTileIds.weight),
            matching: find.byKey(TileEditKeys.frameCorner(i)),
          ),
          findsOneWidget,
          reason: 'corner $i of Gewicht',
        );
      }
      final frame = tester.getRect(frameIn(DiaryTileIds.weight));
      final tile = slotRect(tester, DiaryTileIds.weight);
      expect(frame.left, lessThan(tile.left));
      expect(frame.top, lessThan(tile.top));
      expect(frame.right, greaterThan(tile.right));

      await tapTile(tester, DiaryTileIds.week);
      for (var i = 0; i < 4; i += 1) {
        expect(find.byKey(TileEditKeys.frameCorner(i)), findsNothing);
      }
      expect(frameIn(DiaryTileIds.week), findsOneWidget);
    });

    testWidgets('D10: "Ausblenden" looks like the other actions, not greyed '
        'out', (tester) async {
      await _pump(tester, null);
      await holdTile(tester, DiaryTileIds.week);

      Finder word(TileMenuAction a) => find.text(a.label);
      final hide = word(TileMenuAction.hide);
      final settings = word(TileMenuAction.settings);
      expect(textColorOf(tester, hide), textColorOf(tester, settings));
      expect(effectiveOpacity(tester, hide), 1);
      expect(effectiveOpacity(tester, settings), 1);
    });

    testWidgets('D10: "Einstellungen" opens the sheet of the tile, headed '
        'with its name', (tester) async {
      await _pump(tester, null);

      await holdTile(tester, DiaryTileIds.budget);
      await tapMenuAction(tester, TileMenuAction.settings);
      expect(find.byKey(DiaryBudgetCardKeys.menu), findsOneWidget);
      expect(
        find.descendant(of: openSheet, matching: find.text('Tagesbudget')),
        findsOneWidget,
      );

      await tester.tapAt(const Offset(10, 10));
      await settle(tester);
      await tapTile(tester, DiaryTileIds.steps);
      if (!menuOpen(tester)) {
        await tapTile(tester, DiaryTileIds.steps);
      }
      await tapMenuAction(tester, TileMenuAction.settings);
      expect(find.byKey(_stepsMenu), findsOneWidget);
      expect(
        find.descendant(of: openSheet, matching: find.text('Schritte')),
        findsOneWidget,
      );
    });

    testWidgets('D10: "Stapel erstellen" opens the list of D20 and '
        '"Ansicht" opens the tile alone with its views and "Fertig"', (
      tester,
    ) async {
      await _pump(
        tester,
        [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
        hidden: const [DiaryTileIds.kcal],
      );

      await holdTile(tester, DiaryTileIds.weight);
      await tapMenuAction(tester, TileMenuAction.view);
      final view = find.byKey(TileEditKeys.viewSheet);
      expect(view, findsOneWidget);
      expect(
        find.descendant(of: view, matching: find.text('Fertig')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: view, matching: find.text('Zahl')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: view, matching: find.text('Verlauf')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: view, matching: find.text('Fertig')),
      );
      await settle(tester);
      expect(find.byKey(TileEditKeys.viewSheet), findsNothing);

      await tapTile(tester, DiaryTileIds.weight);
      if (!menuOpen(tester)) {
        await tapTile(tester, DiaryTileIds.weight);
      }
      await tapMenuAction(tester, TileMenuAction.createStack);
      expect(find.byKey(TileEditKeys.stackSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(TileEditKeys.stackSheet),
          matching: find.text('Stapel erstellen'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('D10: "Ausblenden" opens nothing and the tile goes', (
      tester,
    ) async {
      await _pump(tester, null);
      await holdTile(tester, DiaryTileIds.week);

      await tapMenuAction(tester, TileMenuAction.hide);

      expect(tileSlot(DiaryTileIds.week), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byKey(TileEditKeys.stackSheet), findsNothing);
    });
  });

  group('D11', () {
    final layout = [
      place(DiaryTileIds.budget),
      place(DiaryTileIds.steps),
      place(DiaryTileIds.weight),
    ];

    // The tall dashboard in a short phone: tiles can be scrolled to either
    // half of the visible page.
    final scrollLayout = [
      place(DiaryTileIds.budget),
      place(DiaryTileIds.week),
      place(DiaryTileIds.steps),
      place(DiaryTileIds.weight),
      place(DiaryTileIds.macros, size: DiaryTileSize.s4x2),
      place(DiaryTileIds.meals, size: DiaryTileSize.s4x2),
      place(DiaryTileIds.entries),
    ];

    Rect band(WidgetTester tester) {
      final header = tester.getRect(find.byKey(DiaryDayNavigatorKeys.label));
      final bar = tester.getRect(find.byKey(TileEditKeys.editBar));
      return Rect.fromLTRB(0, header.bottom, 10000, bar.top);
    }

    /// Scrolls the page so that the centre of [id] stands at [y], then taps
    /// the tile so that its menu opens (D12) with the page as it is.
    Future<void> selectAt(WidgetTester tester, String id, double y) async {
      final scrollable = find
          .byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical)
          .first;
      final position = tester.state<ScrollableState>(scrollable).position;
      final shift = slotRect(tester, id).center.dy - y;
      position.jumpTo(
        (position.pixels + shift).clamp(0, position.maxScrollExtent),
      );
      await settle(tester);
      expect(
        slotRect(tester, id).center.dy,
        closeTo(y, 1),
        reason: 'the page could be scrolled so that $id stands at $y',
      );
      await tapTile(tester, id);
      if (!menuTitled(tester, tileNames[id]!)) {
        await tapTile(tester, id);
      }
      expect(menuTitled(tester, tileNames[id]!), isTrue);
    }

    Future<void> shortPhone(WidgetTester tester) async {
      await _pump(tester, scrollLayout, hidden: const [DiaryTileIds.kcal]);
      tester.view.physicalSize = const Size(1400, 1700);
      await settle(tester);
      await holdTile(tester, DiaryTileIds.budget);
    }

    void expectArrowUp(WidgetTester tester, Rect menu, Rect tile) {
      final arrow = tester.getRect(find.byKey(TileEditKeys.menuArrow));
      expect(arrow.center.dy, lessThan(menu.center.dy), reason: 'points up');
      expect(arrow.center.dx, inInclusiveRange(tile.left, tile.right));
    }

    void expectArrowDown(WidgetTester tester, Rect menu, Rect tile) {
      final arrow = tester.getRect(find.byKey(TileEditKeys.menuArrow));
      expect(
        arrow.center.dy,
        greaterThan(menu.center.dy),
        reason: 'points down',
      );
      expect(arrow.center.dx, inInclusiveRange(tile.left, tile.right));
    }

    void expectNoCorner(WidgetTester tester, Rect menu) {
      for (final corner
          in find
              .byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key! as ValueKey<String>).value.startsWith(
                      'diary-tile-frame-corner-',
                    ),
              )
              .evaluate()) {
        final rect = tester.getRect(find.byWidget(corner.widget));
        expect(menu.overlaps(rect.deflate(1)), isFalse, reason: 'corner free');
      }
    }

    void expectInsidePage(WidgetTester tester, Rect menu) {
      final dash = dashboardRect(tester);
      final page = band(tester);
      expect(menu.left, greaterThanOrEqualTo(dash.left - 1));
      expect(menu.right, lessThanOrEqualTo(dash.right + 1));
      expect(menu.top, greaterThanOrEqualTo(page.top - 1));
      expect(menu.bottom, lessThanOrEqualTo(page.bottom + 1));
    }

    testWidgets('D11: a tile in the upper half: the menu stands below it, '
        'its arrow points up at it, it is drawn over the tiles below and '
        'no tile moves', (tester) async {
      await _pump(tester, layout, hidden: const [DiaryTileIds.kcal]);
      await holdTile(tester, DiaryTileIds.steps);
      final tileRects = {
        for (final id in shownSlotIds(tester)) id: slotRect(tester, id),
      };

      final menu = menuRect(tester);
      final steps = tileRects[DiaryTileIds.steps]!;
      final weight = tileRects[DiaryTileIds.weight]!;
      expect(menu.top, greaterThanOrEqualTo(steps.bottom - 1));
      expectArrowUp(tester, menu, steps);
      expect(
        menu.overlaps(weight.deflate(1)),
        isTrue,
        reason: 'the menu is drawn over the tile below it',
      );

      // Closing and opening it again moves no tile.
      final beside = Offset(dashboardRect(tester).right - 6, weight.center.dy);
      expect(menu.inflate(2).contains(beside), isFalse);
      await tester.tapAt(beside);
      await settle(tester);
      expect(menuOpen(tester), isFalse);
      for (final id in tileRects.keys) {
        expect(slotRect(tester, id), tileRects[id], reason: '$id on close');
      }
      await tapTile(tester, DiaryTileIds.steps);
      expect(menuOpen(tester), isTrue);
      for (final id in tileRects.keys) {
        expect(slotRect(tester, id), tileRects[id], reason: '$id on open');
      }
      await tapTile(tester, DiaryTileIds.weight);
      expect(menuTitled(tester, 'Gewicht'), isTrue);
      for (final id in tileRects.keys) {
        expect(slotRect(tester, id), tileRects[id], reason: '$id on move');
      }
    });

    testWidgets('D11: Tagesbudget at the top of the page: the menu stands '
        'below it', (tester) async {
      await _pump(tester, null);
      await holdTile(tester, DiaryTileIds.budget);

      final menu = menuRect(tester);
      final budget = slotRect(tester, DiaryTileIds.budget);
      expect(menu.top, greaterThanOrEqualTo(budget.bottom - 1));
      expectArrowUp(tester, menu, budget);
    });

    testWidgets('D11: a tile in the lower half (just above the edit bar): '
        'the menu stands above it, the arrow points down, it covers the '
        'tile above and nothing of its own tile or corners', (tester) async {
      await shortPhone(tester);
      final page = band(tester);
      await selectAt(tester, DiaryTileIds.weight, page.bottom - 80);

      final menu = menuRect(tester);
      final weight = slotRect(tester, DiaryTileIds.weight);
      final steps = slotRect(tester, DiaryTileIds.steps);
      expect(menu.bottom, lessThanOrEqualTo(weight.top + 1));
      expectArrowDown(tester, menu, weight);
      expect(
        menu.overlaps(steps.deflate(1)),
        isTrue,
        reason: 'over the tile above',
      );
      expectNoCorner(tester, menu);
      expectInsidePage(tester, menu);
    });

    testWidgets('D11: the same tile scrolled to just below the page '
        'header: the menu stands below it', (tester) async {
      await shortPhone(tester);
      final page = band(tester);
      await selectAt(tester, DiaryTileIds.weight, page.top + 80);

      final menu = menuRect(tester);
      final weight = slotRect(tester, DiaryTileIds.weight);
      expect(menu.top, greaterThanOrEqualTo(weight.bottom - 1));
      expectArrowUp(tester, menu, weight);
      expectNoCorner(tester, menu);
      expectInsidePage(tester, menu);
    });

    testWidgets('D11: a centre just above the middle of the visible page: '
        'below; just under the middle: above', (tester) async {
      await shortPhone(tester);
      final page = band(tester);
      final middle = (page.top + page.bottom) / 2;

      await selectAt(tester, DiaryTileIds.weight, middle - 4);
      var menu = menuRect(tester);
      var weight = slotRect(tester, DiaryTileIds.weight);
      expect(
        menu.top,
        greaterThanOrEqualTo(weight.bottom - 1),
        reason: 'above middle',
      );

      await selectAt(tester, DiaryTileIds.weight, middle + 4);
      menu = menuRect(tester);
      weight = slotRect(tester, DiaryTileIds.weight);
      expect(
        menu.bottom,
        lessThanOrEqualTo(weight.top + 1),
        reason: 'below middle',
      );
    });

    testWidgets('D11: a tile so tall that the menu does not fit on its '
        'side: the menu stays fully visible and covers neither the tile '
        'nor its corners', (tester) async {
      await shortPhone(tester);
      await tapTile(tester, DiaryTileIds.macros);
      if (!menuTitled(tester, 'Nährwerte')) {
        await tapTile(tester, DiaryTileIds.macros);
      }

      final menu = menuRect(tester);
      expectInsidePage(tester, menu);
      expect(
        menu.overlaps(slotRect(tester, DiaryTileIds.macros).deflate(1)),
        isFalse,
        reason: 'not over its own tile',
      );
      expectNoCorner(tester, menu);
    });

    testWidgets('D11: the menu of a tile covers none of the four resize '
        'corners', (tester) async {
      await _pump(tester, layout, hidden: const [DiaryTileIds.kcal]);
      await holdTile(tester, DiaryTileIds.weight);

      final menu = menuRect(tester);
      for (var i = 0; i < 4; i += 1) {
        final corner = tester.getRect(find.byKey(TileEditKeys.frameCorner(i)));
        expect(
          menu.overlaps(corner.deflate(1)),
          isFalse,
          reason: 'corner $i is free',
        );
      }
    });

    testWidgets('D11: for the last tile and for a half-width tile at the '
        'right edge the menu stays inside the dashboard width', (tester) async {
      await _pump(
        tester,
        [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.weight, column: 2),
          place(DiaryTileIds.entries),
        ],
        hidden: const [DiaryTileIds.kcal],
      );
      final dash = dashboardRect(tester);

      await holdTile(tester, DiaryTileIds.weight);
      var menu = menuRect(tester);
      expect(menu.left, greaterThanOrEqualTo(dash.left - 1));
      expect(menu.right, lessThanOrEqualTo(dash.right + 1));

      await tapTile(tester, DiaryTileIds.entries);
      menu = menuRect(tester);
      expect(menu.left, greaterThanOrEqualTo(dash.left - 1));
      expect(menu.right, lessThanOrEqualTo(dash.right + 1));
      expect(
        menu.overlaps(slotRect(tester, DiaryTileIds.entries).deflate(1)),
        isFalse,
      );
    });

    Finder dimIn(Finder of) =>
        find.descendant(of: of, matching: find.byKey(TileEditKeys.dim));

    testWidgets('D11: while the menu is open every other tile and the "+" '
        'tile are dimmed; the selected tile, frame, menu, edit bar and '
        'header are not', (tester) async {
      await _pump(tester, layout, hidden: const [DiaryTileIds.kcal]);
      await holdTile(tester, DiaryTileIds.steps);

      for (final id in shownSlotIds(tester)) {
        expect(
          dimIn(tileSlot(id)),
          id == DiaryTileIds.steps ? findsNothing : findsOneWidget,
          reason: 'dim on ${tileNames[id]}',
        );
        if (id != DiaryTileIds.steps) {
          final dim = tester.getRect(dimIn(tileSlot(id)));
          final slot = slotRect(tester, id);
          expect(dim.contains(slot.topLeft + const Offset(2, 2)), isTrue);
          expect(dim.contains(slot.bottomRight - const Offset(2, 2)), isTrue);
        }
      }
      expect(dimIn(find.byKey(TileEditKeys.plusTile)), findsOneWidget);
      expect(dimIn(find.byKey(TileEditKeys.menu)), findsNothing);
      expect(dimIn(find.byKey(TileEditKeys.editBar)), findsNothing);
      expect(dimIn(find.byKey(DiaryDayNavigatorKeys.label)), findsNothing);
      expect(frameIn(DiaryTileIds.steps), findsOneWidget);
      // D2 sorts week and entries into the saved layout: 4 other tiles + "+".
      expect(shownSlotIds(tester), hasLength(5));
      expect(find.byKey(TileEditKeys.dim), findsNWidgets(5));
    });

    testWidgets('D11: the menu closed: nothing is dimmed, also while the '
        'tile stays selected', (tester) async {
      await _pump(tester, layout, hidden: const [DiaryTileIds.kcal]);
      await holdTile(tester, DiaryTileIds.steps);
      final weight = slotRect(tester, DiaryTileIds.weight);

      await tester.tapAt(
        Offset(dashboardRect(tester).right - 6, weight.center.dy),
      );
      await settle(tester);

      expect(menuOpen(tester), isFalse);
      expect(frameIn(DiaryTileIds.steps), findsOneWidget);
      expect(find.byKey(TileEditKeys.dim), findsNothing);
    });

    testWidgets('D11: a tap on a dimmed tile moves the menu there: that '
        'tile is not dimmed, the one it left is', (tester) async {
      await _pump(tester, layout, hidden: const [DiaryTileIds.kcal]);
      await holdTile(tester, DiaryTileIds.steps);

      await tapTile(tester, DiaryTileIds.weight);

      expect(menuTitled(tester, 'Gewicht'), isTrue);
      expect(dimIn(tileSlot(DiaryTileIds.weight)), findsNothing);
      expect(dimIn(tileSlot(DiaryTileIds.steps)), findsOneWidget);
      expect(dimIn(tileSlot(DiaryTileIds.budget)), findsOneWidget);
    });

    testWidgets('D11: no dimming outside edit mode', (tester) async {
      await _pump(tester, layout, hidden: const [DiaryTileIds.kcal]);
      await holdTile(tester, DiaryTileIds.steps);
      await tapDone(tester);

      expect(find.byKey(TileEditKeys.dim), findsNothing);
    });
  });

  group('D12', () {
    final layout = [
      place(DiaryTileIds.budget),
      place(DiaryTileIds.steps),
      place(DiaryTileIds.weight),
    ];

    Future<void> setUp(WidgetTester tester) async {
      await _pump(tester, layout, hidden: const [DiaryTileIds.kcal]);
      await holdTile(tester, DiaryTileIds.steps);
      expect(menuTitled(tester, 'Schritte'), isTrue);
    }

    testWidgets('D12: a tap on empty space beside the menu and the tiles '
        'closes the menu, the tile stays selected', (tester) async {
      await setUp(tester);
      final weight = slotRect(tester, DiaryTileIds.weight);
      final beside = Offset(dashboardRect(tester).right - 6, weight.center.dy);
      expect(menuRect(tester).inflate(2).contains(beside), isFalse);

      await tester.tapAt(beside);
      await settle(tester);

      expect(menuOpen(tester), isFalse);
      expect(frameIn(DiaryTileIds.steps), findsOneWidget);
    });

    testWidgets('D12: a tap on another tile opens the menu there', (
      tester,
    ) async {
      await setUp(tester);

      await tapTile(tester, DiaryTileIds.weight);

      expect(menuTitled(tester, 'Gewicht'), isTrue);
      expect(menuTitled(tester, 'Schritte'), isFalse);
    });

    testWidgets('D12: a tap on the selected tile closes its menu, one more '
        'tap opens it again', (tester) async {
      await setUp(tester);

      await tapTile(tester, DiaryTileIds.steps);
      expect(menuOpen(tester), isFalse);
      expect(frameIn(DiaryTileIds.steps), findsOneWidget);

      await tapTile(tester, DiaryTileIds.steps);
      expect(menuTitled(tester, 'Schritte'), isTrue);
    });

    testWidgets('D12: holding the selected tile and moving it closes the '
        'menu once it moves; the tile stays selected', (tester) async {
      await setUp(tester);
      final steps = slotRect(tester, DiaryTileIds.steps);

      final gesture = await tester.startGesture(steps.center);
      await tester.pump(const Duration(milliseconds: 700));
      for (var i = 0; i < 6; i += 1) {
        await gesture.moveBy(const Offset(0, 14));
        await tester.pump(const Duration(milliseconds: 40));
      }
      expect(menuOpen(tester), isFalse, reason: 'it moves');
      await gesture.up();
      await settle(tester);

      expect(frameIn(DiaryTileIds.steps), findsOneWidget);
    });

    testWidgets('D12: holding another tile briefly without moving opens '
        'its menu', (tester) async {
      await setUp(tester);

      // D11: the open menu covers part of the tiles; hold a point it does not.
      await tester.longPressAt(pointOnTile(tester, DiaryTileIds.weight));
      await settle(tester);

      expect(menuTitled(tester, 'Gewicht'), isTrue);
    });
  });
}
