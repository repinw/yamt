// K74 (Look): the hint "Suchen" of the pick window stands whole on one line on
// a phone 360 wide, also at text size 1.3.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'p13_pick_harness.dart';

void main() {
  setUpAll(loadRealFonts);

  for (final textScale in [1.0, 1.3]) {
    testWidgets('K74: text size $textScale: the hint "Suchen" stands whole '
        'on one line', (tester) async {
      final w = await PickWindow.open(
        tester,
        run: oneLine('400 g Hack'),
        textScale: textScale,
      );
      await w.tapCard('Hab ich');

      final hint = tester.renderObject<RenderParagraph>(
        find.descendant(of: w.field, matching: find.text('Suchen')),
      );
      final tops = hint
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 6),
          )
          .map((box) => box.top.round())
          .toSet();
      expect(tops, hasLength(1), reason: 'the hint stands on one line');
      expect(hint.didExceedMaxLines, isFalse, reason: 'nothing is cut');
      expect(tester.takeException(), isNull);
    });
  }
}
