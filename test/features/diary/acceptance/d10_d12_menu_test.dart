// D10, D11, D12 of lib/features/diary/CRITERIA.md (#1061): the selected tile
// with its frame and menu, where the menu sits, and how taps move it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BottomSheet;
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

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

    testWidgets('D10: Essensliste offers only Ausblenden', (tester) async {
      await _pump(tester, null);
      await expectMenu(tester, DiaryTileIds.entries, 'Essensliste', [
        TileMenuAction.hide,
      ]);
    });

    testWidgets('D10: Gewicht 2×1 offers Ansicht, Stapel erstellen, '
        'Ausblenden', (tester) async {
      await _pump(
        tester,
        [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
        hidden: const [DiaryTileIds.kcal],
      );
      await expectMenu(tester, DiaryTileIds.weight, 'Gewicht', [
        TileMenuAction.view,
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
        expect(find.byKey(DiaryDashboardKeys.menu(id)), findsNothing);
        expect(find.byKey(DiaryDashboardKeys.hideTile(id)), findsNothing);
        expect(find.byKey(DiaryDashboardKeys.settings(id)), findsNothing);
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

    testWidgets('D11: the menu stands below its tile with an arrow, covers '
        'no tile, and the tiles under it move down while it is open', (
      tester,
    ) async {
      await _pump(tester, layout, hidden: const [DiaryTileIds.kcal]);
      await holdTile(tester, DiaryTileIds.steps);

      final menu = menuRect(tester);
      final steps = slotRect(tester, DiaryTileIds.steps);
      final weight = slotRect(tester, DiaryTileIds.weight);
      expect(menu.top, greaterThanOrEqualTo(steps.bottom - 1));
      expect(find.byKey(TileEditKeys.menuArrow), findsOneWidget);
      expect(weight.top, greaterThanOrEqualTo(menu.bottom - 1));
      final openTop = weight.top;

      await tester.tapAt(Offset(weight.right + 80, weight.center.dy));
      await settle(tester);
      expect(menuOpen(tester), isFalse);
      expect(
        slotRect(tester, DiaryTileIds.weight).top,
        lessThan(openTop),
        reason: 'Gewicht moves back up',
      );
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
        menu.top,
        greaterThanOrEqualTo(slotRect(tester, DiaryTileIds.entries).bottom - 1),
      );
      final plus = tester.getRect(find.byKey(TileEditKeys.plusTile));
      expect(menu.overlaps(plus.deflate(1)), isFalse);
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

      await tester.tapAt(Offset(weight.right + 80, weight.center.dy));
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

      await tester.longPress(tileSlot(DiaryTileIds.weight));
      await settle(tester);

      expect(menuTitled(tester, 'Gewicht'), isTrue);
    });
  });
}
