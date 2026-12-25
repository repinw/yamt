// K28 (Look) of the kochmodus criteria (phone test 2026-12-22, seen
// "weggelass / en"): on the tile of a step the state of a line never breaks
// inside a word, at any text size. "weggelassen" stands whole; "nicht gewogen"
// (was "zählt nicht mit" until 2026-12-25, P43) may wrap between words only.
// Nothing is cut off or overflows.
//
// Every word of the state must stand on one line, even when the tile is
// narrow: the tile has to give the word room, not break it. The real font
// (Geist) is loaded: the test font is wider than any phone shows.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

/// Fails if one of [words] of [paragraph] is split across lines.
void _expectWordsWhole(
  WidgetTester tester,
  Finder paragraph,
  List<String> words,
) {
  final render = tester.renderObject<RenderParagraph>(paragraph);
  final text = plainWords(render.text.toPlainText());
  for (final word in words) {
    final start = text.indexOf(word);
    expect(start, isNot(-1), reason: '"$word" is in "$text"');
    final lines = render
        .getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + word.length),
        )
        .map((box) => ((box.top + box.bottom) / 2).round())
        .toSet();
    expect(
      lines.length,
      1,
      reason: '"$word" is split across ${lines.length} lines in "$text"',
    );
  }
}

void main() {
  late KochmodusCookingHarness harness;

  // The real font (Geist): the tile's bigger title is wider in the test font
  // than a column, which no phone shows.
  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // [line] is left out, or "nicht gewogen" as an old stored cooking stores
  // it (ignored without the field, by its text); its tile says [state], made
  // of [words].
  for (final (line, mention, state, words) in [
    ('1 TL Kümmel', 'Kümmel', 'weggelassen', ['weggelassen']),
    ('200 ml Wasser', 'Wasser', 'nicht gewogen', ['nicht', 'gewogen']),
  ]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      for (final width in [320.0, 360.0, 411.0]) {
        testWidgets('K28: the state "$state" breaks only between words at '
            'text scale $scale, width $width', (tester) async {
          final errors = FlutterErrorLog();
          try {
            await openTextStep(
              tester,
              harness,
              lines: [line],
              steps: ['$mention zugeben.'],
              stepLines: [
                [(0, mention)],
              ],
              ignored: const {0},
              width: width,
              textScale: scale,
              theme: AppTheme.light(),
            );

            final tile = find.byKey(tileKey('line-0'));
            expect(tile, findsOneWidget);
            final paragraph = paragraphWhere(
              (text) => text.contains(state),
              within: tile,
              description: 'the state "$state" on the tile',
            );
            expect(paragraph, findsOneWidget);
            _expectWordsWhole(tester, paragraph, words);
            expectShownInFull(tester, paragraph);
            expectNotClipped(tester, paragraph, 'the state "$state"');
            expectOnlyKnownErrors(errors);
          } finally {
            errors.stop();
          }
          await closePage(tester);
        });
      }
    }
  }
}
