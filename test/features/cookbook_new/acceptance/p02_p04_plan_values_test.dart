// P2 to P4: what planning a recipe makes, in the data layer of the account.
// Today is Wednesday 2026-12-23. The plan is made through the sheet "Für
// welche Tage?" of the eat page (P1). Not covered here (no way to drive it
// yet): the version rows of P2, "Nochmal planen" and the copy of a meal time
// (P4).
//
// Red for the right reason today: the own sheet "Shakshuka planen" has no
// meal chips with the keys of the contract and no cells of the eat page's
// sheet, so no plan is made through it.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_entry_ink_well.dart';

import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'recipe_plan_harness.dart';

void main() {
  testWidgets('P2: Thursday and Saturday get one plan of one portion each', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);

    final ids = await world.planOnPage(tester, [24, 26]);

    final plans = await world.plans();
    expect(plans.map((p) => p.id), unorderedEquals(ids));
    expect(plans.map((p) => p.day.day), [24, 26]);
    expect(plans.every((p) => p.meal == MealType.dinner), isTrue);
    for (final plan in plans) {
      expect(plan.kcal, 324);
      expect(plan.estimated, isTrue);
      expect((plan.fat, plan.carbs, plan.protein), (21.0, 16.0, 19.0));
      expect(plan.linkedMealId, isNull);
    }
  });

  testWidgets('P2: the message names recipe and days; "Rückgängig" removes '
      'both plans', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    await world.planOnPage(tester, [24, 26]);

    expect(find.text('Shakshuka für 2 Tage geplant'), findsOneWidget);
    expect(PlanKeys.sheet, findsNothing);
    await world.app.tapText(tester, 'Rückgängig');

    expect(await world.plans(), isEmpty);
  });

  testWidgets('P2: a cooked recipe plans its last cooking, not estimated', (
    tester,
  ) async {
    final world = await PlanWorld.open(
      tester,
      lastCooks: [
        lastCookOf(
          'shakshuka',
          cookedAt: DateTime.utc(2026, 12, 20, 18),
          kcal: 351,
          fat: 22,
          carbs: 17,
          protein: 22,
        ),
      ],
    );
    await world.start(tester);

    final plan = (await world.plan(
      (await world.planOnPage(tester, [24])).single,
    ));

    expect(plan.kcal, 351);
    expect(plan.estimated, isFalse);
    expect((plan.fat, plan.carbs, plan.protein), (22.0, 17.0, 22.0));
  });

  testWidgets('P2: foods in the Vorrat named like the lines change nothing', (
    tester,
  ) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [listRecipe('shakshuka', 'Shakshuka', kcal: 324)],
      stock: [stockNamed('i1', 'Nudeln'), stockNamed('i2', 'Mais')],
    );
    await world.start(tester);

    final plan = await world.plan(
      (await world.planOnPage(tester, [24])).single,
    );

    expect(plan.kcal, 324);
    expect(plan.estimated, isTrue);
    expect(plan.linkedMealId, isNull);
  });

  testWidgets('P2: one day: the message "Shakshuka für heute geplant"', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);

    await world.planOnPage(tester, [23]);

    expect(find.text('Shakshuka für heute geplant'), findsOneWidget);
    expect((await world.plans()).single.day.day, 23);
  });

  testWidgets('P2: the meal I pick is the meal of the plan', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);

    await world.planOnPage(tester, [24], meal: MealType.breakfast);

    expect((await world.plans()).single.meal, MealType.breakfast);
  });

  testWidgets('P3: a recipe without values cannot be planned', (tester) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [listRecipe('pandan', 'Pandan-Kuchen')],
    );
    // The AI has not answered yet, so the recipe has no values.
    world.app.estimate.hold();
    await world.start(tester);
    await world.app.openRecipe(tester, 'pandan');

    expect(isEnabled(tester, 'Planen'), isFalse, reason: 'cannot be tapped');
    await tester.tap(find.byKey(PlanKeys.planButton), warnIfMissed: false);
    await world.app.settle(tester);

    expect(PlanKeys.sheet, findsNothing);

    // Its estimate arrives: "Planen" works.
    world.app.estimate.release();
    await world.app.settle(tester);
    await tester.tap(find.byKey(PlanKeys.planButton));
    await world.app.settle(tester);

    expect(PlanKeys.sheet, findsOneWidget);
  });

  testWidgets('P3: the long press on its Kochbuch row offers no "Planen"', (
    tester,
  ) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [listRecipe('pandan', 'Pandan-Kuchen')],
    );
    world.app.estimate.hold();
    await world.start(tester);

    await tester.longPress(find.byKey(ListKeys.row('pandan')));
    await world.app.settle(tester);

    // "Planen" stands in the menu but cannot be chosen: no sheet opens.
    final planen = find.byKey(CookbookEntryInkWell.planKey);
    expect(planen, findsOneWidget);
    await tester.tap(planen, warnIfMissed: false);
    await world.app.settle(tester);
    expect(PlanKeys.sheet, findsNothing);
    world.app.estimate.release();
    await world.app.settle(tester);
  });

  testWidgets('P4: the long press "Planen" opens the same sheet, then P2', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);

    await tester.longPress(find.byKey(ListKeys.row('shakshuka')));
    await world.app.settle(tester);
    await world.app.tapText(tester, 'Planen');

    expect(PlanKeys.sheet, findsOneWidget);
    expect(find.text('Für welche Tage?'), findsOneWidget);
    await tester.tap(find.byKey(PlanKeys.day(24)));
    await world.app.settle(tester);
    await tester.tap(find.byKey(PlanKeys.submit));
    await world.app.settle(tester);
    final plan = (await world.plans()).single;
    expect((plan.kcal, plan.estimated), (324.0, true));
  });

  testWidgets('P4: the long press "Planen" on its card in "Favoriten" opens '
      'the same sheet, then P2', (tester) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [listRecipe('shakshuka', 'Shakshuka', kcal: 324, pinned: true)],
    );
    await world.start(tester);
    await world.app.chooseRow(tester, CardRow.favourites);

    await tester.longPress(find.byKey(ListKeys.card('shakshuka')));
    await world.app.settle(tester);
    await tester.tap(find.byKey(CookbookEntryInkWell.planKey));
    await world.app.settle(tester);

    expect(PlanKeys.sheet, findsOneWidget);
    await tester.tap(find.byKey(PlanKeys.day(24)));
    await world.app.settle(tester);
    await tester.tap(find.byKey(PlanKeys.submit));
    await world.app.settle(tester);
    final plan = (await world.plans()).single;
    expect((plan.kcal, plan.estimated), (324.0, true));
  });
}
