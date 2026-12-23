// K28 (Look) of the kochmodus criteria: the tile of a left-out line gives its
// state word room ("weggelassen" stands whole), so it is at least as wide as
// the others; the other tiles keep their width and nothing overflows. Four
// lines under one step, the second one left out.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_tiles.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  // The real font (Geist): the tile's bigger title is wider in the test font
  // than a column, which no phone shows.
  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('K28: a left-out tile among four tiles is wider, the others '
        'keep their width at text scale $scale', (tester) async {
      final errors = FlutterErrorLog();
      try {
        await openTextStep(
          tester,
          harness,
          lines: const [
            '1 Zwiebel',
            '1 TL Kümmel',
            '1 Dose Mais',
            '200 g Mehl',
          ],
          steps: const ['Zwiebel, Kümmel, Mais und Mehl zugeben.'],
          stepLines: const [
            [(0, 'Zwiebel'), (1, 'Kümmel'), (2, 'Mais'), (3, 'Mehl')],
          ],
          ignored: const {1},
          width: 411,
          textScale: scale,
          theme: AppTheme.light(),
        );

        double widthOf(String id) =>
            tester.getSize(find.byKey(tileKey(id))).width;

        // A tile that needs no more room than its share keeps that width; the
        // left-out tile has at least that much and, where its word needs more,
        // more (with the real font the word fits the share at text scale
        // 1.0).
        final tiles = tester.getSize(find.byType(KochmodusStepTiles)).width;
        final columns = scale > kochmodusLargeText
            ? AppGraphit.stepTileColumnsLargeText
            : AppGraphit.stepTileColumns;
        final share = (tiles - AppSpacing.xs * (columns - 1)) / columns;
        expect(widthOf('line-0'), moreOrLessEquals(share, epsilon: 0.5));
        expect(widthOf('line-1'), greaterThanOrEqualTo(share - 0.5));
        final room = tester.getRect(find.byType(KochmodusStepTiles));
        for (final id in ['line-0', 'line-1', 'line-2', 'line-3']) {
          expect(
            tester.getRect(find.byKey(tileKey(id))).right,
            lessThanOrEqualTo(room.right + 0.5),
            reason: '$id stays inside the tiles',
          );
        }
        final state = paragraphWhere(
          (text) => text.contains('weggelassen'),
          within: find.byKey(tileKey('line-1')),
        );
        final render = tester.renderObject<RenderParagraph>(state);
        final text = plainWords(render.text.toPlainText());
        final at = text.indexOf('weggelassen');
        final lines = render
            .getBoxesForSelection(
              TextSelection(baseOffset: at, extentOffset: at + 11),
            )
            .map((box) => ((box.top + box.bottom) / 2).round())
            .toSet();
        expect(lines.length, 1, reason: '"weggelassen" is on one line');
        expectOnlyKnownErrors(errors);
      } finally {
        errors.stop();
      }
      await closePage(tester);
    });
  }
}
