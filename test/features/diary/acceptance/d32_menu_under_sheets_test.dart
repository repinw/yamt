// D32 of lib/features/diary/CRITERIA.md (#1061): the tile menu never stands
// over the view, a settings sheet or a stack sheet opened from it, nor over
// their darkening.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';
import 'tile_edit_pixels.dart';

/// Whether a tap at the centre of [finder] would reach something inside it.
bool _reachable(WidgetTester tester, Finder finder) {
  final elements = finder.evaluate();
  if (elements.isEmpty) {
    return false;
  }
  final target = elements.first.renderObject!;
  final centre = tester.getCenter(finder.first);
  final result = tester.hitTestOnBinding(centre);
  for (final entry in result.path) {
    var node = entry.target is RenderObject
        ? entry.target as RenderObject
        : null;
    while (node != null) {
      if (identical(node, target)) {
        return true;
      }
      node = node.parent;
    }
  }
  return false;
}

/// The parts of the menu that must not stand above a sheet.
Map<String, Finder> _menuParts() => {
  'the menu card': find.byKey(TileEditKeys.menu),
  'the arrow': find.byKey(TileEditKeys.menuArrow),
  'the "x"': find.byKey(TileEditKeys.menuClose),
  for (final action in TileMenuAction.values)
    'the action "${action.label}"': find.descendant(
      of: find.byKey(TileEditKeys.menu),
      matching: find.text(action.label),
    ),
};

/// The menu's card was drawn undimmed above the darkening on the phone: its
/// area must be as dark as the rest of the page once a sheet is open.
void _expectMenuDarkened(ScreenShot before, ScreenShot after, Rect menu) {
  final ratio = after.meanLuminance(menu) / before.meanLuminance(menu);
  expect(
    ratio,
    lessThanOrEqualTo(0.5),
    reason: 'the menu area is still bright under the darkening of the sheet',
  );
}

void _expectMenuNotAbove(WidgetTester tester) {
  for (final MapEntry(key: name, value: finder) in _menuParts().entries) {
    expect(
      _reachable(tester, finder),
      isFalse,
      reason: '$name stands above the view or sheet',
    );
  }
}

Future<void> _openMenuOnWeight(WidgetTester tester) async {
  final harness = dashboardDay();
  await saveLayout(
    harness,
    tiles: [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
    hidden: const [DiaryTileIds.kcal],
  );
  await harness.pumpDiary(tester);
  await holdTile(tester, DiaryTileIds.weight);
  expect(menuTitled(tester, 'Gewicht'), isTrue, reason: 'the menu is open');
  expect(
    _reachable(tester, find.byKey(TileEditKeys.menu)),
    isTrue,
    reason: 'the setup: the open menu takes taps',
  );
}

void main() {
  testWidgets('D32: "Ansicht": the view covers the menu', (tester) async {
    await _openMenuOnWeight(tester);
    final before = await takeScreenShot(tester);
    final menu = menuRect(tester);

    await tapMenuAction(tester, TileMenuAction.view);

    expect(find.byKey(TileEditKeys.viewSheet), findsOneWidget);
    _expectMenuNotAbove(tester);
    _expectMenuDarkened(before, await takeScreenShot(tester), menu);
  });

  testWidgets('D32: "Einstellungen": the menu is not above the sheet or its '
      'darkening', (tester) async {
    await _openMenuOnWeight(tester);
    final before = await takeScreenShot(tester);
    final menu = menuRect(tester);

    await tapMenuAction(tester, TileMenuAction.settings);

    expect(openSheet, findsOneWidget);
    _expectMenuNotAbove(tester);
    _expectMenuDarkened(before, await takeScreenShot(tester), menu);
  });

  testWidgets('D32: "Stapel erstellen": the menu is not above the sheet or '
      'its darkening', (tester) async {
    await _openMenuOnWeight(tester);
    final before = await takeScreenShot(tester);
    final menu = menuRect(tester);

    await tapMenuAction(tester, TileMenuAction.createStack);

    expect(find.byKey(TileEditKeys.stackSheet), findsOneWidget);
    _expectMenuNotAbove(tester);
    _expectMenuDarkened(before, await takeScreenShot(tester), menu);
  });

  testWidgets('D32: after the sheet closes the tile is still selected', (
    tester,
  ) async {
    await _openMenuOnWeight(tester);
    await tapMenuAction(tester, TileMenuAction.settings);

    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    expect(openSheet, findsNothing);
    expect(frameIn(DiaryTileIds.weight), findsOneWidget);
  });
}
