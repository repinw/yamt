// D27 (the sheet of a tile without own settings) and D31 of
// lib/features/diary/CRITERIA.md (#1061): a tile's background can be
// switched off in the tile's "Einstellungen".
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Switch;
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

Finder _backgroundIn(String id) => find.descendant(
  of: tileSlot(id),
  matching: find.byKey(TileEditKeys.background),
);

Finder get _switch => find.byKey(TileEditKeys.backgroundSwitch);

bool _switchOn(WidgetTester tester) => tester.widget<Switch>(_switch).value;

Future<DiaryAcceptanceHarness> _pump(
  WidgetTester tester, [
  List<DiaryTilePlacement>? tiles,
  List<String> hidden = const [],
]) async {
  final harness = dashboardDay();
  if (tiles != null) {
    await saveLayout(harness, tiles: tiles, hidden: hidden);
  }
  await harness.pumpDiary(tester);
  return harness;
}

Future<void> _openSettings(WidgetTester tester, String id) async {
  if (inEditMode()) {
    await tapTile(tester, id);
    if (!menuTitled(tester, tileNames[id]!)) {
      await tapTile(tester, id);
    }
  } else {
    await holdTile(tester, id);
  }
  await tapMenuAction(tester, TileMenuAction.settings);
}

Future<void> _switchOff(WidgetTester tester) async {
  await tester.tap(_switch);
  await settle(tester);
}

List<Rect> _weekDays(WidgetTester tester) => [
  for (var i = 0; i < 7; i += 1)
    if (find.byKey(WeekCardKeys.day(i)).evaluate().isNotEmpty)
      tester.getRect(find.byKey(WeekCardKeys.day(i))),
];

