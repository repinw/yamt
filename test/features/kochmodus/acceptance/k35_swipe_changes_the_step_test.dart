import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // The sentence of step [n] of the example, the part that a swipe starts on.
  Finder sentenceOf(int n) => sentence(kochenSteps[n - 1]);

  group('K35: swiping changes the step, only between the steps', () {
    testWidgets('K35: step 4, swipe left: step 5', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await openExample(tester, harness, at: 3);

        await swipe(tester, harness, sentenceOf(4), left: true);

        expect(onStep(5), findsOneWidget);
        // The step reached by a swipe is marked, as after a tap.
        expect(isMarked(tester, '5'), isTrue);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('K35: step 4, swipe right: step 3', (tester) async {
      await openExample(tester, harness, at: 3);

      await swipe(tester, harness, sentenceOf(4), left: false);

      expect(onStep(3), findsOneWidget);
    });

    testWidgets('K35: step 1, swipe right: step 1, not Utensilien', (
      tester,
    ) async {
      await openExample(tester, harness);

      await swipe(tester, harness, sentenceOf(1), left: false);

      expect(onStep(1), findsOneWidget);
      expect(onUtensils, findsNothing);
    });

    testWidgets('K35: step 7, swipe left: step 7, not Portionen', (
      tester,
    ) async {
      await openExample(tester, harness, at: 6);

      await swipe(tester, harness, sentenceOf(7), left: true);

      expect(onStep(7), findsOneWidget);
      expect(onPortions, findsNothing);
    });

    for (final left in [true, false]) {
      final way = left ? 'left' : 'right';

      testWidgets('K35: Bereitlegen, swipe $way: nothing changes', (
        tester,
      ) async {
        await openFreshCooking(tester, harness);

        await swipe(tester, harness, onMise, left: left);

        expect(onMise, findsOneWidget);
      });

      testWidgets('K35: Utensilien, swipe $way: nothing changes', (
        tester,
      ) async {
        await openExample(tester, harness, at: 3);
        await tapPlace(tester, harness, 'Utensilien');

        await swipe(tester, harness, onUtensils, left: left);

        expect(onUtensils, findsOneWidget);
      });

      testWidgets('K35: Portionen, swipe $way: nothing changes', (
        tester,
      ) async {
        await openExample(tester, harness, step: CookRunStep.portion);

        await swipe(tester, harness, onPortions, left: left);

        expect(onPortions, findsOneWidget);
      });

      testWidgets('K35: step 4 with the view "Zutaten", swipe $way: nothing '
          'changes', (tester) async {
        await openExample(tester, harness, at: 3);
        await tapText(tester, harness, 'Zutaten');
        expect(find.text('10 Zutaten'), findsOneWidget);

        await swipe(tester, harness, find.text('10 Zutaten'), left: left);

        expect(find.text('10 Zutaten'), findsOneWidget);
        expect(onStep(5), findsNothing);
        expect(onStep(3), findsNothing);
      });
    }

    testWidgets('K35: a swipe on the bar only scrolls the bar', (tester) async {
      final recipe = lasagneRecipe();
      await openKochen(
        tester,
        harness,
        recipe,
        kochenRun(recipe, at: 3),
        width: 360,
      );

      await swipe(tester, harness, place('4'), left: true);
      expect(onStep(4, of: 14), findsOneWidget);
      await swipe(tester, harness, place('4'), left: false);
      expect(onStep(4, of: 14), findsOneWidget);
    });
  });
}
