// RP5 and RP6: ticking off a plan on its day. A linked plan takes one portion
// of its meal; a plan that is not linked takes nothing. Not covered: the stock
// question when the eaten entry is deleted later (today's behaviour, no new
// text); the version row of RP6.
import 'package:flutter_test/flutter_test.dart';

import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

const _threeLeft = Pot('p1', 4, 1404, left: 3, fat: 88, carbs: 68, protein: 88);

void main() {
  testWidgets('RP5: ticking off a linked plan eats 351 kcal and takes one '
      'portion; "Rückgängig" gives it back', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final id = (await world.planOnPage(tester, [24])).single;
    final meal = (await world.cook(tester)).single;
    await world.openDiaryOn(tester, 24);

    await world.tickOff(tester, id);

    final eaten = await world.eaten(24);
    expect(eaten.map((e) => e.name), ['Shakshuka']);
    expect(eaten.single.totalKcal, 351);
    expect((await world.meal(meal))!.remainingPortions, 3);

    await world.app.tapText(tester, 'Rückgängig');

    final plan = await world.plan(id);
    expect(plan.linkedMealId, meal);
    expect(await world.eaten(24), isEmpty);
    expect((await world.meal(meal))!.remainingPortions, 4);
  });

  testWidgets('RP6: a plan never cooked counts as eaten with "≈ 324", takes '
      'nothing', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final id = (await world.planOnPage(tester, [24])).single;
    await world.openDiaryOn(tester, 24);

    await world.tickOff(tester, id);

    final eaten = await world.eaten(24);
    expect(eaten.single.totalKcal, 324);
    expect(await world.app.kitchen.mealCount(), 0);
  });

  testWidgets('RP6: a plan without a free portion counts with the '
      'cooking 351 kcal and takes nothing', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final ids = await world.planOnPage(tester, [24, 25, 26, 27]);
    final meal = (await world.cook(tester, pots: [_threeLeft])).single;
    expect((await world.plan(ids.last)).linkedMealId, isNull);
    await world.openDiaryOn(tester, 27);

    await world.tickOff(tester, ids.last);

    expect((await world.eaten(27)).single.totalKcal, 351);
    expect((await world.meal(meal))!.remainingPortions, 3);
  });
}
