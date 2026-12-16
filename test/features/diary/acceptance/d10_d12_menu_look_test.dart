// D10, D11, D12 of lib/features/diary/CRITERIA.md (#1061), the changes of the
// phone test of 2026-12-16: the "x" in the menu's title row, the clearly
// visible arrow, the stronger dimming and the menu card's shadow.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';
import 'tile_edit_pixels.dart';

/// Pumps the diary with Tagesbudget on top and Gewicht under it, so that the
/// menu of Gewicht stands where it covers no other tile.
Future<void> _pumpWeightMenu(WidgetTester tester) async {
  final harness = dashboardDay();
  await saveLayout(
    harness,
    tiles: [place(DiaryTileIds.budget), place(DiaryTileIds.weight)],
    hidden: const [DiaryTileIds.kcal],
  );
  await harness.pumpDiary(tester);
  await holdTile(tester, DiaryTileIds.weight);
  expect(menuTitled(tester, 'Gewicht'), isTrue, reason: 'the menu is open');
}

/// Closes the menu by a tap on empty space at the right of Gewicht (D12).
Future<void> _tapBeside(WidgetTester tester) async {
  final weight = slotRect(tester, DiaryTileIds.weight);
  final beside = Offset(dashboardRect(tester).right - 6, weight.center.dy);
  expect(menuRect(tester).inflate(2).contains(beside), isFalse);
  await tester.tapAt(beside);
  await settle(tester);
  expect(menuOpen(tester), isFalse, reason: 'the menu is closed');
}

bool _castsShadow(Widget widget) {
  if (widget is DecoratedBox) {
    final decoration = widget.decoration;
    return decoration is BoxDecoration &&
        (decoration.boxShadow?.isNotEmpty ?? false);
  }
  if (widget is Material) {
    return widget.elevation > 0;
  }
  if (widget is PhysicalModel) {
    return widget.elevation > 0;
  }
  if (widget is PhysicalShape) {
    return widget.elevation > 0;
  }
  return false;
}

