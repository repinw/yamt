// Shared setup of the F22 tests about the step assignment of a Fassung
// (#1028): the Original is the noodle recipe of K10 with its assignment; the
// Fassung has three lines and its own assignment, which fits only its lines.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../cookbook_new/acceptance/version_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'recipe_step_acceptance_harness.dart';

export '../../cookbook_new/acceptance/version_fixtures.dart'
    show FakeVersionAssignments;

/// The id of the Fassung of these tests.
const fassungId = 'v-tuna';

/// The lines of the Fassung: three of the Original's five.
const fassungLines = ['200 g Nudeln', '1 Dose Thunfisch', '2 EL Mayonnaise'];

/// The steps of the Fassung.
const fassungSteps = [
  'Wasser aufsetzen.',
  'Thunfisch und Mayonnaise verrühren.',
  'Alles verrühren.',
];

/// What the Fassung's assignment names: in step 1 only line 2, in step 2
/// only line 0, so the Original's assignment would show other tiles.
const fassungStepLines = <StepLines>[
  [],
  [(2, 'Mayonnaise')],
  [(0, '')],
];

/// The Fassung, with its own assignment unless [assigned] is false.
RecipeVersion fassung({bool assigned = true}) => RecipeVersion(
  id: fassungId,
  recipeId: 't1',
  name: 'Mit Thunfisch',
  createdAt: kochmodusTestStart,
  updatedAt: kochmodusTestStart,
  portions: 4,
  ingredients: fassungLines,
  originals: [noodleLines[0], noodleLines[2], noodleLines[4]],
  steps: fassungSteps,
  ignoredIngredients: const [],
  lineWeights: const {},
  amountConversions: const {},
  assignment: assigned
      ? RecipeAiAssignment(
          key: recipeAssignmentKey(fassungLines, fassungSteps),
          steps: [
            for (final lines in fassungStepLines)
              RecipeStepAssignment(
                lines: [
                  for (final (line, mention) in lines)
                    RecipeStepLine(line: line, mention: mention),
                ],
              ),
          ],
        )
      : null,
);

/// The recipe `t1` as the Kochbuch has it: the noodle recipe, assigned.
PreparedMeal original() => assignedRecipe();

/// The household's scope, as the page's providers read the versions.
HouseholdDataScope scopeOf(KochmodusCookingHarness harness) => (
  householdId: 'h1',
  firestore: harness.cook.firestore,
  cipher: harness.cook.cipher,
);

/// The repository of the household's versions.
RecipeVersionRepository versionsOf(KochmodusCookingHarness harness) =>
    RecipeVersionRepository(scope: scopeOf(harness));

/// Makes the AI of the step assignment [ai] and stores [saved] before a page
/// opens; the Kochbuch holds the Original.
Future<void> prepare(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  FakeVersionAssignments ai, {
  RecipeVersion? saved,
}) async {
  harness.extraOverrides = [
    recipeAssignmentRepositoryProvider.overrideWithValue(ai),
  ];
  addRecipe(harness, original());
  await harness.stock(tester, noodleStock());
  if (saved != null) {
    await tester.runAsync(() => versionsOf(harness).save(saved));
  }
}

/// A stored cooking in the guide at step [at]: of the Fassung's lines with
/// [versionId], or of the Original's when [versionId] is `null`.
CookRun cooking(String? versionId, int at) => versionId == null
    ? guideRun(original(), at)
    : cookRunWith(
        guideRun(fassung().applyTo(original()), at),
        versionId: versionId,
      );
