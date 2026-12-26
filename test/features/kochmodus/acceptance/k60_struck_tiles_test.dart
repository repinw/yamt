// K60 (Look): on a tile an ingredient that is left out is struck through, as
// on "Fertig gekocht"; a line that only says "nicht gewogen" is not (here a
// line of an old stored cooking: ignored, without the list of the field).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

  for (final (line, mention, ignored, struck, name) in [
    ('1 TL Kümmel', 'Kümmel', true, true, 'left out: struck'),
    (
      '200 ml Wasser',
      'Wasser',
      true,
      false,
      '"nicht gewogen" (old cooking): not struck',
    ),
    ('1 TL Kümmel', 'Kümmel', false, false, 'counted: not struck'),
  ]) {
    testWidgets('K60: the tile of "$line", $name', (tester) async {
      await openTextStep(
        tester,
        harness,
        lines: [line],
        steps: ['$mention zugeben.'],
        stepLines: [
          [(0, mention)],
        ],
        ignored: ignored ? const {0} : const {},
        theme: AppTheme.light(),
      );

      // The amount and the name stand in two texts (K10); both are struck
      // or neither is.
      final texts = tester.widgetList<Text>(
        find.descendant(
          of: find.byKey(tileKey('line-0')),
          matching: find.byType(Text),
        ),
      );
      final parts = splitTitle(line);
      for (final part in [parts.amount, parts.name]) {
        final text = texts.singleWhere((each) => textOf(each) == part);
        expect(
          text.style!.decoration == TextDecoration.lineThrough,
          struck,
          reason: '"$part"',
        );
      }
      await closePage(tester);
    });
  }
}
