import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_lines_harness.dart';
import 'p13_pick_fixtures.dart';
import 'p43_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'vorbereiten_harness.dart';

// P43 (phone test 2026-12-25, commit 1b21ad34b): "Nicht wiegen" on "≈ 3 g
// Salz" never gave the line its food. The plain food list knows Salz (0 kcal,
// salt 95.36). The page shows the "≈ 3 g" from the recipe's own weight of the
// line (`PreparedMeal.recipeLineWeights`, `KochmodusLineView.recipeEstimate`),
// which the run line does not always carry as its `roughWeight`.

/// Salz as the plain food list answers it live.
const _salz = PlainFood(
  'salz',
  'Salz',
  kcal: 0,
  fat: 0,
  carbs: 0,
  protein: 0,
  salt: 95.36,
  saturated: 0,
  sugars: 0,
  icon: 'salz',
  portionName: '1 TL',
  portionAmount: 7,
);

const _rough = CookRoughWeight(amount: 3, unit: TemplateIngredientUnit.gram);
const _recipeWeights = {
  'Salz': RecipeLineWeight(
    amount: 3,
    unit: RecipeLineWeightUnit.gram,
    source: RecipeLineWeightSource.ai,
  ),
};

const _note = 'Wir konnten die Nährwerte noch nicht schätzen.';

void main() {
  testWidgets('P43: Salz as the list answers it, the weight on the run line: '
      'the food arrives with 3 g and 0 kcal; "Alles bereit" shows no '
      '"Nährwerte fehlen" and no note', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([textLine('s', 'Salz', roughWeight: _rough)]),
      plainFoods: const [_salz],
      recipeWeights: _recipeWeights,
    );

    await e.tapOnCard('Nicht wiegen');

    final run = await e.stored();
    final line = run.lineOf('s')!;
    expect(line.settlement, isA<LineAssigned>());
    expect((line.settlement as LineAssigned).takes.single.amount, 3);
    expect(e.harness.cook.inventory.items.single.nutrition?.per100Kcal, 0);
    final card = e.flat(e.card);
    expect(card, contains('Alles bereit'));
    expect(card, isNot(contains('Nährwerte fehlen')));
    expect(card, isNot(contains(_note)));
  });

  testWidgets('P43: Salz, the 3 g only on the recipe (the run line carries '
      'none): the plain food Salz takes exactly 3 g, the AI is not asked', (
    tester,
  ) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([
        textLine('s', 'Salz'),
        textLine('k', '200 g Karotten'),
      ]),
      plainFoods: const [_salz],
      recipeWeights: _recipeWeights,
    );

    await e.tapOnCard('Nicht wiegen');

    final run = await e.stored();
    final line = run.lineOf('s')!;
    expect(line.settlement, isA<LineAssigned>());
    expect((line.settlement as LineAssigned).takes.single.amount, 3);
    expect(e.queries.estimates, isEmpty, reason: 'the plain food comes first');
    expect(e.harness.cook.inventory.items.single.nutrition?.per100Kcal, 0);
  });

  testWidgets('P43: Salz, the 3 g only on the recipe, the AI does not '
      'answer: the plain food still gives the line 3 g, "Alles bereit" '
      'carries no "Nährwerte fehlen"', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([textLine('s', 'Salz')]),
      plainFoods: const [_salz],
      recipeWeights: _recipeWeights,
      estimateFails: true,
    );

    await e.tapOnCard('Nicht wiegen');
    await e.waitAWhile();

    final run = await e.stored();
    final line = run.lineOf('s')!;
    expect(line.settlement, isA<LineAssigned>());
    expect((line.settlement as LineAssigned).takes.single.amount, 3);
    final card = e.flat(e.card);
    expect(card, isNot(contains('Nährwerte fehlen')));
    expect(card, isNot(contains(_note)));
  });

  testWidgets('P43: Salz, the 3 g only on the recipe: "Weglassen", then '
      '"Nicht wiegen" in the sheet of the row takes exactly 3 g', (
    tester,
  ) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([
        textLine('s', 'Salz'),
        textLine('k', '200 g Karotten'),
      ]),
      plainFoods: const [_salz],
      recipeWeights: _recipeWeights,
    );
    await e.tapOnCard('Weglassen');
    expect((await e.line('s')).settlement, const LineIgnored());

    await e.tapRowAction('s', 'Nicht wiegen');

    final run = await e.stored();
    final line = run.lineOf('s')!;
    expect(line.settlement, isA<LineAssigned>());
    expect((line.settlement as LineAssigned).takes.single.amount, 3);
    expect(run.isNotWeighed('s'), isTrue);
  });

  group('Salz known with 0 kcal, "nicht gewogen", beside a known line', () {
    late KochmodusCookingHarness harness;

    setUp(() async {
      harness = await KochmodusCookingHarness.open();
      harness.utensils.utensils = [];
    });

    Future<void> openPortions(WidgetTester tester) => openLines(
      tester,
      harness,
      lines: const ['Salz', '100 g Mehl'],
      foods: const ['Salz', 'Mehl'],
      settlements: [
        assigned({'salt': 3}),
        assigned({'flour': 100}),
      ],
      stock: [
        stockItem(
          'salt',
          3,
          nutrition: const GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 0,
            per100Protein: 0,
            per100Carbs: 0,
            per100Fat: 0,
          ),
        ).copyWith(name: 'Salz', neverStocked: true),
        stockItem(
          'flour',
          1000,
          nutrition: const GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 300,
            per100Protein: 1,
            per100Carbs: 1,
            per100Fat: 1,
          ),
        ).copyWith(name: 'Mehl'),
      ],
      estimated: {'line-0'},
      at: CookRunStep.portion,
      meals: const [
        CookMealDraft(
          potId: 'pan',
          name: 'Eintopf',
          count: 2,
          inPieces: false,
          grossWeight: 1077 + 400,
        ),
      ],
    );

    testWidgets('P43: "Fertig gekocht" shows no "Nährwerte fehlen" and no '
        'note', (tester) async {
      await openPortions(tester);

      final text = joined(tester, find.byType(Scaffold));
      expect(text, contains('Fertig gekocht'));
      expect(text, isNot(contains('Nährwerte fehlen')));
      expect(text, isNot(contains(_note)));
    });

    testWidgets('P43: the end screen shows no "Nährwerte fehlen" and no '
        'note', (tester) async {
      await openPortions(tester);
      await tester.ensureVisible(find.text('In den Vorrat legen'));
      await harness.idle(tester);
      await tester.tap(find.text('In den Vorrat legen'));
      await harness.idle(tester);

      final text = joined(tester, find.byType(Scaffold));
      expect(text, isNot(contains('Nährwerte fehlen')));
      expect(text, isNot(contains(_note)));
    });
  });
}
