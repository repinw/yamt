// K29 (Look, phone test 2026-12-23) of the kochmodus criteria: the hint is a
// box of its own across the page with an info icon; both sentences are in ink,
// the first stronger than the second, both smaller than the step's sentence; at
// text scale 1.3 and 2.0 the hint wraps and no text is cut, in light and in
// dark mode.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

import '../../../helpers/look_text_checks.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'portions_hint_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

const _step = 'Alles verrühren.';

/// How far the text of [style] stands out from [background]: the difference
/// of their brightness once the text is laid over the background.
double _strength(TextStyle style, Color background) {
  final color = Color.alphaBlend(style.color ?? Colors.black, background);
  return (color.computeLuminance() - background.computeLuminance()).abs();
}

/// The surface [widget] paints behind its content, or null.
Color? _surfaceOf(Widget widget) => switch (widget) {
  DecoratedBox(:final BoxDecoration decoration) => decoration.color,
  ColoredBox(:final color) => color,
  Material(:final color) => color,
  _ => null,
};

Future<void> _open(
  WidgetTester tester,
  KochmodusCookingHarness harness, {
  double width = 411,
  double? textScale,
  ThemeData? theme,
}) => openTextStep(
  tester,
  harness,
  lines: noodleLines,
  steps: const [_step],
  stepLines: const [
    [(2, ''), (3, ''), (4, '')],
  ],
  portions: 8,
  width: width,
  textScale: textScale,
  theme: theme,
);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('K29: in $name mode the first sentence stands stronger than '
        'the second, both smaller than the sentence', (tester) async {
      await _open(tester, harness, theme: theme);

      final first = hintStyleOf(tester, hintFirst(4));
      final second = hintStyleOf(tester, hintSecond);
      expect(first, isNotNull, reason: 'the first sentence has one style');
      expect(second, isNotNull, reason: 'the second sentence has one style');
      final text = styledChars(tester.widget<RichText>(sentence(_step)).text);
      final sentenceStyle = text.first.$2!;
      expect(sentenceStyle.fontSize, isNotNull);
      expect(first!.fontSize, lessThan(sentenceStyle.fontSize!));
      expect(second!.fontSize, lessThan(sentenceStyle.fontSize!));
      final background = theme.scaffoldBackgroundColor;
      final weight =
          (first.fontWeight?.value ?? 400) - (second.fontWeight?.value ?? 400);
      final stronger =
          weight > 0 ||
          (weight == 0 &&
              _strength(first, background) > _strength(second, background));
      expect(
        stronger,
        isTrue,
        reason:
            'first: weight ${first.fontWeight}, color ${first.color}; '
            'second: weight ${second.fontWeight}, color ${second.color}',
      );
      await closePage(tester);
    });
  }

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('K29: in $name mode the hint is a box of its own across the '
        'page, with an info icon and both sentences in ink', (tester) async {
      await _open(tester, harness, theme: theme);

      final surfaces = find.descendant(
        of: portionsHint,
        matching: find.byWidgetPredicate((widget) {
          final color = _surfaceOf(widget);
          return color != null &&
              color.a > 0 &&
              color != theme.scaffoldBackgroundColor;
        }),
        matchRoot: true,
      );
      expect(surfaces, findsOneWidget, reason: 'the box has its own surface');
      final surface = _surfaceOf(tester.widget(surfaces));
      final colors = theme.extension<FoodLabelColors>()!;
      expect(surface, isNot(colors.accent), reason: 'not the main button');
      expect(
        surface,
        isNot(theme.colorScheme.errorContainer),
        reason: 'not a warning',
      );
      final box = tester.getRect(surfaces);
      final step = tester.getRect(sentence(_step));
      expect(box.width, greaterThanOrEqualTo(step.width - 0.5));
      for (final text in [hintFirst(4), hintSecond]) {
        expect(
          hintStyleOf(tester, text)?.color,
          colors.ink,
          reason: '"$text" is in ink',
        );
      }
      final icon = find.descendant(
        of: portionsHint,
        matching: find.byIcon(Icons.info_outline_rounded),
      );
      expect(icon, findsOneWidget);
      expect(
        tester.getRect(icon).right,
        lessThanOrEqualTo(tester.getRect(hintParagraphs.first).left),
        reason: 'the icon leads',
      );
      await closePage(tester);
    });
  }

  testWidgets('K29: at any width the number stays on one line with its word', (
    tester,
  ) async {
    final errors = FlutterErrorLog();
    try {
      await _open(tester, harness, width: 320, textScale: 1.3);

      final height = tester.view.physicalSize.height;
      for (var width = 320.0; width <= 600; width += 10) {
        tester.view.physicalSize = Size(
          width * tester.view.devicePixelRatio,
          height,
        );
        await tester.pump();

        expectPartsOnOneLine(
          tester,
          paragraphWhere((words) => words == hintFirst(4)),
          ['4 Portionen.'],
        );
      }
      expectOnlyKnownErrors(errors);
    } finally {
      errors.stop();
    }
    await closePage(tester);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    for (final scale in [1.3, 2.0]) {
      testWidgets('K29: at text scale $scale, width 320, $name mode the hint '
          'wraps and nothing is cut', (tester) async {
        final errors = FlutterErrorLog();
        try {
          await _open(
            tester,
            harness,
            width: 320,
            textScale: scale,
            theme: theme,
          );

          expect(portionsHint, findsOneWidget);
          final hint = tester.getRect(portionsHint);
          expect(hint.left, greaterThanOrEqualTo(0));
          expect(hint.right, lessThanOrEqualTo(320.5));
          expect(hintParagraphs, findsWidgets);
          for (final paragraph in hintParagraphs.evaluate()) {
            final finder = find.byWidget(paragraph.widget);
            expectShownInFull(tester, finder);
            expectNotClipped(tester, finder, 'the hint');
          }
          expect(hintText(tester), '${hintFirst(4)} $hintSecond');
          var lines = 0;
          for (final paragraph in hintParagraphs.evaluate()) {
            final rich = paragraph.widget as RichText;
            lines += tester
                .renderObject<RenderParagraph>(find.byWidget(rich))
                .getBoxesForSelection(
                  TextSelection(
                    baseOffset: 0,
                    extentOffset: rich.text.toPlainText().length,
                  ),
                )
                .map((box) => box.top.round())
                .toSet()
                .length;
          }
          expect(lines, greaterThan(1), reason: 'the hint wraps');
          expectOnlyKnownErrors(errors);
        } finally {
          errors.stop();
        }
        await closePage(tester);
      });
    }
  }
}
