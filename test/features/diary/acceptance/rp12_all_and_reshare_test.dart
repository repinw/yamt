// RP12, the two proposals of 2026-12-24: "Alle wie geplant gegessen" asks for
// the plans that need a sheet after it ate the others at once, and "Anders
// teilen" keeps a linked plan at one portion of the new sharing.
import 'package:flutter_test/flutter_test.dart';

import '../../cookbook_new/acceptance/list_harness.dart';
import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

const _nudeln = Pot('nudeln', 4, 1800, fat: 80, carbs: 200, protein: 60);
const _sosse = Pot('sosse', 4, 1000, fat: 40, carbs: 100, protein: 20);

void main() {
  testWidgets('RP12: "Alle wie geplant gegessen" eats the plan without a '
      'question at once and asks for the other', (tester) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [shakshuka(), listRecipe('linsen', 'Linsen', kcal: 200)],
    );
    await world.start(tester);
    final nudeln = (await world.planOnPage(tester, [24])).single;
    final linsen = (await world.planOnPage(tester, [
      24,
    ], recipeId: 'linsen')).single;
    await world.cook(
      tester,
      recipeId: 'linsen',
      name: 'Linsen',
      pots: [const Pot('l1', 2, 800)],
      runPortions: 2,
    );
    await world.cook(tester, pots: [_nudeln, _sosse]);
    await world.openDiaryOn(tester, 24);

    await world.tickOffAll(tester, linsen);

    // Linsen needed no question, so it is eaten; the sheet waits for the
    // other plan.
    expect((await world.eaten(24)).map((e) => e.name), ['Linsen']);
    expect(find.byKey(PlanKeys.takeSheet), findsOneWidget);
    expect((await world.plan(nudeln)).linkedMealId, isNotNull);

    final meals = await world.mealIds();
    final nudelnMeal = meals.singleWhere((id) => id.endsWith('-nudeln'));
    final sosseMeal = meals.singleWhere((id) => id.endsWith('-sosse'));
    await tester.enterText(find.byKey(PlanKeys.takeAmount(nudelnMeal)), '1');
    await tester.enterText(find.byKey(PlanKeys.takeAmount(sosseMeal)), '1');
    await world.app.settle(tester);
    await world.app.tapText(tester, 'Eintragen');

    final eaten = await world.eaten(24);
    expect(eaten.map((e) => e.name).toSet(), {'Linsen', 'Shakshuka'});
  });

  testWidgets('RP12: "Anders teilen" keeps a linked plan at one portion of the '
      'new sharing', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final id = (await world.planOnPage(tester, [24])).single;
    final meal = (await world.cook(
      tester,
      pots: [const Pot('p1', 4, 2800)],
    )).single;
    expect((await world.plan(id)).kcal, 700);

    await world.reshare(tester, meal, 5);
    expect((await world.meal(meal))!.totalPortions, 5);

    final plan = await world.plan(id);
    expect(plan.linkedMealId, meal);
    expect(plan.kcal, 560);
    expect(plan.estimated, isFalse);
    await world.openDiaryOn(tester, 24);
    final row = (await world.rowTexts(tester, id)).join(' | ');
    expect(row, contains('1 Portion'));
    expect(row, contains('560 kcal'));
  });
}
