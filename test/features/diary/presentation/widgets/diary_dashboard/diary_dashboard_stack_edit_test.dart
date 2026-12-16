// Edit mode of stacks (#1061): sizes of a stack, saves that fail inside the
// tile sheet and the style view, and the tile menu at a big text scale.
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

import 'diary_dashboard_harness.dart';

const String _kcal = DiaryTileIds.kcal;
const String _dayType = DiaryTileIds.dayType;

DiaryTileSize _sizeOf(ProviderContainer container, String id) => container
    .read(diaryDashboardLayoutControllerProvider)
    .tiles
    .firstWhere((t) => t.id == id)
    .size;

/// Drags the bottom right corner of the frame by [delta].
Future<void> _dragCorner(WidgetTester tester, Offset delta) async {
  final corner = tester.getCenter(find.byKey(DiaryTileEditKeys.frameCorner(3)));
  final gesture = await tester.startGesture(corner);
  await tester.pump(const Duration(milliseconds: 20));
  await gesture.moveBy(delta);
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  // kcal offers 1x1 2x1 2x2 4x1, dayType 1x1 2x1: a stack of both has 1x1 and
  // 2x1 in common.
  final stack = layoutOf([
    stackOf(_kcal, [_dayType]),
  ]);

  testWidgets('a resize corner on a stack snaps only to the common sizes', (
    tester,
  ) async {
    final container = await pumpDashboard(tester, stack);
    await holdTile(tester, _kcal);

    await _dragCorner(tester, const Offset(300, 300));
    expect(_sizeOf(container, _kcal), DiaryTileSize.s2x1);

    await _dragCorner(tester, const Offset(-200, -40));
    expect(_sizeOf(container, _kcal), DiaryTileSize.s1x1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the size chips of a stack show only the common sizes', (
    tester,
  ) async {
    await pumpDashboard(tester, stack);
    await holdTile(tester, _kcal);

    await tapInMenu(tester, DiaryTileEditKeys.menuView);

    expect(
      find.byKey(DiaryDashboardKeys.size(DiaryTileSize.s1x1.name)),
      findsOneWidget,
    );
    expect(
      find.byKey(DiaryDashboardKeys.size(DiaryTileSize.s2x1.name)),
      findsOneWidget,
    );
    expect(
      find.byKey(DiaryDashboardKeys.size(DiaryTileSize.s2x2.name)),
      findsNothing,
    );
    expect(
      find.byKey(DiaryDashboardKeys.size(DiaryTileSize.s4x1.name)),
      findsNothing,
    );
  });

  testWidgets('a failed save in the tile sheet says so inside the sheet and '
      'the background switch goes back', (tester) async {
    await pumpDashboard(tester, stack, saveFails: true);
    await holdTile(tester, _kcal);
    await tapInMenu(tester, DiaryTileEditKeys.menuSettings);
    bool switchOn() => tester
        .widget<Switch>(find.byKey(DiaryTileEditKeys.backgroundSwitch))
        .value;
    expect(switchOn(), isTrue);

    await tester.tap(find.byKey(DiaryTileEditKeys.backgroundSwitch));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(l10n.diaryDashboardSaveFailed),
      ),
      findsOneWidget,
    );
    expect(switchOn(), isTrue, reason: 'the switch went back');
  });

  testWidgets('a failed save in the style view says so inside the view', (
    tester,
  ) async {
    await pumpDashboard(tester, stack, saveFails: true);
    await holdTile(tester, _kcal);
    await tapInMenu(tester, DiaryTileEditKeys.menuView);

    await tester.tap(find.byKey(DiaryDashboardKeys.mode('ring')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(DiaryTileEditKeys.viewSheet),
        matching: find.text(l10n.diaryDashboardSaveFailed),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the tile menu at text scale 2 does not overflow and stands '
      'beside its tile', (tester) async {
    await pumpDashboard(tester, stack, textScale: 2);

    final hold = await tester.startGesture(tester.getCenter(slotOf(_kcal)));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await hold.up();
    await tester.pumpAndSettle();

    expect(find.byKey(DiaryTileEditKeys.menu), findsOneWidget);
    expect(find.byKey(DiaryTileEditKeys.menuArrow), findsOneWidget);
    final menu = tester.getRect(find.byKey(DiaryTileEditKeys.menu));
    final tile = tester.getRect(slotOf(_kcal));
    expect(
      menu.top >= tile.bottom || menu.bottom <= tile.top,
      isTrue,
      reason: 'the menu $menu does not cover its tile $tile',
    );
    expect(menu.left, greaterThanOrEqualTo(0));
    expect(menu.right, lessThanOrEqualTo(400));
    expect(tester.takeException(), isNull);
  });
}
