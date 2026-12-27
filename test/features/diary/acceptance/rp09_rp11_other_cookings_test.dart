// RP9, RP10, RP11: another household member cooks, cooking again, and a new
// plan of a recipe whose meal is still in the Vorrat. Today is Wednesday
// 2026-12-23. Not covered: the version row of RP11 and "my partner's plans do
// not count" (one account in the harness).
import 'package:flutter_test/flutter_test.dart';

import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

Future<PlanWorld> _lentilWorld(WidgetTester tester, {int left = 2}) async {
  final world = await PlanWorld.open(
    tester,
    recipes: [shakshuka(id: 'linsen')],
  );
  await world.start(tester);
  await world.cook(
    tester,
    recipeId: 'linsen',
    pots: [Pot('p1', 4, 1864, left: left, fat: 80, carbs: 120, protein: 100)],
  );
  return world;
}

Future<List<PlanRow>> _plan(
  PlanWorld world,
  WidgetTester tester,
  List<int> d,
) async {
  final ids = await world.planOnPage(tester, d, recipeId: 'linsen');
  return [for (final id in ids) await world.plan(id)];
}

void main() {
  testWidgets('RP9: a cooking of the partner links my open plans at once', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final ids = await world.planOnPage(tester, [24, 25]);

    final meal = (await world.cook(tester)).single;

    for (final id in ids) {
      final plan = await world.plan(id);
      expect(
        (plan.kcal, plan.estimated, plan.linkedMealId),
        (351.0, false, meal),
      );
    }
  });

  testWidgets('RP10: cooking again links the plans that are not linked yet', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final ids = await world.planOnPage(tester, [24, 26]);
    final first = (await world.cook(
      tester,
      pots: const [
        Pot('p1', 4, 1404, left: 1, fat: 88, carbs: 68, protein: 88),
      ],
    )).single;
    expect((await world.plan(ids.last)).linkedMealId, isNull);

    final second = (await world.cook(
      tester,
      pots: const [Pot('p1', 4, 1600, fat: 90, carbs: 70, protein: 90)],
    )).single;

    final thursday = await world.plan(ids.first);
    final saturday = await world.plan(ids.last);
    expect(thursday.linkedMealId, first);
    expect(thursday.kcal, 351);
    expect(saturday.linkedMealId, second);
    expect(saturday.kcal, 400);
  });

  testWidgets('RP11: one new plan with a free portion is linked at once', (
    tester,
  ) async {
    final world = await _lentilWorld(tester);

    final plan = (await _plan(world, tester, [24])).single;

    expect((plan.kcal, plan.estimated), (466.0, false));
    expect(plan.linkedMealId, isNotNull);
  });

  testWidgets('RP11: three days at once, two portions: the earliest two are '
      'linked', (tester) async {
    final world = await _lentilWorld(tester);

    final plans = await _plan(world, tester, [24, 25, 26]);

    expect(plans.map((p) => p.linkedMealId != null), [true, true, false]);
    expect(plans.every((p) => p.kcal == 466 && !p.estimated), isTrue);
  });

  testWidgets('RP11: both portions already used by my plans: the new plan is '
      'not linked', (tester) async {
    final world = await _lentilWorld(tester);
    await _plan(world, tester, [23, 24]);

    final friday = (await _plan(world, tester, [25])).single;

    expect(
      (friday.kcal, friday.estimated, friday.linkedMealId),
      (466.0, false, null),
    );
  });

  testWidgets('RP11: all portions eaten: the new plan is not linked', (
    tester,
  ) async {
    final world = await _lentilWorld(tester, left: 0);

    final plan = (await _plan(world, tester, [24])).single;

    expect(
      (plan.kcal, plan.estimated, plan.linkedMealId),
      (466.0, false, null),
    );
  });
}
