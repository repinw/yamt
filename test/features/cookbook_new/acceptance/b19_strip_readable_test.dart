// B19: the numbers and letters of the strip of values can be read, in the
// light and the dark design.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'recipe_page_harness.dart';

double _contrast(Color a, Color b) {
  final high = math.max(a.computeLuminance(), b.computeLuminance());
  final low = math.min(a.computeLuminance(), b.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

// Every piece of text under [span] with the color it is drawn in.
Iterable<(String, Color)> _inked(InlineSpan span, Color? inherited) sync* {
  if (span is! TextSpan) return;
  final color = span.style?.color ?? inherited;
  if (span.text case final text? when text.trim().isNotEmpty) {
    yield (text.trim(), color!);
  }
  for (final child in span.children ?? const <InlineSpan>[]) {
    yield* _inked(child, color);
  }
}

void main() {
  setUpAll(loadRealFonts);

  for (final brightness in Brightness.values) {
    testWidgets('B19: in ${brightness.name} mode each value and letter of the '
        'strip has a contrast of 4.5 : 1', (tester) async {
      await openRecipePage(tester, brightness: brightness);

      final strip = find.byKey(key('recipe-values'));
      final ground = tester.widget<ColoredBox>(strip).color;
      final read = [
        for (final text in tester.widgetList<RichText>(
          find.descendant(of: strip, matching: find.byType(RichText)),
        ))
          ..._inked(text.text, null),
      ];
      expect(
        read.map((piece) => plain(piece.$1)),
        containsAll(['10 g', '40 g']),
      );
      for (final (text, color) in read) {
        expect(
          _contrast(Color.alphaBlend(color, ground), ground),
          greaterThanOrEqualTo(4.5),
          reason: '"$text" on the strip, ${brightness.name} mode',
        );
      }
    });
  }

  testWidgets('B19: on a dark page the strip stands apart from the page', (
    tester,
  ) async {
    await openRecipePage(tester, brightness: Brightness.dark);

    final strip = find.byKey(key('recipe-values'));
    final ground = tester.widget<ColoredBox>(strip).color;
    final page = tester
        .widget<Scaffold>(find.byType(Scaffold))
        .backgroundColor!;
    expect(ground.computeLuminance(), greaterThan(page.computeLuminance()));
    expect(ground.computeLuminance(), lessThan(0.1), reason: 'a dark surface');
  });
}
