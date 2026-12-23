// K27 (Look) of the kochmodus criteria (phone test 2026-12-22, seen
// "... und 2 / Knoblauchzehen anbraten."; every number in digits since
// nothing is marked any more, K11): in the sentence of a step a number written
// in digits never stands alone at the end of a line. It stays on one line with
// the word after it, at any text size, as far as that pair fits the width.
//
// The test font is wider than the real one, so the tests build the line
// themselves: filler words so that the number ends a line and the next word
// does not fit behind it. With a plain space between them the break falls
// there; the no-break space keeps them together.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'step_text_harness.dart';

/// A row of the table of K27: the sentence `before number word after`, in
/// which `part` (the number with the word behind it) must stay on one line.
typedef _Row = ({
  String before,
  String number,
  String word,
  String after,
  String part,
});

const _rows = <_Row>[
  (
    before: '',
    number: '2',
    word: 'Knoblauchzehen',
    after: ' anbraten.',
    part: '2 Knoblauchzehen',
  ),
  (before: '', number: '2', word: 'EL', after: ' Öl zugeben.', part: '2 EL'),
  (
    before: '',
    number: '10',
    word: 'Minuten',
    after: ' köcheln lassen.',
    part: '10 Minuten',
  ),
  (
    before: 'Stufe ',
    number: '3',
    word: 'das',
    after: ' Öl erhitzen.',
    part: '3 das',
  ),
];

/// The screen width per text scale: the test font is one em per letter, so the
/// long words need a wide screen.
const _screens = <(double, double)>[(1.0, 560), (1.3, 700), (2.0, 1000)];

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<RenderParagraph> open(
    WidgetTester tester,
    KochmodusCookingHarness harness,
    String step, {
    required double width,
    double? textScale,
    ThemeData? theme,
  }) async {
    await openTextStep(
      tester,
      harness,
      lines: const ['2 EL Öl'],
      steps: [step],
      stepLines: const [[]],
      width: width,
      textScale: textScale,
      theme: theme,
    );
    return tester.renderObject<RenderParagraph>(
      paragraphWhere(
        (words) => words == plainWords(step),
        description: 'the sentence of the step',
      ),
    );
  }

  /// The width of `text` set as the sentence `render` is.
  double widthOf(RenderParagraph render, String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: render.text.style),
      textDirection: TextDirection.ltr,
      textScaler: render.textScaler,
    )..layout();
    addTearDown(painter.dispose);
    return painter.width;
  }

  for (final (scale, width) in _screens) {
    for (final row in _rows) {
      testWidgets('K27: "${row.part}" stays on one line at text scale $scale', (
        tester,
      ) async {
        final plainStep = '${row.before}${row.number} ${row.word}${row.after}';
        final probe = await open(
          tester,
          harness,
          plainStep,
          width: width,
          textScale: scale,
        );
        final probeRoom = probe.constraints.maxWidth;
        final padding = width - probeRoom;
        final filler = widthOf(probe, 'und ');
        final end = '${row.before}${row.number}';
        // As many fillers as keep the number on the first line.
        final count = ((probeRoom - widthOf(probe, end)) / filler).floor();
        final fillers = 'und ' * count;
        // The room is chosen from the measured text: the number ends the
        // line, and half of " word" is left over, so the word cannot fit.
        final lineEnd = widthOf(probe, '$fillers$end');
        final room = lineEnd + widthOf(probe, ' ${row.word}') / 2;
        expect(
          widthOf(probe, '$fillers$end ${row.word}'),
          greaterThan(room),
          reason: 'the word does not fit behind the number',
        );
        expect(
          lineEnd,
          lessThanOrEqualTo(room),
          reason: 'the number ends the first line',
        );
        await closePage(tester);

        final render = await open(
          tester,
          await KochmodusCookingHarness.open(),
          '$fillers$plainStep',
          width: room + padding,
          textScale: scale,
        );
        final paragraph = paragraphWhere(
          (words) => words.endsWith(plainStep),
          description: 'the sentence of the step',
        );
        expect(render.constraints.maxWidth, closeTo(room, 0.01));
        final checked = expectPartsOnOneLine(tester, paragraph, [row.part]);
        expect(checked, 1, reason: 'the part fits the width and was checked');
        await closePage(tester);
      });
    }
  }

  // The pair "2 Knoblauchzehen" is 768 px wide in the test font at text scale
  // 2.0. At width 790 the room is 758 px: the pair does not fit, the word
  // alone (672 px) does, so the break sits between "2" and the word and the
  // word is whole. At width 810 the room is 778 px and the pair stays on one
  // line.
  const startStep = '2 Knoblauchzehen anbraten in der Pfanne.';

  Future<RenderParagraph> openStartLarge(
    WidgetTester tester,
    double width,
  ) async {
    await openTextStep(
      tester,
      harness,
      lines: const ['2 EL Öl'],
      steps: const [startStep],
      stepLines: const [[]],
      width: width,
      textScale: 2,
    );
    return tester.renderObject<RenderParagraph>(
      paragraphWhere(
        (words) => words.contains('anbraten') && words.contains('Pfanne'),
        description: 'the sentence of the step',
      ),
    );
  }

  int lineOf(RenderParagraph render, int index) {
    final box = render
        .getBoxesForSelection(
          TextSelection(baseOffset: index, extentOffset: index + 1),
        )
        .first;
    return ((box.top + box.bottom) / 2).round();
  }

  testWidgets('K27: at width 790 "2 Knoblauchzehen" does not fit: the break '
      'is between "2" and "Knoblauchzehen", the word is whole', (tester) async {
    final render = await openStartLarge(tester, 790);

    expect(render.constraints.maxWidth, 758);
    final words = plainWords(render.text.toPlainText());
    final food = words.indexOf('Knoblauchzehen');
    final lines = {
      for (var i = food; i < food + 'Knoblauchzehen'.length; i++)
        lineOf(render, i),
    };
    expect(lines.length, 1, reason: '"Knoblauchzehen" is not cut');
    expect(
      lineOf(render, 0),
      isNot(lineOf(render, food)),
      reason: 'the "2" stands on the line before the word',
    );
    await closePage(tester);
  });

  testWidgets('K27: at width 810 "2 Knoblauchzehen" fits and stays on one '
      'line', (tester) async {
    final render = await openStartLarge(tester, 810);

    expect(render.constraints.maxWidth, 778);
    final words = plainWords(render.text.toPlainText());
    final food = words.indexOf('Knoblauchzehen');
    expect(
      lineOf(render, 0),
      lineOf(render, food),
      reason: '"2" and "Knoblauchzehen" are on one line',
    );
    await closePage(tester);
  });

  group('with Bold Text on', () => boldTextTests(() => harness));
}

