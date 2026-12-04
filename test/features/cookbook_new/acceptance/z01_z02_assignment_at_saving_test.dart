// Z1-Z2: the AI gives every line a symbol and its steps when a recipe is
// saved, and the assignment follows the AI, not the words of the step.
//
// Red because the types of the AI assignment do not exist yet: this file
// does not compile until the builder adds RecipeAssignmentListener,
// recipeAssignmentsControllerProvider and the rest of the plan's names
// ("does not compile because type X is missing", allowed for Z files). Once
// they exist, the tests are red for behaviour: no assignment is stored.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_idea_sheet.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

import '../../../support/prepared_meal_test_data.dart';
import 'assignment_harness.dart';

void main() {
  testWidgets(
    'Z1: "Ohne Anleitung speichern" gives every line a symbol, without steps',
    (tester) async {
      final z = await AssignmentAcceptance.open();
      z.ai.answer = answerWith(symbols: ['pasta', 'can']);
      await z.app.start(tester);
      await z.app.typeWholeRecipe(tester);

      await z.app.tapText(tester, 'Ohne Anleitung speichern');

      expect(z.ai.calls, 1, reason: 'The AI is asked once at saving.');
      expect(z.ai.inputs.single['name'], 'Nudelsalat');
      expect(z.ai.inputs.single['lines'], ['200 g Nudeln', '1 Dose Mais']);
      expect(z.ai.inputs.single['steps'], isEmpty);
      final recipe = z.app.saved('Nudelsalat')!;
      final assignment = recipe.recipeAiAssignment;
      expect(assignment, isNotNull, reason: 'The recipe holds an assignment.');
      expect(
        assignment!.isFor(recipe.recipeIngredients, recipe.recipeInstructions),
        isTrue,
      );
      expect(assignment.symbolOf(0), ShoppingItemIcon.pasta);
      expect(assignment.symbolOf(1), ShoppingItemIcon.can);
    },
  );

  testWidgets('Z1: "Rezept speichern" also assigns the steps', (tester) async {
    final z = await AssignmentAcceptance.open();
    z.ai.answer = answerWith(
      symbols: ['pasta', 'can'],
      uses: [
        [(0, 'Nudeln')],
        [(0, ''), (1, 'Mais')],
      ],
    );
    await z.app.start(tester);
    await z.app.typeWholeRecipe(
      tester,
      steps: ['Nudeln kochen', 'Mais dazugeben'],
    );

    await z.app.tapText(tester, 'Rezept speichern');

    expect(z.ai.calls, 1);
    expect(z.ai.inputs.single['steps'], ['Nudeln kochen', 'Mais dazugeben']);
    final assignment = z.app.saved('Nudelsalat')!.recipeAiAssignment;
    expect(assignment, isNotNull);
    expect(assignment!.linesOfStep(0).map((use) => use.line), [0]);
    expect(assignment.linesOfStep(1).map((use) => use.line), [0, 1]);
  });

  testWidgets(
    'Z1: a recipe saved by another flow (scan, list, link, share, cooked) '
    'gets its symbols when it lands in the Kochbuch',
    (tester) async {
      final z = await AssignmentAcceptance.open();
      z.ai.answer = answerWith(symbols: ['fish', 'herb']);
      await z.app.start(tester);

      await tester.runAsync(
        () => z.app.templates.save(
          savedRecipe(
            id: 'other-flow',
            name: 'Fischpfanne',
            lines: ['300 g Lachs', '1 Bund Dill'],
            steps: ['Braten.'],
          ),
        ),
      );
      await z.app.settle(tester);

      expect(z.ai.calls, 1);
      final assignment = z.assignment('other-flow');
      expect(assignment, isNotNull);
      expect(assignment!.symbolOf(0), ShoppingItemIcon.fish);
      expect(assignment.symbolOf(1), ShoppingItemIcon.herb);
    },
  );

  testWidgets('Z1: a saved Vorlage gets a symbol for each of its foods', (
    tester,
  ) async {
    final z = await AssignmentAcceptance.open();
    await z.app.start(tester);

    await tester.runAsync(
      () => z.app.templates.save(
        preparedMealTestData(id: 'vorlage', name: 'Reisschüssel'),
      ),
    );
    await z.app.settle(tester);

    expect(z.ai.calls, 1);
    final vorlage = z.recipe('vorlage');
    expect(vorlage.recipeAiAssignment, isNotNull);
    expect(vorlage.recipeAiAssignment!.lines, hasLength(1));
  });

  testWidgets('Z1: "Im Kochbuch speichern" of the Rezeptidee assigns too', (
    tester,
  ) async {
    final z = await AssignmentAcceptance.open();
    z.ai.answer = answerWith(symbols: ['pasta', 'can']);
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

    expect(z.ai.calls, 1);
    final assignment = z.app.saved('Nudelsalat')!.recipeAiAssignment;
    expect(assignment, isNotNull);
    expect(assignment!.symbolOf(0), ShoppingItemIcon.pasta);
  });

  testWidgets(
    'Z2: step 2 uses the lines the AI names, although its sentence names '
    'none of them',
    (tester) async {
      final z = await AssignmentAcceptance.open();
      z.ai.answer = answerWith(
        symbols: ['vegetable', 'fish', 'can', 'spice'],
        uses: [
          const [],
          [(1, 'Thunfisch'), (2, 'Mais'), (3, 'Mayonnaise')],
        ],
      );
      await z.app.start(tester);
      await z.app.typeWholeRecipe(
        tester,
        name: 'Nudelsalat',
        lines: [
          '1 Zwiebel',
          '1 Dose Thunfisch',
          '1 Dose Mais',
          '2 EL Mayonnaise',
        ],
        steps: ['Nudeln kochen.', 'Alles verrühren.'],
      );

      await z.app.tapText(tester, 'Rezept speichern');

      final assignment = z.app.saved('Nudelsalat')!.recipeAiAssignment;
      expect(assignment, isNotNull);
      expect(assignment!.linesOfStep(1).map((use) => use.line), [1, 2, 3]);
      expect(assignment.linesOfStep(0), isEmpty);
      for (var step = 0; step < 2; step++) {
        expect(
          assignment.linesOfStep(step).map((use) => use.line),
          isNot(contains(0)),
          reason: '"1 Zwiebel" belongs to no step.',
        );
      }
    },
  );
}
