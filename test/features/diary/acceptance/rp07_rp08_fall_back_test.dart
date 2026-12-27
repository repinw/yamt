// RP7 and RP8: eaten stays, a discarded meal or too few portions let plans
// fall back to what the recipe shows, a removed recipe deletes no plan.
// Today is Wednesday 2026-12-23. Not covered: the race "the last portion is
// eaten while the plan is ticked" (it needs two phones at one moment).
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../cookbook_new/acceptance/acceptance_harness.dart'
    show tapRecipeMenuItem;
import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

Future<(PlanWorld, List<String>, String)> _linked(
  WidgetTester tester,
  List<int> days,
) async {
  final world = await PlanWorld.open(tester);
  await world.start(tester);
  final ids = await world.planOnPage(tester, days);
  final meal = (await world.cook(tester)).single;
  return (world, ids, meal);
}

Future<void> _removeRecipe(WidgetTester tester, PlanWorld world) async {
  await world.app.openRecipe(tester, 'shakshuka');
  await tapRecipeMenuItem(tester, world.app, 'Entfernen');
  await tapDeed(tester, settle: false);
  await world.app.settle(tester);
}

void main() {
  testWidgets('RP7: a discarded meal unlinks the plans; they show the last '
      'cooking, no "≈"; an eaten entry stays', (tester) async {
    final (world, ids, meal) = await _linked(tester, [24, 25]);
    await world.openDiaryOn(tester, 24);
    await world.tickOff(tester, ids.first);

    await world.discard(tester, meal);

    final plan = await world.plan(ids.last);
    expect(
      (plan.kcal, plan.estimated, plan.linkedMealId),
      (351.0, false, null),
    );
    final eaten = await world.eaten(24);
    expect((eaten.single.name, eaten.single.totalKcal), ('Shakshuka', 351));
  });

  testWidgets('RP7: a removed recipe deletes no plan; linked plans stay '
      'linked; then a discarded meal unlinks and keeps the values', (
    tester,
  ) async {
    final (world, ids, meal) = await _linked(tester, [24]);

    await _removeRecipe(tester, world);

    var plan = await world.plan(ids.single);
    expect((plan.kcal, plan.linkedMealId), (351.0, meal));
    await world.discard(tester, meal);
    plan = await world.plan(ids.single);
    expect(
      (plan.kcal, plan.estimated, plan.linkedMealId),
      (351.0, false, null),
    );
  });

  testWidgets('RP7: "Rückgängig" after removing the recipe changes nothing '
      'at the plans', (tester) async {
    final (world, ids, meal) = await _linked(tester, [24]);
    await _removeRecipe(tester, world);

    await world.app.tapText(tester, 'Rückgängig');

    final plan = await world.plan(ids.single);
    expect(
      (plan.kcal, plan.estimated, plan.linkedMealId),
      (351.0, false, meal),
    );
  });

  testWidgets('RP8: 2 of 3 portions eaten another way: the latest plans fall '
      'back to the last cooking', (tester) async {
    final (world, ids, meal) = await _linked(tester, [24, 25, 26]);
    await world.setLeft(tester, meal, 1);

    final plans = [for (final id in ids) await world.plan(id)];

    expect(plans[0].linkedMealId, meal);
    for (final plan in plans.skip(1)) {
      expect(
        (plan.kcal, plan.estimated, plan.linkedMealId),
        (351.0, false, null),
      );
    }
  });
}
