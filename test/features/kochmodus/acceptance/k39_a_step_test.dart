import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  double top(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder.first).dy;

  Finder danach(String text) => textExactly('Danach: $text');

  group('K39: a step', () {
    testWidgets('K39: step 4 from top to bottom: progress with the switch, '
        'sentence, tiles, tip, timer, "Danach", buttons', (tester) async {
      await openExample(tester, harness, at: 3, ignored: {kuemmel});

      final progress = find.text('Schritt 4 von 7');
      final sentence4 = sentence(kochenSteps[3]);
      final tip = find.text(
        'Tipp auf eine Zutat oder sag, was du nimmst. Ohne Wiegen schätzen '
        'wir das Gewicht.',
      );
      final timer = find.text('2 Min starten');
      final next = danach('Spitzkohl und Möhren dazu, 10 Minuten garen.');
      expect(progress, findsOneWidget);
      expect(sentence4, findsOneWidget);
      expect(tip, findsOneWidget);
      expect(timer, findsOneWidget);
      expect(next, findsOneWidget);
      final order = [
        top(tester, progress),
        top(tester, sentence4),
        top(tester, find.byKey(tileKey('line-2'))),
        top(tester, tip),
        top(tester, timer),
        top(tester, next),
        top(tester, find.text('Sprechen')),
        top(tester, find.text('Nächster Schritt')),
      ];
      expect(order, orderedEquals([...order]..sort()));
      expect(find.text('Schreiben'), findsOneWidget);
      expect(find.text('Zurück'), findsOneWidget);
    });

    testWidgets('K39: the switch "Schritt | Zutaten" stands at the right of '
        'the progress line, "Schritt" chosen', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await openExample(tester, harness, at: 3);

        final progress = tester.getRect(find.text('Schritt 4 von 7'));
        final step = tester.getRect(find.text('Schritt'));
        final ingredients = tester.getRect(find.text('Zutaten'));
        expect((step.center.dy - progress.center.dy).abs(), lessThan(24));
        expect(step.left, greaterThan(progress.right));
        expect(ingredients.left, greaterThan(step.right));
        expect(
          tester.getSemantics(find.text('Schritt')).flagsCollection.isSelected,
          Tristate.isTrue,
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('K39: the tiles stand under the sentence, one per line of '
        'the step', (tester) async {
      await openExample(tester, harness, at: 3, ignored: {kuemmel});

      for (final line in [2, 6, 7, 8]) {
        expect(find.byKey(tileKey('line-$line')), findsOneWidget);
      }
      expect(allTiles, findsNWidgets(4));
    });

    for (final (at, text, pots, why) in [
      (
        0,
        'Spitzkohl in Streifen schneiden, Zwiebel würfeln, Möhren raspeln.',
        KochenPots.pan,
        'step 1',
      ),
      (5, 'Reis unterheben und servieren.', KochenPots.pan, 'step 6'),
      (
        6,
        'Essen wiegen und in Portionen teilen.',
        KochenPots.pan,
        'step 7, a pot chosen',
      ),
      (6, 'In Portionen teilen.', KochenPots.counted, 'step 7, "Ohne Topf"'),
    ]) {
      testWidgets('K39: "Danach" at $why', (tester) async {
        await openExample(tester, harness, at: at, pots: pots);

        expect(danach(text), findsOneWidget);
        expect(
          top(tester, danach(text)),
          lessThan(top(tester, find.text('Sprechen'))),
          reason: '"Danach" stands above the buttons',
        );
      });
    }

    testWidgets('K39: "Danach" at step 10 of "Lasagne mit zwei Soßen"', (
      tester,
    ) async {
      final recipe = lasagneRecipe();
      await openKochen(tester, harness, recipe, kochenRun(recipe, at: 8));

      expect(danach('Mit Salz und Muskat abschmecken.'), findsOneWidget);
    });

    testWidgets('K39: nothing of the old step stays: no "Noch zu wiegen", no '
        '"Bildschirm bleibt an", no list icon, no timer tip', (tester) async {
      await openExample(tester, harness, at: 3, ignored: {kuemmel});

      expect(find.text('Noch zu wiegen'), findsNothing);
      expect(find.text('Bildschirm bleibt an'), findsNothing);
      expect(find.byIcon(Icons.list_rounded), findsNothing);
      expect(find.text('Tipp auf die Zeit startet einen Timer.'), findsNothing);
    });

    testWidgets('K39: a step of a cooking with a line that has no tile there '
        'does not list it as "Noch zu wiegen"', (tester) async {
      // Step 1 has a tile for the Reis only; "1 Zwiebel" has none there.
      await openExample(tester, harness);

      expect(find.text('Noch zu wiegen'), findsNothing);
      expect(find.byKey(tileKey('line-2')), findsNothing);
    });

    testWidgets("K39: the sentence of step 4 is the recipe's, after the "
        'progress line', (tester) async {
      await openExample(tester, harness, at: 3);

      expect(sentence(kochenSteps[3]), findsOneWidget);
      expect(
        top(tester, find.text('Schritt 4 von 7')),
        lessThan(top(tester, sentence(kochenSteps[3]))),
      );
    });

    testWidgets('K39: the last step of a cooking at "Portionen" is not a '
        'step', (tester) async {
      await openExample(tester, harness, step: CookRunStep.portion);

      expect(find.textContaining('Danach:'), findsNothing);
    });
  });
}
