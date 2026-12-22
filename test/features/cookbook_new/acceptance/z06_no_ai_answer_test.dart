// Z6: without an AI answer the recipe is saved anyway, with a notice.
//
// Red because the types of the AI assignment do not exist yet: this file
// does not compile until the builder adds RecipeAssignmentListener (with
// noticeKey) and the plan's other names (allowed for Z files). Once they
// exist, the tests are red for behaviour (no notice, no retry).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_idea_sheet.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import 'assignment_harness.dart';

void main() {
  Finder row(int index) =>
      find.byKey(ValueKey<String>('recipe-ingredient-$index'));

  testWidgets(
    'Z6: Selbst tippen, the AI fails at saving: the recipe is saved, a notice '
    'shows, every line shows its drawn icon as with an AI answer',
    (tester) async {
      // Z6 "Changed 2026-12-22": the lines no longer show "the general
      // symbol"; each shows its drawn icon or its letter.
      final server = FakeItemIconServer(
        answers: {'Nudeln': 'reis', 'Mais': 'gericht'},
      );
      final z = await AssignmentAcceptance.open();
      z.app.extraOverrides = [
        ...z.app.extraOverrides,
        iconServerOverride(server),
      ];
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
      await z.app.openRecipe(tester, recipe.id);
      await z.app.settle(tester);
      expect(iconIn(row(0), 'reis'), findsOneWidget);
      expect(iconIn(row(1), 'gericht'), findsOneWidget);
    },
  );

  testWidgets(
    'Z6: the AI fails and the icon server cannot be reached: every line shows '
    'its letter and no general symbol',
    (tester) async {
      final server = FakeItemIconServer()
        ..postFault = IconServerFault.unreachable;
      final z = await AssignmentAcceptance.open();
      z.app.extraOverrides = [
        ...z.app.extraOverrides,
        iconServerOverride(server),
      ];
      z.ai.failure = Exception('offline');
      await z.app.start(tester);
      await z.app.typeWholeRecipe(tester, steps: ['Nudeln kochen']);

      await z.app.tapText(tester, 'Rezept speichern');

      final recipe = z.app.saved('Nudelsalat')!;
      await z.app.openRecipe(tester, recipe.id);
      await z.app.settle(tester);
      expect(letterIn(row(0), 'N'), findsOneWidget);
      expect(letterIn(row(1), 'M'), findsOneWidget);
      expect(anyIconIn(row(0)), findsNothing);
      expect(anyIconIn(row(1)), findsNothing);
    },
  );

  testWidgets(
    'Z6: Bearbeiten with changed lines, the AI fails at saving: saved, notice',
    (tester) async {
      const lines = ['200 g Nudeln', '1 Dose Mais'];
      const steps = ['Nudeln kochen'];
      final z = await AssignmentAcceptance.open(
        recipes: [
          savedRecipe(steps: steps, assignment: assignmentOf(lines, steps)),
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
          recipe: savedRecipe(id: 'idea', steps: ['Nudeln kochen']),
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
      await z.app.typeWholeRecipe(tester, steps: ['Nudeln kochen']);
      await z.app.tapText(tester, 'Rezept speichern');
      expect(z.app.saved('Nudelsalat')!.recipeAiAssignment, isNull);
      final callsAfterFailure = z.ai.calls;

      z.ai
        ..failure = null
        ..answer = answerWith(symbols: ['pasta', 'can']);
      await z.app.start(tester);

      final assignment = z.app.saved('Nudelsalat')!.recipeAiAssignment;
      expect(assignment, isNotNull, reason: 'The later try fills it in.');
      expect(z.ai.calls, callsAfterFailure + 1);

      await z.app.start(tester);

      expect(z.ai.calls, callsAfterFailure + 1, reason: 'Not asked again.');
    },
  );
}
