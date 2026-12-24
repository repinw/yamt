// K57 (Look): a timer is a rounded card. The time large over the name, "+1
// Min" and "Stopp" (rung: "Fertig", dark, on the accent color) as filled
// buttons; at a large text they stay words and move under the time.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  CookTimer timer(Duration left, {String id = 't-1', int step = 2}) =>
      CookTimer(
        id: id,
        label: 'Schritt $step',
        endsAt: kochmodusTestStart.add(left),
        deviceId: 'dev-1',
      );

  // The rounded card around [text].
  Finder cardOf(String text) => find
      .ancestor(
        of: find.text(text),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).borderRadius != null,
        ),
      )
      .first;

  Finder filled(String text) => find.ancestor(
    of: find.text(text),
    matching: find.bySubtype<FilledButton>(),
  );

  Color buttonColor(WidgetTester tester, String text) => tester
      .widget<Material>(
        find.descendant(of: filled(text), matching: find.byType(Material)),
      )
      .color!;

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  testWidgets('K57: a running timer is a card: the time large over the name, '
      '"+1 Min" and "Stopp" filled on the right, no symbol', (tester) async {
    await openLook(
      tester,
      harness,
      at: 1,
      timers: [timer(const Duration(seconds: 57))],
    );

    expect(cardOf('0:57'), findsOneWidget);
    final time = tester.getRect(find.text('0:57'));
    final name = tester.getRect(find.text('Schritt 2'));
    expect(name.top, greaterThanOrEqualTo(time.bottom));
    expect(name.left, time.left);
    expect(time.height, greaterThan(name.height));
    for (final label in ['+1 Min', 'Stopp']) {
      expect(filled(label), findsOneWidget, reason: '"$label" is filled');
      final button = tester.getRect(filled(label));
      expect(button.height, greaterThanOrEqualTo(AppGraphit.buttonHeight));
      expect(button.left, greaterThan(time.right), reason: label);
      expect(
        find.descendant(of: cardOf('0:57'), matching: filled(label)),
        findsOneWidget,
        reason: '"$label" is in the card',
      );
    }
    expect(
      find.descendant(
        of: find.byType(KochmodusTimerBar),
        matching: find.byType(Icon),
      ),
      findsNothing,
    );
    await close(tester);
  });

  testWidgets('K57: a rung timer is the same card in the accent color, with '
      'a dark "Fertig"', (tester) async {
    await openLook(
      tester,
      harness,
      at: 1,
      timers: [timer(const Duration(seconds: -1))],
    );

    final card = tester.widget<DecoratedBox>(cardOf('Zeit ist um'));
    final colors = FoodLabelColors.of(tester.element(find.text('Zeit ist um')));
    expect((card.decoration as BoxDecoration).color, colors.accent);
    expect(filled('+1 Min'), findsOneWidget);
    expect(filled('Fertig'), findsOneWidget);
    expect(buttonColor(tester, 'Fertig').computeLuminance(), lessThan(0.1));
    await close(tester);
  });

  for (final (name, left, stop) in [
    ('running', const Duration(seconds: 57), 'Stopp'),
    ('rung', const Duration(seconds: -1), 'Fertig'),
  ]) {
    testWidgets('K57: at a large text the buttons of a $name timer stay words '
        'and stand under the time', (tester) async {
      await openLook(
        tester,
        harness,
        at: 1,
        timers: [timer(left)],
        textScale: 1.5,
      );

      expect(
        find.descendant(
          of: find.byType(KochmodusTimerBar),
          matching: find.byType(IconButton),
        ),
        findsNothing,
      );
      final label = tester.getRect(find.text('Schritt 2'));
      for (final text in ['+1 Min', stop]) {
        expect(filled(text), findsOneWidget, reason: '"$text" is a word');
        expect(
          tester.getRect(filled(text)).top,
          greaterThanOrEqualTo(label.bottom),
          reason: '"$text" stands under the time and name',
        );
      }
      await close(tester);
    });
  }

  for (final scale in [1.0, 1.5]) {
    testWidgets('K57: of two timers at text $scale the second time is never '
        'cut, and the step stays above', (tester) async {
      await openLook(
        tester,
        harness,
        at: 1,
        timers: [
          timer(const Duration(seconds: 57)),
          timer(const Duration(seconds: 90), id: 't-2', step: 3),
        ],
        textScale: scale,
      );
      // The height of a phone, not the tall view of the harness.
      tester.view.physicalSize = const Size(411, 890);
      await harness.idle(tester);

      expect(
        tester.getRect(cardOf('1:30')).top,
        greaterThan(tester.getRect(cardOf('0:57')).bottom),
      );
      final bar = tester.getRect(find.byType(KochmodusTimerBar));
      for (final time in ['0:57', '1:30']) {
        final rect = tester.getRect(find.text(time));
        expect(rect.top, greaterThanOrEqualTo(bar.top), reason: time);
        expect(
          rect.bottom,
          lessThanOrEqualTo(bar.bottom),
          reason: '"$time" shows whole',
        );
      }
      if (scale == 1) {
        expect(
          tester.getRect(cardOf('1:30')).bottom,
          lessThanOrEqualTo(bar.bottom),
        );
      }
      // The sentence of the step begins well above the cards.
      final sentence = tester.getRect(
        find.byKey(KochmodusGuideStep.sentenceKey),
      );
      expect(sentence.top, lessThan(bar.top - AppGraphit.buttonHeight * 2));
      await close(tester);
    });
  }
}
