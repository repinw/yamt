// K90 (Look): "Wiegen" of a line breaks no word of its title or of the line
// below; "Optionen" stays whole at the top right and covers no text.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'after_phone_test_harness.dart';

const _title = '200 g Rinderhackfleisch';
const _sub = 'Rinderhackfleisch gemischt';

void main() {
  setUpAll(loadAppFonts);

  // Every word of [words] stands on one line.
  void expectWholeWords(WidgetTester tester, String words) {
    final paragraph = tester.renderObject<RenderParagraph>(paragraphOf(words));
    var start = 0;
    for (final word in words.split(' ')) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: start + word.length),
      );
      expect(
        {for (final box in boxes) box.top.round()},
        hasLength(1),
        reason: '"$word" breaks',
      );
      start += word.length + 1;
    }
  }

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('K90: at text size $scale no word of the head breaks, and '
        '"Optionen" covers none', (tester) async {
      await openSheetAlone(
        tester,
        (context) => KochmodusWeighSheet.showLine(
          context,
          title: _title,
          sub: _sub,
          line: (
            picture: const SizedBox.square(dimension: AppGraphit.rowTile),
            options: (_) async => null,
          ),
        ),
        textScale: scale,
      );

      expect(tester.takeException(), isNull);
      expectWholeWords(tester, _title);
      expectWholeWords(tester, _sub);
      final button = tester.getRect(find.byKey(KochmodusWeighSheet.optionsKey));
      expect(button.height, greaterThanOrEqualTo(AppGraphit.buttonHeight));
      expect(button.right, lessThanOrEqualTo(411));
      for (final words in [_title, _sub]) {
        expect(
          tester.getRect(paragraphOf(words)).overlaps(button),
          isFalse,
          reason: '"Optionen" covers "$words"',
        );
      }
      expect(
        button.top,
        lessThanOrEqualTo(tester.getRect(paragraphOf(_title)).top),
      );
      expect(find.text('Optionen'), findsOneWidget);
    });
  }

  testWidgets('K90: at text size 1.0 the title is not shrunk', (tester) async {
    await openSheetAlone(
      tester,
      (context) => KochmodusWeighSheet.showLine(
        context,
        title: _title,
        sub: _sub,
        line: (
          picture: const SizedBox.square(dimension: AppGraphit.rowTile),
          options: (_) async => null,
        ),
      ),
    );

    final paragraph = tester.renderObject<RenderParagraph>(paragraphOf(_title));
    expect(
      tester.getRect(paragraphOf(_title)).width,
      moreOrLessEquals(paragraph.size.width),
    );
  });
}
