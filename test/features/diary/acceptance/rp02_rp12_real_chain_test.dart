// RP2 and RP12 through the real chain: a day plan of a recipe is linked and
// shows the real values after "Fertig" ran through `CookRunFinishService`
// (not a meal written by hand), and after "Anders teilen" ran through the
// controller of the Vorrat (`splitPreparedMeal` -> `changePortions`) or the
// edit of the meal (`updatePreparedMealDetails`).
//
// The meal comes from a cooking of 400 g flour (100 kcal, 1 g of each macro
// per 100 g) in 4 portions: 100 kcal, F 1, KH 1, E 1 per portion.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meals_controller.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../cookbook_new/acceptance/recipe_plan_harness.dart';
import '../../kochmodus/application/cook_services_harness.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';

const _pot = CookMealDraft(
  potId: 'pot-a',
  name: 'Shakshuka',
  count: 4,
  inPieces: false,
  grossWeight: 2400,
);

CookRun _run() => buildCookRun(
  id: 'recipe-shakshuka',
  recipeId: 'shakshuka',
  step: CookRunStep.portion,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const [],
  meals: const [_pot],
  lines: [
    textLine(
      'line-0',
      '400 g Mehl',
      settlement: assigned({'flour': 400}),
      potId: 'pot-a',
    ),
  ],
);

// Plans on Thursday and Saturday, then the real "Fertig". Returns the ids of
// the plans and of the cooked meal.
Future<(PlanWorld, List<String>, String)> _plannedAndCooked(
  WidgetTester tester,
) async {
  final world = await PlanWorld.open(tester);
  await world.start(tester);
  final plans = await world.planOnPage(tester, [24, 26]);
  final run = _run();
  await tester.runAsync(
    () => world.app.kitchen.stock([stockItem('flour', 1000)]),
  );
  await world.app.kitchen.createRunAndWait(tester, run);
  final summary = await CookHarness.inApp(
    tester,
    world.app.container.read(cookRunFinishServiceProvider).finish(run.id),
  );
  await world.app.settle(tester);
  return (world, plans, summary.meals.single.id);
}

void main() {
  testWidgets('RP2: a real "Fertig" links both plans and they show the real '
      'values, no "≈"', (tester) async {
    final (world, plans, mealId) = await _plannedAndCooked(tester);

    final stored = await world.meal(mealId);
    expect(stored, isNotNull, reason: 'the finish stored the meal');
    for (final id in plans) {
      final plan = await world.plan(id);
      expect(plan.linkedMealId, mealId);
      expect(plan.kcal, 100);
      expect((plan.fat, plan.carbs, plan.protein), (1.0, 1.0, 1.0));
      expect(plan.estimated, isFalse);
    }
  });

  testWidgets('RP12: "Anders teilen" (splitPreparedMeal) keeps the plans '
      'linked at one portion of the new sharing', (tester) async {
    final (world, plans, mealId) = await _plannedAndCooked(tester);

    final saved = await CookHarness.inApp(
      tester,
      world.app.container
          .read(preparedMealsControllerProvider.notifier)
          .splitPreparedMeal(mealId: mealId, portions: 5),
    );
    await world.app.settle(tester);

    expect(saved, isTrue);
    expect((await world.meal(mealId))!.totalPortions, 5);
    for (final id in plans) {
      final plan = await world.plan(id);
      expect(plan.linkedMealId, mealId);
      expect(plan.kcal, 80);
      expect(plan.estimated, isFalse);
    }
  });

  testWidgets('RP12: sharing anew through the edit of the meal '
      '(updatePreparedMealDetails) keeps the plans linked at one portion of '
      'the new sharing', (tester) async {
    final (world, plans, mealId) = await _plannedAndCooked(tester);
    final before = (await world.meal(mealId))!;

    // The edit page hands in the foods as they are; without them a change of
    // the portions is no edit.
    final saved = await CookHarness.inApp(
      tester,
      world.app.container
          .read(preparedMealsControllerProvider.notifier)
          .updatePreparedMealDetails(
            mealId: mealId,
            name: before.name,
            totalPortions: 5,
            items: const [
              PreparedMealItemInput(itemId: 'flour', usedAmount: 400),
            ],
          ),
    );
    await world.app.settle(tester);

    expect(saved, isTrue, reason: 'the edit is saved');
    expect((await world.meal(mealId))!.totalPortions, 5);
    for (final id in plans) {
      final plan = await world.plan(id);
      expect(plan.linkedMealId, mealId);
      expect(plan.kcal, 80);
      expect(plan.estimated, isFalse);
    }
  });
}
