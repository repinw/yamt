import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_recipe_view/product_search_hub_recipe_guess.dart';

import 'recipe_plain_food_harness.dart';

const _before = 'Wir nehmen typische Werte für dich.';
const _working = 'Wir suchen typische Werte …';

void main() {
  for (final (label, server) in const [
    ('a plain food', ServerWord.knows({'Reis': serverReisRoh})),
    ('the AI estimate', ServerWord.knowsNothing()),
  ]) {
    testWidgets('GF16: under "Egal, irgendeins" ($label): "$_before" before '
        'the tap, "$_working" while it works', (tester) async {
      final run = await openRecipePick(
        tester,
        args: recipeLineArgs('240 g Reis'),
        server: server,
        ai: aiEstimate('Reis', portionGrams: 150),
      );
      expect(find.text(_before), findsOneWidget);
      expect(find.text(_working), findsNothing);

      await tester.tap(find.byKey(RecipeGuessButton.buttonKey));
      await tester.pump();

      expect(find.text(_working), findsOneWidget);
      expect(find.text(_before), findsNothing);
      // Must not: the old texts.
      expect(find.text('Wir schätzen die Werte für dich.'), findsNothing);
      expect(find.text('Wir schätzen die Werte …'), findsNothing);

      await tester.pumpAndSettle();
      expect(run.closed, isTrue);
    });
  }

  testWidgets('GF16: the button itself stays "Egal, irgendeins"', (
    tester,
  ) async {
    await openRecipePick(
      tester,
      args: recipeLineArgs('240 g Reis'),
      server: const ServerWord.knows({'Reis': serverReisRoh}),
    );

    expect(find.text('Egal, irgendeins'), findsOneWidget);
    expect(find.text('Wir schätzen die Werte für dich.'), findsNothing);
  });
}
