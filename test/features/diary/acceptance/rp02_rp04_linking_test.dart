// RP2, RP3, RP4: after a cooking, my plans of the recipe take the real values
// by themselves. Data layer of the account; today is Wednesday 2026-12-23.
// An unticked plan of today or later that got no portion is not linked, but
// shows the last cooking's values (coordinator 2026-12-24); a plan whose
// version was never cooked keeps its estimate; past days stay as they are.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import '../../cookbook_new/acceptance/list_harness.dart';
import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

const _noMeal = Pot('p1', 4, 1404, left: 0, fat: 88, carbs: 68, protein: 88);
const _threeLeft = Pot('p1', 4, 1404, left: 3, fat: 88, carbs: 68, protein: 88);

void _expectReal(PlanRow plan, {String? meal}) {
  expect(plan.kcal, 351, reason: 'kcal');
  expect(plan.estimated, isFalse, reason: 'no "≈"');
  expect((plan.fat, plan.carbs, plan.protein), (22.0, 17.0, 22.0));
  expect(plan.linkedMealId, meal);
}

Future<(PlanWorld, List<String>)> _planned(
  WidgetTester tester,
  List<int> days,
) async {
  final world = await PlanWorld.open(tester);
  await world.start(tester);
  return (world, await world.planOnPage(tester, days));
}

void main() {
  testWidgets('RP2: both plans are linked to the new meal, real values', (
    tester,
  ) async {
    final (world, ids) = await _planned(tester, [24, 26]);

    final meals = await world.cook(tester);

    for (final id in ids) {
      _expectReal(await world.plan(id), meal: meals.single);
    }
  });

  testWidgets('RP2: free cooking of a dish named "Shakshuka" changes nothing', (
    tester,
  ) async {
    final (world, ids) = await _planned(tester, [24]);

    await world.cook(tester, recipeId: null);

    final plan = await world.plan(ids.single);
    expect((plan.kcal, plan.estimated, plan.linkedMealId), (324.0, true, null));
  });

  testWidgets('RP2: another recipe with the same name changes nothing', (
    tester,
  ) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [shakshuka(), listRecipe('other', 'Shakshuka', kcal: 500)],
    );
    await world.start(tester);
    final ids = await world.planOnPage(tester, [24]);

    await world.cook(tester, recipeId: 'other');

    final plan = await world.plan(ids.single);
    expect((plan.kcal, plan.estimated, plan.linkedMealId), (324.0, true, null));
  });

  testWidgets('RP2: "Jetzt essen" ate 1 portion, 3 are in the Vorrat: '
      'Thursday to Saturday linked, Sunday shows the cooking, not linked', (
    tester,
  ) async {
    final (world, ids) = await _planned(tester, [24, 25, 26, 27]);

    final meal = (await world.cook(tester, pots: [_threeLeft])).single;

    for (final id in ids.take(3)) {
      _expectReal(await world.plan(id), meal: meal);
    }
    _expectReal(await world.plan(ids.last));
  });

  testWidgets('RP2: all 4 portions eaten at once: none linked, all show the '
      'cooking', (tester) async {
    final (world, ids) = await _planned(tester, [24, 25, 26, 27]);

    await world.cook(tester, pots: [_noMeal]);

    for (final id in ids) {
      _expectReal(await world.plan(id));
    }
  });

  testWidgets('RP3: 5 plans, 3 portions: the earliest 3 by day and meal are '
      'linked', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final thuDinner = (await world.planOnPage(tester, [24])).single;
    final friLunch = (await world.planOnPage(tester, [
      25,
    ], meal: MealType.lunch)).single;
    final friDinner = (await world.planOnPage(tester, [25])).single;
    final sat = (await world.planOnPage(tester, [26])).single;
    final sun = (await world.planOnPage(tester, [
      27,
    ], meal: MealType.lunch)).single;

    final meal = (await world.cook(
      tester,
      runPortions: 3,
      pots: [const Pot('p1', 3, 1053, fat: 66, carbs: 51, protein: 66)],
    )).single;

    for (final id in [thuDinner, friLunch, friDinner]) {
      _expectReal(await world.plan(id), meal: meal);
    }
    for (final id in [sat, sun]) {
      _expectReal(await world.plan(id));
    }
  });

  testWidgets('RP4: a plan on a past day is not linked; today is, whatever '
      'the meal time', (tester) async {
    final world = await PlanWorld.open(tester);
    world.now = dec(21);
    await world.start(tester);
    final monday = (await world.planOnPage(tester, [21])).single;
    world.now = wednesday;
    await world.start(tester);
    final thursday = (await world.planOnPage(tester, [24])).single;
    final today = (await world.planOnPage(tester, [
      23,
    ], meal: MealType.snack)).single;

    final meal = (await world.cook(tester)).single;

    final past = await world.plan(monday);
    expect((past.kcal, past.estimated, past.linkedMealId), (324.0, true, null));
    _expectReal(await world.plan(thursday), meal: meal);
    _expectReal(await world.plan(today), meal: meal);
  });
}
