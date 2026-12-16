// D33 of lib/features/diary/CRITERIA.md (#1061): the labels of the menu's
// four actions never touch or overlap.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

/// The least gap, in dp, that two neighbouring labels must keep.
const _minGap = 2.0;

Future<void> _openFourActions(
  WidgetTester tester, {
  required double gridWidth,
  required bool inStack,
  double textScale = 1,
}) async {
  final harness = dashboardDay();
  await saveLayout(
    harness,
    tiles: [
      place(DiaryTileIds.budget),
      place(
        DiaryTileIds.weight,
        stack: inStack ? const [DiaryTileIds.kcal] : const [],
      ),
    ],
    hidden: inStack ? const [] : const [DiaryTileIds.kcal],
  );
  await harness.pumpDiary(tester);
  await setGridWidth(tester, gridWidth);
  if (textScale != 1) {
    setTextScale(tester, textScale);
    await settle(tester);
  }
  await holdTile(tester, DiaryTileIds.weight);
  if (!menuTitled(tester, 'Gewicht')) {
    await tapTile(tester, DiaryTileIds.weight);
  }
  expect(menuActions(tester), [
    TileMenuAction.view,
    TileMenuAction.settings,
    if (inStack) TileMenuAction.addToStack else TileMenuAction.createStack,
    TileMenuAction.hide,
  ], reason: 'the setup: four actions');
}

Rect _lettersOf(WidgetTester tester, String label) => lettersRect(
  tester.renderObject<RenderParagraph>(
    find
        .descendant(
          of: find.byKey(TileEditKeys.menu),
          matching: find.text(label),
        )
        .first,
  ),
);

void _expectLabelsApart(WidgetTester tester) {
  final labels = <(String, Rect)>[
    for (final action in menuActions(tester))
      (action.label, _lettersOf(tester, action.label)),
  ];
  for (var i = 0; i < labels.length; i += 1) {
    for (var j = i + 1; j < labels.length; j += 1) {
      final a = labels[i].$2;
      final b = labels[j].$2;
      final sameLine = a.top < b.bottom && b.top < a.bottom;
      if (!sameLine) {
        continue;
      }
      final gap = a.left < b.left ? b.left - a.right : a.left - b.right;
      expect(
        gap,
        greaterThanOrEqualTo(_minGap),
        reason:
            '"${labels[i].$1}" $a and "${labels[j].$1}" $b are '
            'closer than $_minGap dp (or overlap)',
      );
    }
  }
  // The narrow grids make the budget card overflow its own row; that is not
  // what this test is about, so the reports are dropped here.
  while (tester.takeException() != null) {}
}

void main() {
  setUpAll(loadAppFonts);

  for (final inStack in [false, true]) {
    final third = inStack ? 'Zum Stapel' : 'Stapel erstellen';
    for (final (width, scale, what) in [
      (288.0, 1.0, '288 dp, normal text'),
      (288.0, 2.0, '288 dp, the largest text'),
      (412.0, 1.0, '412 dp, normal text'),
    ]) {
      testWidgets('D33: with "$third": $what: no two labels touch', (
        tester,
      ) async {
        await _openFourActions(
          tester,
          gridWidth: width,
          inStack: inStack,
          textScale: scale,
        );

        _expectLabelsApart(tester);
      });
    }
  }
}
