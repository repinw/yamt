// D35 of lib/features/diary/CRITERIA.md (#1061): "Nährwerte" 4×1 in view
// "Zahlen" spreads E, K and F with their grams over the whole width of the
// tile.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'tile_edit_harness.dart';

String _plain(Text text) => text.data ?? text.textSpan?.toPlainText() ?? '';

Future<void> _pump(WidgetTester tester, double width) async {
  final harness = dashboardDay();
  await saveLayout(
    harness,
    tiles: [
      place(
        DiaryTileIds.macros,
        size: DiaryTileSize.s4x1,
        mode: DiaryTileModes.numbers,
      ),
    ],
    hidden: const [
      DiaryTileIds.budget,
      DiaryTileIds.week,
      DiaryTileIds.steps,
      DiaryTileIds.kcal,
      DiaryTileIds.weight,
      DiaryTileIds.entries,
    ],
  );
  await harness.pumpDiary(tester);
  await setGridWidth(tester, width);
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in [288.0, 412.0]) {
    testWidgets('D35: "Nährwerte" 4×1 "Zahlen" on a ${width.toInt()} dp grid '
        'spreads E, K and F over the whole width, in this order', (
      tester,
    ) async {
      await _pump(tester, width);
      final slot = slotRect(tester, DiaryTileIds.macros);

      final grams = <Rect>[
        for (final element
            in find
                .descendant(
                  of: tileSlot(DiaryTileIds.macros),
                  matching: find.byType(Text),
                )
                .evaluate())
          if (RegExp(r'^\d+ g$').hasMatch(_plain(element.widget as Text)))
            lettersRect(element.renderObject! as RenderParagraph),
      ]..sort((a, b) => a.left.compareTo(b.left));

      expect(grams, hasLength(3), reason: 'three gram numbers');
      expect(
        grams.first.left - slot.left,
        lessThanOrEqualTo(0.25 * slot.width),
        reason: 'the first value stands in the left part',
      );
      expect(
        slot.right - grams.last.right,
        lessThanOrEqualTo(0.25 * slot.width),
        reason:
            'the last value stands in the right part: the right third of '
            'the tile is not empty (values: $grams in $slot)',
      );
      final middle = grams[1].center.dx - slot.left;
      expect(
        middle,
        inInclusiveRange(0.3 * slot.width, 0.7 * slot.width),
        reason: 'the middle value stands in the middle part',
      );
      final marks = <String, double>{};
      for (final mark in [
        ['E', 'Eiweiß'],
        ['K', 'Kohlenh.', 'Kohlenhydrate'],
        ['F', 'Fett'],
      ]) {
        final found = find.descendant(
          of: tileSlot(DiaryTileIds.macros),
          matching: find.byWidgetPredicate(
            (w) => w is Text && mark.contains(_plain(w)),
          ),
        );
        expect(found, findsOneWidget, reason: 'mark ${mark.first}');
        marks[mark.first] = tester.getRect(found).left;
      }
      expect(marks['E'], lessThan(marks['K']!), reason: 'E before K');
      expect(marks['K'], lessThan(marks['F']!), reason: 'K before F');
    });
  }
}
