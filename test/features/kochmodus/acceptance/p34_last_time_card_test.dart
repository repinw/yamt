// P34, P37 at "Wie letztes Mal": the card compares with the cooking that
// "Wie letztes Mal" is (6 portions, Hack 850 g, Kümmel left out), and what
// "Merken" keeps is that cooking with its changes (cookbook_new F14).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'p33_harness.dart';

const _lastCookId = 'last-cook';

/// "Wie letztes Mal · 22. Dez.": the example cooked for 6, Hack 850 g,
/// Kümmel left out, all else as the Original makes it.
RecipeLastCook _lastTime(String recipeId) => RecipeLastCook(
  recipeId: recipeId,
  versionId: _lastCookId,
  cookedAt: DateTime.utc(2026, 12, 22, 12),
  cookingId: 'cook-1',
  runPortions: 6,
  meals: [
    RecipeLastCookMeal(mealId: 'cook-1-pan', portions: 6, inPieces: false),
  ],
  total: const NutritionFacts(kcal: 3360, fat: 84, carbs: 372, protein: 276),
  lines: [
    for (final (i, text) in kochenLines.indexed)
      RecipeLastCookLine(
        text: text,
        index: i + 1,
        amount: i == hack ? 850 : null,
        unit: i == hack ? TemplateIngredientUnit.gram : null,
        state: i == kuemmel
            ? RecipeLastCookLineState.omitted
            : RecipeLastCookLineState.taken,
      ),
  ],
  steps: kochenSteps,
  basePortions: 4,
);

// A real start from "Wie letztes Mal": the lines the page shows, written for
// the shown 6 portions, Kümmel left out.
CookRun _asStarted(CookRun run) =>
    run.settle(lineId(kuemmel), const LineIgnored());

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> cooked(
    WidgetTester tester,
    CookRun Function(CookRun run) change,
  ) async {
    final record = _lastTime('t1');
    final shown = lastTimeRecipe(kochenRecipe(), record, portions: 6).version;
    final run = endRun(
      lines: shown.ingredients,
      portions: 6,
      versionId: _lastCookId,
      originals: [...kochenLines],
      basePortions: 6,
      change: (run) => change(_asStarted(run)),
    );
    await tester.runAsync<void>(
      () =>
          RecipeLastCookRepository(scope: scopeOf(harness))
              .save(_lastTime(run.recipeId!)),
    );
    await openEnd(tester, harness, run);
    await finishCooking(tester, harness);
  }

  testWidgets('P34: "Wie letztes Mal" cooked as it started: no card (K48)', (
    tester,
  ) async {
    await cooked(tester, (run) => run);

    expect(cardTitle, findsNothing);
    expect(find.byKey(versionCardKey), findsNothing);
  });

  testWidgets('P34: "Wie letztes Mal", Kümmel brought back as "Hab ich": the '
      'card says "+ Kümmel", not a difference against the Original', (
    tester,
  ) async {
    await cooked(tester, (run) => run.withNotWeighed(lineId(kuemmel)));

    expect(cardTitle, findsOneWidget);
    expect(inCard('+ Kümmel'), findsOneWidget);
    expect(find.textContaining('Hack 850'), findsNothing);
    expect(find.textContaining('Für 6'), findsNothing);
  });

  testWidgets('P34: "Wie letztes Mal", Hack weighed 400 g: the card compares '
      'with the 850 g of that cooking', (tester) async {
    await cooked(tester, (run) => run.weigh(lineId(hack), 400));

    expect(inCard('Hack 400 statt 850 g'), findsOneWidget);
  });

  testWidgets('P37: "Merken" after "Wie letztes Mal" with Kümmel brought '
      'back: 6 portions, 850 g Hack, Kümmel is a line again', (tester) async {
    await cooked(tester, (run) => run.withNotWeighed(lineId(kuemmel)));

    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));
    await tapAndIdle(tester, harness, find.text('Als neue Fassung'));

    final saved = (await storedVersions(tester, harness)).single;
    expect(saved.portions, 6);
    expect(saved.ingredients, contains('850 g Hack'));
    expect(saved.ingredients.any((line) => line.contains('Kümmel')), isTrue);
  });
}
