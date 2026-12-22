import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_recipe_view/product_search_hub_recipe_guess.dart';

import 'recipe_plain_food_harness.dart';

const _failed = 'Die Schätzung hat nicht geklappt. Bitte versuche es erneut.';

void main() {
  group('GF15: the search server has no plain food, the AI estimates', () {
    for (final (label, server) in const [
      ('answers "not in the list"', ServerWord.knowsNothing()),
      ('fails or is not reachable', ServerWord.fails()),
    ]) {
      testWidgets('GF15: the server $label, the AI answers: the estimate, as '
          'today, marked as an estimate, no error', (tester) async {
        final run = await openRecipePick(
          tester,
          args: recipeLineArgs('240 g Reis'),
          server: server,
          ai: aiEstimate('Reis', portionGrams: 150),
        );

        await tapAnything(tester);

        // Must not: an error only because the search server failed while the
        // AI answered.
        expect(find.byKey(RecipeGuessButton.errorKey), findsNothing);
        expect(run.popped, isA<RecipeFoodNew>());
        expect(run.item.aiEstimated, isTrue);
        expect(run.item.genericFood, isNull);
        expect(run.grams, closeTo(240, 0.0001));
        // The values are the estimate's, not a list's.
        expect(run.kcal, closeTo(999 * 240 / 100, 0.01));
        expect(run.foods.requests, hasLength(1));
        expect(run.estimates.descriptions, hasLength(1));
      });
    }

    testWidgets('GF15: the server fails and the AI fails: "$_failed" under '
        'the button, as today', (tester) async {
      final run = await openRecipePick(
        tester,
        args: recipeLineArgs('240 g Reis'),
        server: const ServerWord.fails(),
      );

      await tapAnything(tester);

      expect(run.closed, isFalse, reason: 'the page stays open');
      expect(find.byKey(RecipeGuessButton.errorKey), findsOneWidget);
      expect(find.text(_failed), findsOneWidget);
    });

    testWidgets('GF15: "not in the list" and the AI fails: "$_failed" under '
        'the button', (tester) async {
      final run = await openRecipePick(
        tester,
        args: recipeLineArgs('1 Pandanblatt'),
        server: const ServerWord.knowsNothing(),
      );

      await tapAnything(tester);

      expect(run.closed, isFalse);
      expect(find.text(_failed), findsOneWidget);
    });
  });

  testWidgets('GF15: Knoblauch from the list, no weight, and the AI fails: '
      '"$_failed" under the button, as today; nobody knows the weight', (
    tester,
  ) async {
    final run = await openRecipePick(
      tester,
      args: recipeLineArgs('3 Zehen Knoblauch'),
      server: const ServerWord.knows({'Knoblauch': serverKnoblauch}),
    );

    await tapAnything(tester);

    expect(run.closed, isFalse, reason: 'no food is taken');
    expect(run.popped, isNull);
    expect(find.byKey(RecipeGuessButton.errorKey), findsOneWidget);
    expect(find.text(_failed), findsOneWidget);
    // The AI was asked once, for the weight.
    expect(run.estimates.descriptions, hasLength(1));
  });
}
