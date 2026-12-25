import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'p13_pick_harness.dart';

// P27 (Look): text size 1.3 and 2.0 on a phone 360 dp wide, light and dark.
// It tests the decisions, not pixels: the words stay whole, a number stays
// with its unit, nothing overflows. Whether it still reads well is phone
// only. Needs the window of #940.

const _longName = 'Basmati Langkornreis Vollkorn naturbelassen';

Future<PickWindow> _open(
  WidgetTester tester,
  double scale,
  ThemeData theme, {
  bool window = true,
}) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine('240 g Reis (roh)'),
    stock: [
      macroFood('basmati', _longName, 180),
      macroFood('lang', 'Langkornreis', 800),
    ],
    textScale: scale,
    theme: theme,
  );
  if (window) await w.tapCard('Hab ich');
  return w;
}

void main() {
  setUpAll(loadRealFonts);
  group('P27', () {
    for (final scale in [1.3, 2.0]) {
      for (final (mode, theme) in [
        ('light', AppTheme.light()),
        ('dark', AppTheme.dark()),
      ]) {
        final where = 'at $scale, $mode';

        testWidgets('P27: the card answers show their words whole $where', (
          tester,
        ) async {
          final w = await _open(tester, scale, theme, window: false);

          final short = tester.getSize(
            find.descendant(of: w.card, matching: find.text('Kaufen')),
          );
          final long = tester.getSize(
            find.descendant(of: w.card, matching: find.text('Austauschen')),
          );
          expect(long.height, closeTo(short.height, 1), reason: 'one line');
          expectShownInFull(
            tester,
            find.descendant(of: w.card, matching: find.text('Nicht wiegen')),
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('P27: "Für 240 g Reis (roh)" keeps "240 g" together and '
            '"nur 180 g da" keeps "180 g" $where', (tester) async {
          final w = await _open(tester, scale, theme);

          expectPartsOnOneLine(
            tester,
            paragraphOf('Für 240 g Reis (roh)', within: w.sheet),
            ['240 g'],
          );
          expectPartsOnOneLine(
            tester,
            paragraphOf('nur 180 g da', within: w.pickRow('basmati')),
            ['180 g'],
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('P27: the rows show their names in full and overflow '
            'nothing $where', (tester) async {
          final w = await _open(tester, scale, theme);

          expectShownInFull(
            tester,
            paragraphWhere(
              (words) => words.contains('Vollkorn'),
              within: w.pickRow('basmati'),
              description: 'the long name',
            ),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('P27: at 2.0 the kcal stand below the name of a row (K47)', (
      tester,
    ) async {
      final w = await _open(tester, 2, AppTheme.light());

      final name = paragraphWhere(
        (words) => words.contains('Vollkorn'),
        within: w.pickRow('basmati'),
        description: 'the name',
      );
      final kcal = paragraphWhere(
        (words) => words.contains('kcal'),
        within: w.pickRow('basmati'),
        description: 'the kcal',
      );
      expect(
        tester.getTopLeft(kcal).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(name).dy),
      );
    });
  });
}
