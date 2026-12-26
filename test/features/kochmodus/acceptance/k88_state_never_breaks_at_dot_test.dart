// K88 (Look): "nicht gewogen · ≈ 3 g" on a tile stands on one line, or breaks
// as "nicht gewogen" over "≈ 3 g" without the dot: no line of it begins or
// ends with "·". "nicht gewogen" and "≈ 3 g" each stay whole (K62). At text
// size 1.0, 1.3 and 2.0, at a step and on "Bereitlegen", in four, three and
// two columns. The lines are read from the laid-out paragraph, not from the
// string.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'recipe_step_acceptance_harness.dart';

/// The lines of [paragraph] as laid out, one string each, white space cut:
/// every character goes to the line whose top its box has.
List<String> _laidOutLines(RenderParagraph paragraph) {
  final text = plainWords(paragraph.text.toPlainText());
  final lines = <double, StringBuffer>{};
  for (var i = 0; i < text.length; i++) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: i, extentOffset: i + 1),
    );
    if (boxes.isEmpty) continue;
    final top = double.parse(boxes.first.top.toStringAsFixed(1));
    (lines[top] ??= StringBuffer()).write(text[i]);
  }
  final tops = lines.keys.toList()..sort();
  return [for (final top in tops) lines[top].toString().trim()];
}

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  for (final mise in [false, true]) {
    for (final (width, scale, columns) in [
      (411.0, 1.0, mise ? 3 : 4),
      (360.0, 1.0, mise ? 3 : 4),
      (320.0, 1.0, 3),
      (411.0, 1.3, 3),
      (360.0, 1.3, 3),
      (411.0, 2.0, 2),
      (320.0, 2.0, 2),
    ]) {
      testWidgets('K88: ${mise ? '"Bereitlegen"' : 'a step'}, $width wide, '
          'text size $scale ($columns columns): "nicht gewogen · ≈ 3 g" '
          'never begins or ends a line with "·"', (tester) async {
        await openLines(
          tester,
          harness,
          lines: const ['1 Prise(n) Zucker'],
          foods: const ['Zucker'],
          settlements: [
            assigned({'est': 3}),
          ],
          stock: [stockItem('est', 100).copyWith(name: 'Zucker')],
          mise: mise,
          estimated: const {'line-0'},
          edits: {
            0: (line) => line.copyWith(addedItemIds: const ['est']),
          },
          width: width,
          textScale: scale,
          theme: AppTheme.light(),
        );
        final tile = mise ? prepTile(0) : find.byKey(tileKey('line-0'));
        final state = paragraphWhere(
          (words) => words.contains('nicht gewogen') && words.contains('≈'),
          within: tile,
        );
        expect(state, findsOneWidget, reason: 'the state of the tile');

        final lines = _laidOutLines(
          tester.renderObject<RenderParagraph>(state),
        );

        expect(lines, isNotEmpty);
        for (final line in lines) {
          expect(line, isNot(startsWith('·')), reason: 'lines: $lines');
          expect(line, isNot(endsWith('·')), reason: 'lines: $lines');
        }
        expectPartsOnOneLine(tester, state, ['nicht gewogen', '≈ 3 g']);
      });
    }
  }

  testWidgets('K88: on a tile wide enough "nicht gewogen · ≈ 5 g" stands on '
      'one line with the dot', (tester) async {
    await openLines(
      tester,
      harness,
      lines: const ['2 TL Paprikapulver'],
      foods: const ['Paprikapulver'],
      settlements: [
        assigned({'est': 5}),
      ],
      stock: [stockItem('est', 100).copyWith(name: 'Paprikapulver')],
      mise: true,
      estimated: const {'line-0'},
      edits: {
        0: (line) => line.copyWith(addedItemIds: const ['est']),
      },
      width: 800,
      theme: AppTheme.light(),
    );
    final state = paragraphWhere(
      (words) => words.contains('nicht gewogen') && words.contains('≈'),
      within: prepTile(0),
    );
    expect(state, findsOneWidget);

    expect(_laidOutLines(tester.renderObject<RenderParagraph>(state)), [
      'nicht gewogen · ≈ 5 g',
    ]);
  });
}
