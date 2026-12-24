// K57 (Look), as replaced 2026-12-24: all running timers share one flat
// card, one row each: time, name, "+1 Min", "Stopp" (rung: accent colour,
// "Zeit ist um", "Fertig" dark). The row with the least time left stands
// first; at most 56 high per row at text 1.0; three timers scroll; at 1.5
// and 2.0 the buttons may go under the time and name inside the row.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';

const _rowMax = 56.0;

int _lines(RenderParagraph paragraph) {
  final length = paragraph.text.toPlainText().length;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: length),
  );
  return {for (final box in boxes) box.top.round()}.length;
}

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  CookTimer timer(Duration left, {String id = 't-1', String? name}) =>
      CookTimer(
        id: id,
        label: name ?? 'Schritt 2',
        endsAt: kochmodusTestStart.add(left),
        deviceId: 'dev-1',
      );

  final counting = timer(const Duration(seconds: 58));
  final free = timer(
    const Duration(minutes: 5, seconds: 44),
    id: 't-2',
    name: 'Schritt 1',
  );

  Finder filled(String text) => find.ancestor(
    of: find.text(text),
    matching: find.bySubtype<FilledButton>(),
  );

  Rect rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

  // The one rounded card that holds the bar's timers.
  Rect card(WidgetTester tester) => tester.getRect(
    find
        .descendant(
          of: find.byType(KochmodusTimerBar),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).borderRadius != null,
          ),
        )
        .first,
  );

  Future<void> open(
    WidgetTester tester,
    List<CookTimer> timers, {
    double? scale,
  }) => openLook(tester, harness, at: 1, timers: timers, textScale: scale);

  testWidgets('K57: two timers share one card, one flat row each, the least '
      'time first, with a thin rule between', (tester) async {
    await open(tester, [free, counting]);

    expect(
      find.descendant(
        of: find.byType(KochmodusTimerBar),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).borderRadius != null,
        ),
      ),
      findsOneWidget,
      reason: 'one rounded card, not one per timer',
    );
    final frame = card(tester);
    final first = rect(tester, find.text('0:58'));
    final second = rect(tester, find.text('5:44'));
    expect(first.top, lessThan(second.top), reason: 'least time first');
    expect(frame.contains(first.center) && frame.contains(second.center), true);
    final rule = find
        .descendant(
          of: find.byType(KochmodusTimerBar),
          matching: find.byWidgetPredicate((_) => true),
        )
        .evaluate()
        .map((e) => e.renderObject)
        .whereType<RenderBox>()
        .where((box) => box.hasSize && box.size.height <= 2)
        .where(
          (box) =>
              box.size.width > frame.width / 2 &&
              box.localToGlobal(Offset.zero).dy > first.bottom &&
              box.localToGlobal(Offset.zero).dy < second.top,
        );
    expect(rule, isNotEmpty, reason: 'a thin rule between the rows');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K57: a row reads time, name, "+1 Min", "Stopp" on one line', (
    tester,
  ) async {
    await open(tester, [free, counting]);

    final time = rect(tester, find.text('0:58'));
    final name = rect(tester, find.text('Schritt 2'));
    final extend = rect(tester, filled('+1 Min').first);
    final stop = rect(tester, filled('Stopp').first);
    expect(time.right, lessThanOrEqualTo(name.left));
    expect(name.right, lessThanOrEqualTo(extend.left));
    expect(extend.right, lessThanOrEqualTo(stop.left));
    expect((time.center.dy - stop.center.dy).abs(), lessThan(4));
    expect((name.center.dy - stop.center.dy).abs(), lessThan(4));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K57: at text 1.0 each of two rows is at most 56 high, the card '
      'is lower than two old cards, the buttons keep 48 to tap', (
    tester,
  ) async {
    await open(tester, [free, counting]);

    final first = rect(tester, find.text('0:58'));
    final second = rect(tester, find.text('5:44'));
    expect(second.top - first.top, lessThanOrEqualTo(_rowMax));
    expect(card(tester).height, lessThan(2 * _rowMax + 40));
    for (final label in ['+1 Min', 'Stopp']) {
      final button = filled(label).first;
      expect(
        rect(tester, button).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
        reason: '"$label" touch area',
      );
      final look = tester.getRect(
        find.descendant(of: button, matching: find.byType(Material)).first,
      );
      expect(look.height, lessThan(AppGraphit.buttonHeight), reason: label);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K57: a counting row is on the card colour, a rung row in the '
      'accent colour with "Zeit ist um" and a dark "Fertig"', (tester) async {
    await open(tester, [timer(const Duration(seconds: -1)), free]);
    final colors = FoodLabelColors.of(tester.element(find.text('Zeit ist um')));

    bool behind(String text, Color color) => find
        .ancestor(
          of: find.text(text),
          matching: find.byWidgetPredicate(
            (w) =>
                (w is DecoratedBox &&
                    w.decoration is BoxDecoration &&
                    (w.decoration as BoxDecoration).color == color) ||
                (w is ColoredBox && w.color == color) ||
                (w is Material && w.color == color),
          ),
        )
        .evaluate()
        .isNotEmpty;

    expect(behind('Zeit ist um', colors.accent), isTrue);
    expect(behind('5:44', colors.accent), isFalse);
    expect(find.text('Schritt 2'), findsOneWidget);
    expect(filled('+1 Min'), findsNWidgets(2));
    final fertig = tester.widget<Material>(
      find.descendant(of: filled('Fertig'), matching: find.byType(Material)),
    );
    expect(fertig.color!.computeLuminance(), lessThan(0.1));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K57: three timers at text 1.0: two rows whole, the third '
      'scrolls inside the card, the card does not grow', (tester) async {
    await open(tester, [
      counting,
      free,
      timer(const Duration(minutes: 9), id: 't-3', name: 'Schritt 3'),
    ]);

    final frame = card(tester);
    for (final time in ['0:58', '5:44']) {
      final r = rect(tester, find.text(time));
      expect(
        frame.top <= r.top && r.bottom <= frame.bottom,
        isTrue,
        reason: time,
      );
    }
    final third = tester.getRect(find.text('9:00', skipOffstage: false));
    expect(third.bottom, greaterThan(frame.bottom), reason: 'third scrolls');
    expect(
      frame.height,
      lessThan(3 * _rowMax),
      reason: 'the card holds two rows, not three',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final scale in [1.5, 2.0]) {
    testWidgets('K57: two timers at text $scale: first row whole, second '
        'time whole, buttons stay words, the step stays usable', (
      tester,
    ) async {
      await open(tester, [free, counting], scale: scale);
      tester.view.physicalSize = const Size(411, 890);
      await harness.idle(tester);

      final frame = card(tester);
      final bar = rect(tester, find.byType(KochmodusTimerBar));
      for (final text in ['0:58', 'Schritt 2']) {
        final r = rect(tester, find.text(text));
        expect(
          frame.top <= r.top && r.bottom <= frame.bottom,
          isTrue,
          reason: '"$text" of the first row shows whole',
        );
      }
      final extend = rect(tester, filled('+1 Min').first);
      final stop = rect(tester, filled('Stopp').first);
      expect(
        frame.top <= stop.top && stop.bottom <= frame.bottom,
        isTrue,
        reason: 'the first row buttons show whole',
      );
      expect(extend.height, greaterThanOrEqualTo(kMinInteractiveDimension));
      final secondTime = rect(tester, find.text('5:44'));
      expect(
        frame.top <= secondTime.top && secondTime.bottom <= frame.bottom,
        isTrue,
        reason: 'the second time shows whole',
      );
      for (final time in ['0:58', '5:44']) {
        final paragraph = tester.renderObject<RenderParagraph>(find.text(time));
        expect(_lines(paragraph), 1, reason: time);
      }
      expect(
        find.descendant(
          of: find.byType(KochmodusTimerBar),
          matching: find.byType(IconButton),
        ),
        findsNothing,
      );
      final sentence = rect(tester, find.byKey(KochmodusGuideStep.sentenceKey));
      expect(sentence.top, lessThan(bar.top - kMinInteractiveDimension));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
