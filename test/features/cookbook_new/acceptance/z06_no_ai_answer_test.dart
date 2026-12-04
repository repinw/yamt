// Z6: without an AI answer the recipe is saved anyway, with a notice.
//
// Red because the types of the AI assignment do not exist yet: this file
// does not compile until the builder adds RecipeAssignmentListener (with
// noticeKey) and the plan's other names (allowed for Z files). Once they
// exist, the tests are red for behaviour (no notice, no retry).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_idea_sheet.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';

import 'assignment_harness.dart';

void main() {
  void expectGeneralSymbol(WidgetTester tester, int index) {
    final row = find.byKey(ValueKey<String>('recipe-ingredient-$index'));
    final disc = find.descendant(
      of: row,
      matching: find.byType(ShoppingItemDisc),
    );
    expect(disc, findsOneWidget, reason: 'Row $index shows a symbol.');
    expect(tester.widget<ShoppingItemDisc>(disc).icon, ShoppingItemIcon.other);
  }

  testWidgets(
    'Z6: Selbst tippen, the AI fails at saving: the recipe is saved, a notice '
    'shows, every line shows the general symbol',
    (tester) async {
      final z = await AssignmentAcceptance.open();
      z.ai.failure = Exception('offline');
      await z.app.start(tester);
      await z.app.typeWholeRecipe(tester, steps: ['Nudeln kochen']);

      await z.app.tapText(tester, 'Rezept speichern');

      final recipe = z.app.saved('Nudelsalat');
      expect(recipe, isNotNull, reason: 'The recipe is saved anyway.');
      expect(recipe!.totalPortions, 2);
      expect(recipe.recipeIngredients, ['200 g Nudeln', '1 Dose Mais']);
      expect(recipe.recipeInstructions, ['Nudeln kochen']);
      expect(
        z.notice,
        findsOneWidget,
        reason: 'The notice that the AI did not answer.',
      );
      expectGeneralSymbol(tester, 0);
      expectGeneralSymbol(tester, 1);
    },
  );

  testWidgets(
    'Z6: Bearbeiten with changed lines, the AI fails at saving: saved, notice',
    (tester) async {
      const lines = ['200 g Nudeln', '1 Dose Mais'];
      const steps = ['Nudeln kochen'];
      final z = await AssignmentAcceptance.open(
        recipes: [
          savedRecipe(
            lines: lines,
            steps: steps,
            assignment: assignmentOf(lines, steps, symbols: ['pasta', 'can']),
          ),
        ],
      );
      z.ai.failure = Exception('offline');
      await z.app.start(tester);
      await openEditPage(tester, z.app, 'recipe-1');
      await z.app.typeInto(
        tester,
        'Nächste Zutat, z. B. 1 Zwiebel',
        '1 Zwiebel',
      );
      await z.app.tapLabel(tester, 'Zutat hinzufügen');

      await z.app.tapText(tester, 'Rezept speichern');

      expect(z.recipe('recipe-1').recipeIngredients, [...lines, '1 Zwiebel']);
      expect(z.notice, findsOneWidget);
    },
  );

  testWidgets(
    'Z6: Rezeptidee "Im Kochbuch speichern", the AI fails: saved, notice',
    (tester) async {
      final z = await AssignmentAcceptance.open();
      z.ai.failure = Exception('offline');
      await z.app.start(tester);
      RecipeIdeaSheet.show(
        tester.element(find.byType(CookbookPage)),
        idea: (
          recipe: savedRecipe(id: 'idea', name: 'Nudelsalat'),
          imagePrompt: 'Ein Nudelsalat',
        ),
        onSaving: (_) {},
      ).ignore();
      await z.app.settle(tester);

      await z.app.tapText(tester, 'Im Kochbuch speichern');

      expect(z.app.saved('Nudelsalat'), isNotNull);
      expect(z.notice, findsOneWidget);
    },
  );

  testWidgets(
    'Z6: when the AI answers on a later try, the recipe gets its assignment '
    'and is not asked again',
    (tester) async {
      final z = await AssignmentAcceptance.open();
      z.ai.failure = Exception('offline');
      await z.app.start(tester);
      await z.app.typeWholeRecipe(tester);
      await z.app.tapText(tester, 'Ohne Anleitung speichern');
      expect(z.app.saved('Nudelsalat')!.recipeAiAssignment, isNull);
      final callsAfterFailure = z.ai.calls;

      z.ai
        ..failure = null
        ..answer = answerWith(symbols: ['pasta', 'can']);
      await z.app.start(tester);

      final assignment = z.app.saved('Nudelsalat')!.recipeAiAssignment;
      expect(assignment, isNotNull, reason: 'The later try fills it in.');
      expect(assignment!.symbolOf(0), ShoppingItemIcon.pasta);
      expect(z.ai.calls, callsAfterFailure + 1);

      await z.app.start(tester);

      expect(z.ai.calls, callsAfterFailure + 1, reason: 'Not asked again.');
    },
  );
}
