import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

// K49 (Look): the bar, the step and the end screen at text scale 1.3 and
// 2.0, also 320 wide. The parts that a widget test can see: nothing cut, no
// "…", nothing shrunk to fit, nothing overflowing, a number and its unit on
// one line.
void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // Runs [body] while the Flutter errors are collected, and gives the handler
  // back also when an expectation fails first.
  Future<void> collecting(
    Future<void> Function(FlutterErrorLog log) body,
  ) async {
    final log = FlutterErrorLog();
    try {
      await body(log);
    } finally {
      log.stop();
    }
  }

  // The paragraphs under [finder] show their whole text: no ellipsis, no
  // line left out.
  void expectWhole(WidgetTester tester, Finder finder, String what) {
    expect(finder, findsWidgets, reason: what);
    for (final element in finder.evaluate()) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byElementPredicate((candidate) => candidate == element),
          matching: find.byType(RichText),
        ),
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: '$what is cut');
      expect(
        paragraph.overflow,
        isNot(TextOverflow.ellipsis),
        reason: '$what may end in "…"',
      );
    }
  }

  // How many lines the first paragraph under [finder] takes.
  int lines(WidgetTester tester, Finder finder) {
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: finder.first, matching: find.byType(RichText)),
    );
    final length = paragraph.text.toPlainText().length;
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: length),
    );
    return {for (final box in boxes) box.top.round()}.length;
  }

  for (final scale in [1.3, 2.0]) {
    group('K49: at text scale $scale, 320 wide', () {
      testWidgets(
        'K49: every word of the bar is whole, the bar scrolls '
        'instead of shrinking the words',
        (tester) => collecting((log) async {
          await openExample(
            tester,
            harness,
            at: 3,
            width: 320,
            textScale: scale,
          );

          for (final label in ['Utensilien', 'Bereitlegen', 'Portionen', '4']) {
            expectWhole(tester, place(label), 'the place "$label"');
            expect(
              find.ancestor(of: place(label), matching: find.byType(FittedBox)),
              findsNothing,
              reason: '"$label" is not scaled down to fit',
            );
          }
          expectOnlyKnownErrors(log);
        }),
      );

      testWidgets(
        'K49: the switch "Schritt | Zutaten" stays whole',
        (tester) => collecting((log) async {
          await openExample(
            tester,
            harness,
            at: 3,
            width: 320,
            textScale: scale,
          );

          for (final word in ['Schritt', 'Zutaten']) {
            expect(find.text(word), findsOneWidget, reason: word);
            expect(lines(tester, find.text(word)), 1, reason: '"$word" splits');
          }
          expectOnlyKnownErrors(log);
        }),
      );

      testWidgets(
        'K49: "Danach: …" wraps and is never cut',
        (tester) => collecting((log) async {
          await openExample(
            tester,
            harness,
            at: 3,
            width: 320,
            textScale: scale,
          );

          expectWhole(
            tester,
            textExactly('Danach: Spitzkohl und Möhren dazu, 10 Minuten garen.'),
            '"Danach: …"',
          );
          expectOnlyKnownErrors(log);
        }),
      );

      testWidgets(
        'K49: the examples of "Sprechen" wrap and are never cut',
        (tester) => collecting((log) async {
          await openExample(
            tester,
            harness,
            at: 3,
            width: 320,
            textScale: scale,
          );

          await tester.tap(find.text('Sprechen'));
          await harness.idle(tester);

          expectWhole(
            tester,
            textExactly(
              'Sag zum Beispiel „weiter“, „Timer 5 Minuten“ oder „200 g Reis“.',
            ),
            'the examples',
          );
          expectOnlyKnownErrors(log);
        }),
      );

      testWidgets(
        'K49: the timer row of a rung timer is never cut',
        (tester) => collecting((log) async {
          await openExample(
            tester,
            harness,
            at: 3,
            width: 320,
            textScale: scale,
            timers: [
              CookTimer(
                id: 't-1',
                label: 'Schritt 4',
                endsAt: kochmodusTestStart.subtract(const Duration(seconds: 1)),
                deviceId: 'dev-1',
              ),
            ],
          );

          expectWhole(tester, find.text('Schritt 4'), 'the timer label');
          expectWhole(tester, find.text('Zeit ist um'), 'the timer state');
          expectOnlyKnownErrors(log);
          await tester.pumpWidget(const SizedBox.shrink());
        }),
      );

      testWidgets(
        'K49: the end screen wraps, and "473 g" never splits',
        (tester) => collecting((log) async {
          harness.utensils.utensils = [];
          final run = buildCookRun(
            step: CookRunStep.portion,
            pots: CookPotsChosen(pots: const [pan], inCans: false),
            steps: const [],
            meals: const [
              CookMealDraft(
                potId: 'pan',
                name: kochenName,
                count: 4,
                inPieces: false,
                grossWeight: 1077 + 1892,
              ),
            ],
            lines: [
              textLine(
                'l-mix',
                '1000 g Mischung',
                settlement: assigned({'mix': 1000}),
              ),
            ],
          );
          await harness.stock(tester, [
            stockItem(
              'mix',
              5000,
              nutrition: const GlobalFoodNutrition(
                qualityStatus: GlobalFoodNutritionQualityStatus.verified,
                per100Kcal: 195.2,
                per100Protein: 13.6,
                per100Carbs: 20.8,
                per100Fat: 6.4,
              ),
            ),
          ]);
          await harness.store(tester, run);
          await harness.pumpRun(
            tester,
            run.id,
            locale: const Locale('de'),
            width: 320,
            textScale: scale,
          );
          await tester.ensureVisible(find.text('In den Vorrat legen'));
          await tester.tap(find.text('In den Vorrat legen'));
          await harness.idle(tester);

          expectWhole(tester, find.text('In jede Portion kommen'), 'the lead');
          expect(textExactly('473 g'), findsOneWidget);
          expect(
            lines(tester, textExactly('473 g')),
            1,
            reason: '"473 g" splits',
          );
          expectWhole(
            tester,
            textExactly('4 Portionen · je 488 kcal'),
            'the count and kcal',
          );
          expectOnlyKnownErrors(log);
        }),
      );
    });
  }
}
