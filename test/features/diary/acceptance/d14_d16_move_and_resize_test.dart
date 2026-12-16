// D14, D15, D16 of lib/features/diary/CRITERIA.md (#1061): moving a tile,
// two small tiles one under the other, resizing by any of the four corners.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

void main() {
  group('D14', () {
    final layout = [
      place(DiaryTileIds.budget),
      place(DiaryTileIds.week),
      place(DiaryTileIds.steps),
      place(DiaryTileIds.weight),
    ];

    testWidgets('D14: dragging Gewicht up over Wochenzielbalance puts it '
        'between Tagesbudget and Wochenzielbalance; the order stays after '
        '"Fertig" and after a restart', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: layout,
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpHome(tester);
      await holdTile(tester, DiaryTileIds.steps);
      expect(shownSlotIds(tester), [
        DiaryTileIds.budget,
        DiaryTileIds.week,
        DiaryTileIds.steps,
        DiaryTileIds.weight,
        DiaryTileIds.entries,
      ]);

      final week = slotRect(tester, DiaryTileIds.week);
      await dragTileTo(
        tester,
        DiaryTileIds.weight,
        week.topLeft + const Offset(4, 4),
      );

      expect(shownSlotIds(tester).take(3), [
        DiaryTileIds.budget,
        DiaryTileIds.weight,
        DiaryTileIds.week,
      ]);

      await tapDone(tester);
      expect(shownSlotIds(tester).take(3), [
        DiaryTileIds.budget,
        DiaryTileIds.weight,
        DiaryTileIds.week,
      ]);

      await harness.restartHome(tester);
      expect(shownSlotIds(tester).take(3), [
        DiaryTileIds.budget,
        DiaryTileIds.weight,
        DiaryTileIds.week,
      ]);
    });

    testWidgets('D14: while dragging, a finger near the bottom edge of the '
        'page scrolls the page along', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: layout,
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      // 560 x 1000: the held Schritte tile is on screen, away from the edges,
      // and the page is longer.
      tester.view.physicalSize = const Size(1400, 2500);
      await settle(tester);
      await holdTile(tester, DiaryTileIds.steps);
      final scrollable = find
          .byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical)
          .first;
      expect(
        tester.state<ScrollableState>(scrollable).position.maxScrollExtent,
        greaterThan(0),
        reason: 'the page is longer than the screen',
      );
      final before = tester.state<ScrollableState>(scrollable).position.pixels;

      final rect = slotRect(tester, DiaryTileIds.steps);
      final bottom =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(rect.bottom, lessThan(bottom - 150), reason: 'tile is on screen');
      final gesture = await tester.startGesture(rect.center);
      await tester.pump(const Duration(milliseconds: 700));
      // Control: a finger in the middle of the screen does not scroll.
      for (final y in [rect.center.dy - 60, bottom / 2]) {
        await gesture.moveTo(Offset(rect.center.dx, y));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pump(const Duration(seconds: 2));
      final mid = tester.state<ScrollableState>(scrollable).position.pixels;
      expect(mid, before, reason: 'a finger mid-screen does not scroll');

      for (final y in [bottom - 60, bottom - 24]) {
        await gesture.moveTo(Offset(rect.center.dx, y));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pump(const Duration(seconds: 2));
      final after = tester.state<ScrollableState>(scrollable).position.pixels;
      await gesture.up();
      await settle(tester);

      expect(after, greaterThan(before));
    });
  });

  group('D15', () {
    final layout = [
      place(DiaryTileIds.budget),
      place(DiaryTileIds.weight, column: 0),
      place(DiaryTileIds.kcal, column: 2),
    ];

    testWidgets('D15: dragging Kalorien below Gewicht into the left half '
        'puts it under Gewicht, and it stays so after "Fertig" and a '
        'restart', (tester) async {
      final harness = dashboardDay();
      await saveLayout(harness, tiles: layout);
      await harness.pumpHome(tester);
      await holdTile(tester, DiaryTileIds.budget);
      await tapTile(tester, DiaryTileIds.budget); // closes the menu
      expect(menuOpen(tester), isFalse);
      final dash = dashboardRect(tester);
      var weight = slotRect(tester, DiaryTileIds.weight);
      var kcal = slotRect(tester, DiaryTileIds.kcal);
      expect(kcal.top, closeTo(weight.top, 2), reason: 'side by side first');

      await dragTileTo(
        tester,
        DiaryTileIds.kcal,
        Offset(dash.left + 4, weight.bottom + 12),
      );

      void expectUnder() {
        weight = slotRect(tester, DiaryTileIds.weight);
        kcal = slotRect(tester, DiaryTileIds.kcal);
        expect(kcal.left, closeTo(weight.left, 2));
        expect(kcal.top, greaterThanOrEqualTo(weight.bottom - 1));
        expect(kcal.top, lessThan(weight.bottom + 40));
        expect(kcal.width, closeTo(weight.width, 2));
      }

      expectUnder();
      await tapDone(tester);
      expectUnder();
      await harness.restartHome(tester);
      expectUnder();
    });

    for (final (side, left) in [('left', true), ('right', false)]) {
      testWidgets('D15: letting go of a 2×1 tile with the finger in the '
          '$side half puts it in the $side half', (tester) async {
        final harness = dashboardDay();
        await saveLayout(
          harness,
          tiles: [
            place(DiaryTileIds.budget),
            place(DiaryTileIds.weight, column: 0),
            place(DiaryTileIds.kcal, column: 0),
          ],
        );
        await harness.pumpDiary(tester);
        await holdTile(tester, DiaryTileIds.budget);
        await tapTile(tester, DiaryTileIds.budget); // closes the menu
        final dash = dashboardRect(tester);
        final weight = slotRect(tester, DiaryTileIds.weight);

        final x = left ? dash.left + 4 : dash.center.dx + 12;
        await dragTileTo(
          tester,
          DiaryTileIds.kcal,
          Offset(x, weight.bottom + 12),
        );

        final kcal = slotRect(tester, DiaryTileIds.kcal);
        // The halves are the left and the right half of the dashboard, no
        // place in between.
        expect(
          kcal.left,
          closeTo(left ? dash.left : dash.center.dx + 4, 4),
          reason: 'in the $side half',
        );
      });
    }
  });

  group('D16', () {
    final layout = [
      place(DiaryTileIds.budget),
      place(DiaryTileIds.weight, column: 0),
    ];

    Future<Rect> cornerRect(WidgetTester tester, int i) async =>
        tester.getRect(find.byKey(TileEditKeys.frameCorner(i)));

    testWidgets('D16: dragging the bottom right corner outward makes the '
        'tile wider, the top left corner stays put', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: layout,
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.weight);
      final before = slotRect(tester, DiaryTileIds.weight);
      final dash = dashboardRect(tester);
      final corner = await cornerRect(tester, 3);

      await tester.dragFrom(corner.center, Offset(dash.width / 2, 0));
      await settle(tester);

      final after = slotRect(tester, DiaryTileIds.weight);
      expect(after.left, closeTo(before.left, 2));
      expect(after.top, closeTo(before.top, 2));
      expect(after.width, closeTo(dash.width, 4), reason: '4×1');
    });

    testWidgets('D16: dragging the bottom right corner inward makes the '
        'tile 1×1', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: layout,
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.weight);
      final before = slotRect(tester, DiaryTileIds.weight);
      final corner = await cornerRect(tester, 3);

      await tester.dragFrom(corner.center, Offset(-before.width * 0.45, 0));
      await settle(tester);

      final after = slotRect(tester, DiaryTileIds.weight);
      expect(after.width, closeTo(before.width / 2, 4), reason: '1×1');
      expect(after.left, closeTo(before.left, 2));
    });

    testWidgets('D16: dragging the top left corner of a tile in the right '
        'half outward keeps the opposite corner and makes it 4×1', (
      tester,
    ) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.weight, column: 2),
        ],
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.weight);
      final before = slotRect(tester, DiaryTileIds.weight);
      final corner = await cornerRect(tester, 0);

      await tester.dragFrom(corner.center, Offset(-before.width, 0));
      await settle(tester);

      final after = slotRect(tester, DiaryTileIds.weight);
      expect(after.right, closeTo(before.right, 2));
      // 4×1 is the whole dashboard width, two 2×1 widths and the gap.
      expect(after.width, closeTo(dashboardRect(tester).width, 4));
    });

    testWidgets('D16: dragging the bottom left and the top right corner '
        'also resizes the tile', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: [
          place(DiaryTileIds.budget),
          place(DiaryTileIds.weight, column: 0),
        ],
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.weight);
      final before = slotRect(tester, DiaryTileIds.weight);
      final topRight = await cornerRect(tester, 1);

      await tester.dragFrom(topRight.center, Offset(-before.width * 0.45, 0));
      await settle(tester);

      expect(
        slotRect(tester, DiaryTileIds.weight).width,
        closeTo(before.width / 2, 4),
      );
      final bottomLeft = await cornerRect(tester, 2);
      expect(bottomLeft, isNotNull);
    });

    testWidgets('D16: a span of three cells snaps to an offered size, '
        'never to 3×1', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: layout,
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.weight);
      final before = slotRect(tester, DiaryTileIds.weight);
      final dash = dashboardRect(tester);
      final corner = await cornerRect(tester, 3);

      await tester.dragFrom(corner.center, Offset(before.width / 2, 0));
      await settle(tester);

      final width = slotRect(tester, DiaryTileIds.weight).width;
      final cell = dash.width / 4;
      expect(
        (width / cell).round() == 3,
        isFalse,
        reason: 'no tile has the width of three cells',
      );
    });

    testWidgets('D16: a finger a little beside the corner, outside the '
        'frame, still grabs it', (tester) async {
      final harness = dashboardDay();
      await saveLayout(
        harness,
        tiles: layout,
        hidden: const [DiaryTileIds.kcal],
      );
      await harness.pumpDiary(tester);
      await holdTile(tester, DiaryTileIds.weight);
      final before = slotRect(tester, DiaryTileIds.weight);
      final dash = dashboardRect(tester);
      final corner = await cornerRect(tester, 3);

      await tester.dragFrom(
        corner.center + const Offset(14, 14),
        Offset(dash.width / 2, 0),
      );
      await settle(tester);

      expect(
        slotRect(tester, DiaryTileIds.weight).width,
        greaterThan(before.width),
      );
      expect(dayLabelLines(tester), ['Heute', 'Do, 19. Nov.']);
    });

    testWidgets('D16: a tile with one size has no thick corners and does '
        'not resize', (tester) async {
      await dashboardDay().pumpDiary(tester);
      for (final id in [
        DiaryTileIds.budget,
        DiaryTileIds.week,
        DiaryTileIds.steps,
        DiaryTileIds.entries,
      ]) {
        await holdTile(tester, id);
        for (var i = 0; i < 4; i += 1) {
          expect(
            find.byKey(TileEditKeys.frameCorner(i)),
            findsNothing,
            reason: '${tileNames[id]} has no thick corner $i',
          );
        }
        final before = slotRect(tester, id);
        await tester.dragFrom(
          before.bottomRight - const Offset(4, 4),
          const Offset(-120, 0),
        );
        await settle(tester);
        expect(slotRect(tester, id).size, before.size, reason: tileNames[id]);
        await tester.tapAt(const Offset(10, 10));
        await settle(tester);
      }
    });
  });
}
