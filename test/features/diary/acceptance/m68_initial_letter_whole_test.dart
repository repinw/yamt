// M68: the first letter that stands in place of a photo shows whole and
// centred inside its tile, at every text size, in the app's real font.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

/// What is wrong with the letter inside [scope] as it stands in [room].
/// The letter is measured as painted: its glyph box, with any scaling.
List<String> _faults(
  WidgetTester tester, {
  required Finder scope,
  required Rect room,
  required bool mayShrink,
}) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: scope, matching: find.byType(RichText)),
  );
  final toScreen = paragraph.getTransformTo(null);
  final glyph = MatrixUtils.transformRect(
    toScreen,
    paragraph
        .getBoxesForSelection(
          TextSelection(
            baseOffset: 0,
            extentOffset: paragraph.text.toPlainText().length,
          ),
        )
        .map((box) => box.toRect())
        .reduce((a, b) => a.expandToInclude(b)),
  );
  return [
    if (glyph.left < room.left - 0.5 ||
        glyph.top < room.top - 0.5 ||
        glyph.right > room.right + 0.5 ||
        glyph.bottom > room.bottom + 0.5)
      'the letter $glyph is not whole inside $room',
    if ((glyph.center - room.center).distance > 1.5)
      'the letter $glyph is not centred in $room',
    if (!mayShrink && (toScreen.entry(0, 0) - 1).abs() > 0.001)
      'the letter is scaled by ${toScreen.entry(0, 0)}',
  ];
}

void main() {
  setUpAll(loadRealFonts);

  group('M68: the letter in place of a photo at every text size', () {
    for (final scale in [1.0, 1.3, 1.6, 2.0]) {
      testWidgets('M68: text size $scale: whole and centred in the eaten and '
          'the planned tile', (tester) async {
        setTextScale(tester, scale);
        final harness = await mealDay(
          eaten: [food('e1', 'Wurst', MealType.dinner, hour: 19)],
          planned: [food('p1', 'Skyr', MealType.dinner, hour: 19)],
          view: FoodListView.bars,
        );
        await harness.pumpDiary(tester);
        await settle(tester);

        final eaten = find.descendant(
          of: find.byKey(MealBarKeys.image('e1')),
          matching: find.byType(AppImagePlaceholder),
        );
        final frame = find.byKey(MealBarKeys.imageFrame('p1'));
        final faults = [
          ..._faults(
            tester,
            scope: eaten,
            room: tester.getRect(eaten),
            mayShrink: scale > 1,
          ).map((f) => 'eaten: $f'),
          ..._faults(
            tester,
            scope: find.byKey(MealBarKeys.imageLetter('p1')),
            // Inside the dashes of the frame.
            room: tester.getRect(frame).deflate(AppGraphit.dashedFrameWidth),
            mayShrink: scale > 1,
          ).map((f) => 'planned: $f'),
        ];
        expect(faults, isEmpty, reason: faults.join('\n'));
      });
    }
  });
}