// With the system's Bold Text on, the sentence is set bold (w700); the real
// font (Geist) is wider per weight, the test font is not. At a room that the
// pair "2 Knoblauchzehen" just fits as the sentence shows it, "2" must not
// stand alone at the end of the line.
// Big text, so that the room of the pair is wide enough for the other widgets
// of the page.
const _scale = 2.0;

void boldTextTests(KochmodusCookingHarness Function() harness) {
  setUpAll(loadAppFonts);

  testWidgets('K27: with Bold Text on, "2 Knoblauchzehen" stays on one line '
      'where it fits as shown', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(boldText: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final theme = AppTheme.light();
    const screen = 600.0;

    Future<RenderParagraph> open(
      KochmodusCookingHarness harness,
      String step,
    ) async {
      await openTextStep(
        tester,
        harness,
        lines: const ['2 EL Öl'],
        steps: [step],
        stepLines: const [[]],
        width: screen,
        textScale: _scale,
        theme: theme,
      );
      return tester.renderObject<RenderParagraph>(
        paragraphWhere(
          (words) => words.contains('anbraten'),
          description: 'the sentence of the step',
        ),
      );
    }

    // First look at the page as it sets the sentence.
    final probe = await open(harness(), '2 Knoblauchzehen anbraten.');
    final padding = screen - probe.constraints.maxWidth;
    final sentence = probe.text.style!;
    final scaler = probe.textScaler;
    double widthOf(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: sentence),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      addTearDown(painter.dispose);
      return painter.width;
    }

    // The room is the pair's width as the sentence shows it (bold), a hair
    // more.
    final room = widthOf('2 Knoblauchzehen') + 0.5;
    // Words before the pair so that "2" ends the first line and the word
    // does not fit behind it.
    final count = ((room - widthOf('2')) / widthOf('und ')).floor();
    await closePage(tester);

    final render = await open(
      await KochmodusCookingHarness.open(),
      '${'und ' * count}2 Knoblauchzehen anbraten.',
    );
    tester.view.physicalSize = Size(room + padding, 3000);
    await tester.pump();
    expect(render.constraints.maxWidth, closeTo(room, 0.01));

    final words = plainWords(render.text.toPlainText());
    final two = words.indexOf('2 Knoblauchzehen');
    final food = words.indexOf('Knoblauchzehen');
    double lineOf(int index) {
      final box = render
          .getBoxesForSelection(
            TextSelection(baseOffset: index, extentOffset: index + 1),
          )
          .first;
      return (box.top + box.bottom) / 2;
    }

    expect(
      lineOf(two),
      lineOf(food),
      reason:
          '"2" and "Knoblauchzehen" are on one line (room $room px, the '
          'pair needs ${room - 0.5} px)',
    );
    await closePage(tester);
  });
}
