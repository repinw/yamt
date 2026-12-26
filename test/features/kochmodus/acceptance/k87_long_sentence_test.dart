// K87 (Look): a step sentence longer than 120 characters stands one text size
// smaller than a short one; up to 120 characters it stands as before. Both
// follow the user's text size; the sentence reads as in the recipe (K11).
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

const _long =
    'Das Öl in einer großen Pfanne erhitzen und das Hackfleisch darin '
    'krümelig braten. Lauch, Paprika und Tomatenmark zugeben und 5 Minuten '
    'mitbraten. Mit der Gemüsebrühe ablöschen und die Hörnchennudeln '
    'dazugeben.';
const _short = 'Crème fraîche unterrühren und mit Petersilie bestreuen.';

// A sentence of exactly [length] characters without digits.
String _of(int length) {
  final words = StringBuffer();
  while (words.length < length) {
    words.write('Rühren ');
  }
  final text = words.toString().substring(0, length - 1);
  final whole = text.endsWith(' ') ? '${text.substring(0, length - 2)}n' : text;
  return '$whole.';
}

void main() {
  setUpAll(loadAppFonts);

  // The scaled size of the letters of the sentence on screen.
  Future<double> shown(
    WidgetTester tester,
    String text, {
    double scale = 1.0,
  }) async {
    // One page per harness: each measurement opens its own.
    final harness = await KochmodusCookingHarness.open();
    await openTextStep(
      tester,
      harness,
      lines: const ['1 Zwiebel'],
      steps: [text],
      stepLines: const [
        [(0, 'Zwiebel')],
      ],
      width: 411,
      textScale: scale,
      theme: AppTheme.light(),
    );
    final finder = sentence(text);
    expect(
      finder,
      findsOneWidget,
      reason: 'the sentence reads as in the recipe',
    );
    final paragraph = tester.renderObject<RenderParagraph>(finder);
    final size = paragraph.textScaler.scale(paragraph.text.style!.fontSize!);
    await tester.pumpWidget(const SizedBox.shrink());
    return size;
  }

  testWidgets('K87: the long example sentence is smaller than the short one', (
    tester,
  ) async {
    expect(_long.length, greaterThan(120));
    expect(_short.length, lessThanOrEqualTo(120));

    final long = await shown(tester, _long);
    final short = await shown(tester, _short);

    expect(long, lessThan(short));
  });

  testWidgets('K87: 120 characters stand as a short sentence, 121 smaller', (
    tester,
  ) async {
    final short = await shown(tester, _short);

    expect(await shown(tester, _of(120)), short);
    expect(await shown(tester, _of(121)), lessThan(short));
  });

  testWidgets('K87: both follow the text size of the user', (tester) async {
    for (final text in [_long, _short]) {
      final normal = await shown(tester, text);
      final big = await shown(tester, text, scale: 1.5);

      expect(big, greaterThan(normal), reason: 'bigger text size, bigger text');
    }
    final bigLong = await shown(tester, _long, scale: 1.5);
    final bigShort = await shown(tester, _short, scale: 1.5);
    expect(bigLong, lessThan(bigShort), reason: 'one size smaller at 1.5 too');
  });
}
