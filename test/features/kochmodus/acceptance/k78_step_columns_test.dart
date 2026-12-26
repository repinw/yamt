// K78 (changed 2026-12-25): at a step the tiles stand in four columns at text
// size 1.0 (three on a phone narrower than 360), three at 1.3, two from 1.5.
// "Bereitlegen" keeps three, three, two (k78_equal_columns_test.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  const lines = [
    '240 g Reis',
    '800 g Spitzkohl',
    '1 Zwiebel',
    '200 g Möhren',
    '500 g Hack',
    '2 Zehen Knoblauch',
    '40 ml Sojasoße',
    '1 TL Kümmel',
  ];
  const foods = [
    'Reis',
    'Spitzkohl',
    'Zwiebel',
    'Möhren',
    'Hack',
    'Knoblauch',
    'Sojasoße',
    'Kümmel',
  ];

  for (final (width, scale, count) in [
    (411.0, 1.0, 4),
    (360.0, 1.0, 4),
    (359.0, 1.0, 3),
    (320.0, 1.0, 3),
    (411.0, 1.3, 3),
    (360.0, 1.3, 3),
    (411.0, 1.5, 2),
    (411.0, 2.0, 2),
    (320.0, 2.0, 2),
  ]) {
    testWidgets('K78: a step at $width wide, text size $scale: $count '
        'columns of equal width, nothing overflows', (tester) async {
      await openTextStep(
        tester,
        harness,
        lines: lines,
        steps: [foods.join(', ')],
        stepLines: [
          [for (var i = 0; i < foods.length; i++) (i, foods[i])],
        ],
        width: width,
        textScale: scale,
        theme: AppTheme.light(),
      );

      expect(tester.takeException(), isNull);
      expect(allTiles, findsNWidgets(lines.length));
      final lefts = {
        for (var i = 0; i < lines.length; i++)
          tester.getTopLeft(find.byKey(tileKey('line-$i'))).dx.round(),
      };
      expect(lefts, hasLength(count), reason: 'the left edges: $lefts');
      final widths = {
        for (var i = 0; i < lines.length; i++)
          tester
              .getSize(find.byKey(tileKey('line-$i')))
              .width
              .toStringAsFixed(1),
      };
      expect(widths, hasLength(1), reason: 'equal columns: $widths');
      for (var i = 0; i < lines.length; i++) {
        expect(
          tester.getRect(find.byKey(tileKey('line-$i'))).right,
          lessThanOrEqualTo(width),
        );
      }
    });
  }
}
