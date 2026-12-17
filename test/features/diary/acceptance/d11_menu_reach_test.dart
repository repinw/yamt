// D11 of lib/features/diary/CRITERIA.md (#1061): the tile menu stays
// reachable and beside its tile where the page makes that hard.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

void main() {
  testWidgets('D11: a menu that stands above the first tile, outside the '
      'dashboard box, still takes taps', (tester) async {
    final harness = dashboardDay();
    await saveLayout(
      harness,
      tiles: [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
      hidden: const [DiaryTileIds.kcal],
    );
    await harness.pumpDiary(tester);
    tester.view.physicalSize = const Size(1400, 1700);
    await settle(tester);
    await holdTile(tester, DiaryTileIds.budget);
    final budget = slotRect(tester, DiaryTileIds.budget);
    final menu = menuRect(tester);
    expect(
      menu.bottom,
      lessThanOrEqualTo(budget.top + 1),
      reason: 'the setup puts the menu above the first tile',
    );
    expect(menu.top, lessThan(dashboardRect(tester).top));

    await tapMenuAction(tester, TileMenuAction.hide);

    expect(tileSlot(DiaryTileIds.budget), findsNothing);
    expect(menuOpen(tester), isFalse);
  });

  testWidgets('D11: after a resize the menu stands beside its tile, its '
      'arrow pointing at it', (tester) async {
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
    final corner = tester.getRect(find.byKey(TileEditKeys.frameCorner(3)));

    await tester.dragFrom(corner.center, Offset(before.width * 0.9, 0));
    await settle(tester);

    final after = slotRect(tester, DiaryTileIds.weight);
    expect(after.width, greaterThan(before.width + 20), reason: 'it grew');
    if (!menuOpen(tester)) {
      await tapTile(tester, DiaryTileIds.weight);
    }
    expect(menuTitled(tester, 'Gewicht'), isTrue);
    final menu = menuRect(tester);
    final onSide = menu.top >= after.bottom - 1 || menu.bottom <= after.top + 1;
    expect(onSide, isTrue, reason: 'the menu covers none of its own tile');
    final arrow = tester.getRect(find.byKey(TileEditKeys.menuArrow));
    expect(arrow.center.dx, inInclusiveRange(after.left, after.right));
    expect(
      menu.overlaps(
        tester.getRect(find.byKey(TileEditKeys.frameCorner(3))).deflate(1),
      ),
      isFalse,
    );
  });

  testWidgets('D11: a tile so tall that the menu fits on neither side of it '
      'on the visible page: the menu stays on the page and still covers no '
      'part of its own tile or its corners', (tester) async {
    final harness = dashboardDay();
    await saveLayout(
      harness,
      tiles: [
        place(DiaryTileIds.budget),
        place(DiaryTileIds.macros, size: DiaryTileSize.s4x2),
        place(DiaryTileIds.meals, size: DiaryTileSize.s4x2),
      ],
      hidden: const [DiaryTileIds.kcal],
    );
    await harness.pumpDiary(tester);
    tester.view.physicalSize = const Size(1400, 1100);
    await settle(tester);
    await holdTile(tester, DiaryTileIds.budget);
    final header = tester.getRect(find.byKey(DiaryDayNavigatorKeys.label));
    final bar = tester.getRect(find.byKey(TileEditKeys.editBar));
    final position = tester
        .state<ScrollableState>(
          find
              .byWidgetPredicate(
                (w) => w is Scrollable && w.axis == Axis.vertical,
              )
              .first,
        )
        .position;
    final macros = slotRect(tester, DiaryTileIds.macros);
    position.jumpTo(
      (position.pixels + macros.top - header.bottom - 20).clamp(
        0,
        position.maxScrollExtent,
      ),
    );
    await settle(tester);
    expect(
      bar.top - header.bottom,
      lessThan(slotRect(tester, DiaryTileIds.macros).height + 120),
      reason: 'the setup: the page has room for the tile but not for the menu',
    );
    await tapTile(tester, DiaryTileIds.macros);
    if (!menuTitled(tester, 'Nährwerte')) {
      await tapTile(tester, DiaryTileIds.macros);
    }

    final menu = menuRect(tester);
    expect(menu.top, greaterThanOrEqualTo(header.bottom - 1));
    expect(menu.bottom, lessThanOrEqualTo(bar.top + 1));
    expect(
      menu.overlaps(slotRect(tester, DiaryTileIds.macros).deflate(1)),
      isFalse,
      reason: 'not over its own tile',
    );
  });
}
