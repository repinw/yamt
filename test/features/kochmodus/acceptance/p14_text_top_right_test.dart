import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'p13_pick_harness.dart';

// P13 and P14: the text of the sheet stands at the top right of the row, on
// the line of the name: the free amount in the accent colour, "nur … da" in
// the warning colour, "typische Werte" and "für … verplant" in grey.

const _rice = PlainFood('reis-roh', 'Reis, roh');

Future<PickWindow> _open(WidgetTester tester) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine('240 g Reis (roh)'),
    stock: [
      macroFood('lang', 'Langkornreis', 800),
      macroFood('basmati', 'Basmatireis', 180),
      macroFood('reis', 'Reis', 300),
    ],
    others: [
      risotto({'lang': 240, 'reis': 300}),
    ],
    seams: const PickSeams(plainFoods: [_rice]),
  );
  await w.tapCard('Hab ich');
  return w;
}

Color? _color(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderParagraph>(text.first).text.style?.color;

FoodLabelColors _colors(WidgetTester tester) =>
    FoodLabelColors.of(tester.element(find.byKey(pickSheetKey)));

void main() {
  setUpAll(loadRealFonts);
  group('P14 text at the top right', () {
    for (final (item, name, text) in [
      ('lang', 'Langkornreis', '560 g da'),
      ('basmati', 'Basmatireis', 'nur 180 g da'),
      ('reis', 'Reis', 'für Risotto verplant'),
    ]) {
      testWidgets('P14: the row "$name" says "$text" on the line of its '
          'name, at its right', (tester) async {
        final w = await _open(tester);

        final row = w.pickRow(item);
        final name0 = find.descendant(of: row, matching: find.text(name));
        final end = find.descendant(of: row, matching: find.text(text));

        expect(end, findsOneWidget);
        expect(
          tester.getCenter(end).dy,
          closeTo(tester.getCenter(name0).dy, 6),
        );
        expect(
          tester.getTopLeft(end).dx,
          greaterThan(tester.getTopRight(name0).dx - 1),
        );
      });
    }

    testWidgets('P14: "560 g da" in the accent colour, "nur 180 g da" in the '
        'warning colour, "für Risotto verplant" in grey', (tester) async {
      final w = await _open(tester);
      final colors = _colors(tester);

      Finder at(String item, String text) =>
          find.descendant(of: w.pickRow(item), matching: find.text(text));
      expect(_color(tester, at('lang', '560 g da')), colors.accentText);
      expect(_color(tester, at('basmati', 'nur 180 g da')), colors.low);
      expect(_color(tester, at('reis', 'für Risotto verplant')), colors.muted);
    });

    testWidgets('P14: the card of the plain food says "typische Werte" in '
        'grey at the top right', (tester) async {
      final w = await _open(tester);

      final end = find.descendant(
        of: pickPlain('reis-roh'),
        matching: find.text('typische Werte'),
      );
      expect(end, findsOneWidget);
      expect(_color(tester, end), _colors(tester).muted);
      expect(
        tester.getCenter(end).dy,
        closeTo(
          tester
              .getCenter(
                find.descendant(
                  of: pickPlain('reis-roh'),
                  matching: find.text('Reis, roh'),
                ),
              )
              .dy,
          6,
        ),
      );
      expect(w.sheet, findsOneWidget);
    });
  });
}
