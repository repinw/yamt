import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K56 (changed 2026-12-24): "Gehört: 5 g Salz" goes when I go to another
// place; before, it stayed (user decision 2026-11-25). Phone test: the line
// from step 1 still stood at step 2 and after the timer.
void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  final heard = find.byKey(KochmodusVoiceBar.heardKey);

  // At step [at] (counted from 0) I say "5 g Salz"; the example has no
  // line "Salz", so it becomes a new line of the cooking.
  Future<void> sayAt(WidgetTester tester, {int at = 0}) async {
    await openExample(tester, harness, at: at, width: 1600);
    await tapText(tester, harness, 'Sprechen');
    harness.voice.say('5 g Salz');
    await harness.idle(tester);
    expect(heard, findsOneWidget, reason: 'it is heard');
    expect(find.text('Gehört: 5 g Salz'), findsOneWidget);
  }

  // Takes the page down, so no listening is left on.
  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  group('K56: "Gehört: …" goes when I go to another place', () {
    testWidgets('K56: I stay on step 1: it still shows', (tester) async {
      await sayAt(tester);

      await harness.idle(tester);

      expect(heard, findsOneWidget);
      await close(tester);
    });

    testWidgets('K56: "Nächster Schritt": gone at step 2', (tester) async {
      await sayAt(tester);

      await tapText(tester, harness, 'Nächster Schritt');

      expect(onStep(2), findsOneWidget);
      expect(heard, findsNothing);
      await close(tester);
    });

    testWidgets('K56: a swipe to step 2: gone', (tester) async {
      await sayAt(tester);

      await swipe(tester, harness, sentence(kochenSteps[0]), left: true);

      expect(onStep(2), findsOneWidget);
      expect(heard, findsNothing);
      await close(tester);
    });

    for (final label in ['Utensilien', 'Bereitlegen']) {
      testWidgets('K56: "$label" in the bar: gone', (tester) async {
        await sayAt(tester);

        await tapPlace(tester, harness, label);

        expect(heard, findsNothing);
        await close(tester);
      });
    }

    testWidgets('K56: a tap on a step in the bar: gone', (tester) async {
      await sayAt(tester);

      await tapPlace(tester, harness, '3');

      expect(onStep(3), findsOneWidget);
      expect(heard, findsNothing);
      await close(tester);
    });

    testWidgets('K56: "Zutaten", then "Schritt": it still shows, the same '
        'step', (tester) async {
      await sayAt(tester);

      await tapText(tester, harness, 'Zutaten');
      await tapText(tester, harness, 'Schritt');

      expect(onStep(1), findsOneWidget);
      expect(heard, findsOneWidget);
      await close(tester);
    });

    testWidgets('K56: a timer started on the step: it still shows', (
      tester,
    ) async {
      await sayAt(tester, at: 3);

      await tapText(tester, harness, '2 Min starten');

      expect(find.text('2:00'), findsOneWidget);
      expect(heard, findsOneWidget);
      await close(tester);
    });

    testWidgets('K56: back to step 1 afterwards: it does not come back', (
      tester,
    ) async {
      await sayAt(tester);
      await tapText(tester, harness, 'Nächster Schritt');

      await tapText(tester, harness, 'Zurück');

      expect(onStep(1), findsOneWidget);
      expect(heard, findsNothing);
      await close(tester);
    });

    testWidgets('K56: what I said stays done when the line goes', (
      tester,
    ) async {
      await sayAt(tester);
      final before = (await stored(tester, harness)).lines.length;

      await tapText(tester, harness, 'Nächster Schritt');

      expect(heard, findsNothing);
      final after = (await stored(tester, harness)).lines;
      expect(after.length, before);
      expect(after.map((line) => line.text), contains('5 g Salz'));
      await close(tester);
    });
  });
}