void main() {
  group('D31', () {
    testWidgets('D31: the settings of Wochenzielbalance hold the switch '
        '"Hintergrund", on', (tester) async {
      await _pump(tester);
      expect(_backgroundIn(DiaryTileIds.week), findsOneWidget);

      await _openSettings(tester, DiaryTileIds.week);

      expect(_switch, findsOneWidget);
      expect(
        find.descendant(of: openSheet, matching: find.text('Hintergrund')),
        findsOneWidget,
      );
      expect(_switchOn(tester), isTrue);
    });

    testWidgets('D31: switching "Hintergrund" off at once shows the strip '
        'without background, from the left edge of the tile to its right edge, '
        'at the same height; the sheet stays open', (tester) async {
      await _pump(tester);
      final before = _weekDays(tester);
      final slot = slotRect(tester, DiaryTileIds.week);
      expect(before, isNotEmpty, reason: 'the week strip is shown');
      expect(
        before.first.left,
        greaterThan(slot.left + 1),
        reason:
            'with the background the strip has the side padding of the card',
      );
      await _openSettings(tester, DiaryTileIds.week);

      await _switchOff(tester);

      expect(openSheet, findsOneWidget, reason: 'the sheet stays open');
      expect(_switchOn(tester), isFalse);
      expect(_backgroundIn(DiaryTileIds.week), findsNothing);
      final after = _weekDays(tester);
      expect(after, hasLength(before.length));
      expect(slotRect(tester, DiaryTileIds.week), slot, reason: 'tile height');
      expect(after.first.left, closeTo(slot.left, 1), reason: 'left edge');
      expect(after.last.right, closeTo(slot.right, 1), reason: 'right edge');
      for (var i = 0; i < before.length; i += 1) {
        expect(after[i].top, closeTo(before[i].top, 0.5), reason: 'top $i');
        expect(
          after[i].bottom,
          closeTo(before[i].bottom, 0.5),
          reason: 'bottom $i',
        );
      }
    });

    testWidgets('D31: the tile keeps its outline and, selected, its frame '
        'without background', (tester) async {
      await _pump(tester);
      await _openSettings(tester, DiaryTileIds.week);
      await _switchOff(tester);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);

      expect(
        find.descendant(
          of: tileSlot(DiaryTileIds.week),
          matching: find.byKey(TileEditKeys.outline),
        ),
        findsOneWidget,
      );
      expect(frameIn(DiaryTileIds.week), findsOneWidget);
    });

    testWidgets('D31: after "Fertig" and after a restart the week tile is '
        'still without background', (tester) async {
      final harness = await _pump(tester);
      await _openSettings(tester, DiaryTileIds.week);
      await _switchOff(tester);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);

      await tapDone(tester);
      expect(_backgroundIn(DiaryTileIds.week), findsNothing);
      expect(find.byKey(WeekCardKeys.day(0)), findsOneWidget);

      await harness.restart(tester);
      expect(_backgroundIn(DiaryTileIds.week), findsNothing);
      expect(find.byKey(WeekCardKeys.day(0)), findsOneWidget);
      expect(_backgroundIn(DiaryTileIds.steps), findsOneWidget);
    });

    testWidgets('D31: every tile keeps its own switch', (tester) async {
      await _pump(tester);
      await _openSettings(tester, DiaryTileIds.week);
      await _switchOff(tester);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);

      expect(_backgroundIn(DiaryTileIds.week), findsNothing);
      expect(_backgroundIn(DiaryTileIds.steps), findsOneWidget);
      expect(_backgroundIn(DiaryTileIds.budget), findsOneWidget);
    });

    for (final id in [
      DiaryTileIds.steps,
      DiaryTileIds.budget,
      DiaryTileIds.weight,
      DiaryTileIds.kcal,
      DiaryTileIds.macros,
    ]) {
      testWidgets('D31: ${tileNames[id]} offers "Hintergrund", on by '
          'default', (tester) async {
        await _pump(tester, [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.steps),
          place(DiaryTileIds.weight),
          place(DiaryTileIds.kcal),
          place(DiaryTileIds.macros),
        ]);
        expect(_backgroundIn(id), findsOneWidget);

        await _openSettings(tester, id);

        expect(_switch, findsOneWidget);
        expect(_switchOn(tester), isTrue);
        expect(
          find.descendant(of: openSheet, matching: find.text(tileNames[id]!)),
          findsWidgets,
          reason: 'the sheet is headed with the tile name',
        );
      });
    }

    testWidgets('D31: Essensliste has no background and no "Einstellungen"', (
      tester,
    ) async {
      await _pump(tester);
      expect(_backgroundIn(DiaryTileIds.entries), findsNothing);

      await holdTile(tester, DiaryTileIds.entries);

      expect(menuActions(tester), [TileMenuAction.view, TileMenuAction.hide]);
    });

    testWidgets('D31: in a stack only the front tile loses its background; '
        'it stays so after "Fertig" and a restart', (tester) async {
      final harness = await _pump(
        tester,
        [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.steps, stack: const [DiaryTileIds.week]),
        ],
        const [DiaryTileIds.kcal],
      );
      await swipeSideways(
        tester,
        slotRect(tester, DiaryTileIds.steps).center,
        -300,
      );
      await holdTile(tester, DiaryTileIds.steps);
      expect(menuTitled(tester, 'Wochenzielbalance'), isTrue);
      await tapMenuAction(tester, TileMenuAction.settings);

      await _switchOff(tester);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);
      expect(_backgroundIn(DiaryTileIds.steps), findsNothing);

      // A stack does not wrap (D20, D21): swipe back to Schritte.
      await swipeSideways(
        tester,
        slotRect(tester, DiaryTileIds.steps).center,
        300,
      );
      expect(
        _backgroundIn(DiaryTileIds.steps),
        findsOneWidget,
        reason: 'Schritte has its background',
      );

      await tapDone(tester);
      await harness.restart(tester);
      expect(_backgroundIn(DiaryTileIds.steps), findsOneWidget);
      await swipeSideways(
        tester,
        slotRect(tester, DiaryTileIds.steps).center,
        -300,
      );
      expect(_backgroundIn(DiaryTileIds.steps), findsNothing);
    });

    testWidgets('D31: "Zurücksetzen" gives every tile its background back', (
      tester,
    ) async {
      await _pump(tester);
      await _openSettings(tester, DiaryTileIds.week);
      await _switchOff(tester);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);
      expect(_backgroundIn(DiaryTileIds.week), findsNothing);

      await tapReset(tester);
      await confirmReset(tester);

      expect(_backgroundIn(DiaryTileIds.week), findsOneWidget);
    });

    testWidgets('D31: the switch does not change size, place or content of '
        'a tile', (tester) async {
      await _pump(
        tester,
        [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
        const [DiaryTileIds.kcal],
      );
      final slot = slotRect(tester, DiaryTileIds.weight);
      final texts = textUnder(tester, tileSlot(DiaryTileIds.weight));
      await _openSettings(tester, DiaryTileIds.weight);

      await _switchOff(tester);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);

      expect(slotRect(tester, DiaryTileIds.weight), slot);
      expect(textUnder(tester, tileSlot(DiaryTileIds.weight)), texts);
    });
  });

  group('D27', () {
    testWidgets('D27: Gewicht "Einstellungen" opens a sheet headed Gewicht '
        'with only the switch "Hintergrund"', (tester) async {
      await _pump(
        tester,
        [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
        const [DiaryTileIds.kcal],
      );

      await _openSettings(tester, DiaryTileIds.weight);

      expect(
        find.descendant(of: openSheet, matching: find.text('Gewicht')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: openSheet, matching: find.byType(Switch)),
        findsOneWidget,
        reason: 'the switch "Hintergrund" and nothing else',
      );
      expect(_switch, findsOneWidget);
    });

    testWidgets('D27: the sheet of Wochenzielbalance holds the three modes '
        'and, below them, "Hintergrund"', (tester) async {
      await _pump(tester);
      await _openSettings(tester, DiaryTileIds.week);

      expect(find.byKey(WeekCardKeys.menu), findsOneWidget);
      for (final mode in WeekBalanceMode.values) {
        expect(find.byKey(WeekCardKeys.modeOption(mode)), findsOneWidget);
      }
      final lastMode = tester.getRect(
        find.byKey(WeekCardKeys.modeOption(WeekBalanceMode.carryover)),
      );
      expect(
        tester.getRect(_switch).top,
        greaterThanOrEqualTo(lastMode.bottom - 1),
      );
    });
  });
}