void main() {
  group('D10 / D12: the "x" of the menu', () {
    testWidgets('D12: the title row of the menu has an "x" inside the card, '
        'not counted among the actions', (tester) async {
      await _pumpWeightMenu(tester);

      final close = find.byKey(TileEditKeys.menuClose);
      expect(close, findsOneWidget);
      expect(
        find.descendant(of: find.byKey(TileEditKeys.menu), matching: close),
        findsOneWidget,
        reason: 'inside the menu card',
      );
      final title = tester.getRect(
        find
            .descendant(
              of: find.byKey(TileEditKeys.menu),
              matching: find.text('Gewicht'),
            )
            .first,
      );
      final x = tester.getRect(close);
      expect(
        (x.center.dy - title.center.dy).abs(),
        lessThan(title.height + x.height),
        reason: 'in the title row',
      );
      expect(x.center.dx, greaterThan(title.center.dx), reason: 'at its end');
      final card = menuRect(tester);
      expect(
        card.right - x.right,
        lessThanOrEqualTo(16),
        reason:
            'the "x" sits at the end of the menu card, not at the end of '
            'the padded name',
      );
      expect(card.right - x.right, greaterThanOrEqualTo(0));
      expect(menuActions(tester), [
        TileMenuAction.view,
        TileMenuAction.settings,
        TileMenuAction.createStack,
        TileMenuAction.hide,
      ]);
    });

    testWidgets('D10: the "x" is called "Schließen" for screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpWeightMenu(tester);

      final label = tester
          .getSemantics(find.byKey(TileEditKeys.menuClose))
          .label;
      // Disposed here, not in a tear-down: the framework checks for an open
      // handle before the tear-downs run.
      handle.dispose();
      expect(label, contains('Schließen'));
    });

    testWidgets('D12: a tap on the "x" closes the menu; the tile stays '
        'selected, and a tap on it opens the menu again', (tester) async {
      await _pumpWeightMenu(tester);
      final rects = {
        for (final id in [DiaryTileIds.budget, DiaryTileIds.weight])
          id: slotRect(tester, id),
      };

      await tester.tap(find.byKey(TileEditKeys.menuClose));
      await settle(tester);

      expect(menuOpen(tester), isFalse);
      expect(find.byKey(TileEditKeys.menu), findsNothing);
      expect(frameIn(DiaryTileIds.weight), findsOneWidget, reason: 'selected');
      expect(inEditMode(), isTrue);
      expect(find.byKey(TileEditKeys.dim), findsNothing, reason: 'undimmed');
      for (final id in rects.keys) {
        expect(slotRect(tester, id), rects[id], reason: '$id does not move');
      }

      // Not at a corner: the corners of a selected tile with several sizes
      // are its resize grips. The centre is the tile itself.
      await tester.tapAt(slotRect(tester, DiaryTileIds.weight).center);
      await settle(tester);

      expect(menuTitled(tester, 'Gewicht'), isTrue);
    });
  });

  group('D10: the arrow', () {
    testWidgets('D10: the arrow is drawn in a colour that stands out from '
        'what lies beside it, not only as a hint at the menu edge', (
      tester,
    ) async {
      await _pumpWeightMenu(tester);
      final arrow = tester.getRect(find.byKey(TileEditKeys.menuArrow));
      expect(arrow.width, greaterThanOrEqualTo(8), reason: 'a visible size');
      expect(arrow.height, greaterThanOrEqualTo(6));

      final shot = await takeScreenShot(tester);

      final inside = shot.luminanceAt(arrow.center.dx, arrow.center.dy);
      final left = shot.luminanceAt(arrow.left - 4, arrow.center.dy);
      final right = shot.luminanceAt(arrow.right + 4, arrow.center.dy);
      final contrast = [
        contrastRatio(inside, left),
        contrastRatio(inside, right),
      ].reduce((a, b) => a < b ? a : b);
      expect(
        contrast,
        greaterThanOrEqualTo(1.3),
        reason:
            'the arrow ($inside) against its left ($left) and right ($right)',
      );
    });
  });

  group('D11: dimming and shadow', () {
    testWidgets('D11: the other tiles are darker by more than 35 % while the '
        'menu is open than without it; the selected tile is not dimmed', (
      tester,
    ) async {
      await _pumpWeightMenu(tester);
      final budget = slotRect(tester, DiaryTileIds.budget);
      final weight = slotRect(tester, DiaryTileIds.weight);
      expect(
        menuRect(tester).overlaps(budget),
        isFalse,
        reason: 'the setup: the menu does not cover Tagesbudget',
      );
      final open = await takeScreenShot(tester);

      await _tapBeside(tester);
      expect(slotRect(tester, DiaryTileIds.budget), budget);
      final closed = await takeScreenShot(tester);

      final dimmed = open.meanLuminance(budget);
      final plain = closed.meanLuminance(budget);
      expect(
        dimmed / plain,
        lessThanOrEqualTo(0.65),
        reason: 'Tagesbudget: $dimmed with the menu, $plain without',
      );
      final selectedOpen = open.meanLuminance(weight.deflate(8));
      final selectedClosed = closed.meanLuminance(weight.deflate(8));
      expect(
        (selectedOpen - selectedClosed).abs(),
        lessThan(0.05 * selectedClosed + 0.01),
        reason: 'the selected tile is not dimmed',
      );
    });

    testWidgets('D11: the menu card casts a shadow', (tester) async {
      await _pumpWeightMenu(tester);
      final menu = find.byKey(TileEditKeys.menu);

      final shadowed = <Widget>[
        ...find
            .descendant(
              of: menu,
              matching: find.byWidgetPredicate(_castsShadow),
              matchRoot: true,
            )
            .evaluate()
            .map((e) => e.widget),
        ...find
            .ancestor(of: menu, matching: find.byWidgetPredicate(_castsShadow))
            .evaluate()
            .map((e) => e.widget),
      ];

      expect(
        shadowed,
        isNotEmpty,
        reason: 'a box shadow or an elevation on or around the menu card',
      );
    });
  });
}
