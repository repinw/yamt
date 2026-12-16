// The bars of the macros tile in a low 4×1 row (#1061, D29): the three
// names with their grams and bars fit the row without overlap; in a taller
// frame the bars keep their usual line.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_line.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_macros_tile_bars.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../../helpers/app_font_test_utils.dart';
import 'large_text_harness.dart';
import 'normal_text_look_support.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('de'));

Future<void> _pump(
  WidgetTester tester, {
  required DiaryTileSize frame,
  required double width,
}) => pumpInTileSlot(
  tester,
  slot: frame,
  gridWidth: width,
  textScale: 1,
  child: DiaryMacrosBarsLayout(
    macros: normalTextMacros(_l10n),
    size: DiaryTileSize.s4x1,
  ),
);

Rect _slot(WidgetTester tester) => tester.getRect(find.byKey(largeTextSlotKey));

void main() {
  setUpAll(loadAppFonts);

  for (final width in largeTextGridWidths) {
    testWidgets('bars 4×1 in the low row on a ${width.toInt()} dp grid '
        'show three names with grams and three lines inside the row', (
      tester,
    ) async {
      await _pump(tester, frame: DiaryTileSize.s4x1, width: width);

      expect(shownCount(normalTextGrams), 3);
      expect(find.byType(DiaryBudgetLine), findsNWidgets(3));
      // The marker at the end of a line is taller than the line and may reach
      // into the tile's padding, never out of the tile.
      final slot = _slot(tester).inflate(AppDashboard.tilePadding);
      final boxes = <Rect>[];
      for (final text in find.byType(Text).evaluate()) {
        boxes.add(tester.getRect(find.byWidget(text.widget)));
      }
      for (final line in find.byType(DiaryBudgetLine).evaluate()) {
        final rect = tester.getRect(find.byWidget(line.widget));
        expect(rect.bottom, lessThanOrEqualTo(slot.bottom + 0.01));
        expect(rect.top, greaterThanOrEqualTo(slot.top - 0.01));
      }
      for (final box in boxes) {
        expect(box.right, lessThanOrEqualTo(slot.right + 0.01));
      }
      // Names and grams of different bars stand side by side.
      for (var i = 0; i < boxes.length; i += 1) {
        for (var j = i + 1; j < boxes.length; j += 1) {
          final overlap = boxes[i].intersect(boxes[j]);
          expect(
            overlap.width > 0.5 && overlap.height > 0.5,
            isFalse,
            reason: '${boxes[i]} overlaps ${boxes[j]}',
          );
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('bars 4×1 keep a line at least as thick in a tall frame as in '
      'the low row', (tester) async {
    await _pump(tester, frame: DiaryTileSize.s4x1, width: 311);
    final low = tester.getSize(find.byType(DiaryBudgetLine).first).height;

    await _pump(tester, frame: DiaryTileSize.s4x2, width: 311);
    final tall = tester.getSize(find.byType(DiaryBudgetLine).first).height;

    expect(tall, greaterThanOrEqualTo(low));
  });
}
