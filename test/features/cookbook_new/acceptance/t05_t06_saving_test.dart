// T5-T6: saving a typed recipe, without and with steps.
//
// Red for the right reason: the guided pages do not exist yet, so the walk
// through "Rezept", "Selbst tippen", page 1 and page 2 stops at the missing
// text ("Neues Rezept · 1 von 3", "Weiter zu den Zutaten", ...).
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets(
    'T5: "Ohne Anleitung speichern" saves the recipe without a step',
    (tester) async {
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.typeWholeRecipe(tester);

      await app.tapText(tester, 'Ohne Anleitung speichern');

      final recipe = app.saved('Nudelsalat');
      expect(recipe, isNotNull, reason: 'The Kochbuch holds "Nudelsalat".');
      expect(recipe!.totalPortions, 2);
      expect(recipe.recipeIngredients, ['200 g Nudeln', '1 Dose Mais']);
      expect(recipe.recipeInstructions, isEmpty);
    },
  );

  testWidgets('T6: "Rezept speichern" saves the steps in order', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.typeWholeRecipe(
      tester,
      steps: ['Nudeln kochen', 'Alles verrühren'],
    );

    await app.tapText(tester, 'Rezept speichern');

    final recipe = app.saved('Nudelsalat');
    expect(recipe, isNotNull, reason: 'The Kochbuch holds "Nudelsalat".');
    expect(recipe!.totalPortions, 2);
    expect(recipe.recipeIngredients, ['200 g Nudeln', '1 Dose Mais']);
    expect(recipe.recipeInstructions, ['Nudeln kochen', 'Alles verrühren']);
  });
}
