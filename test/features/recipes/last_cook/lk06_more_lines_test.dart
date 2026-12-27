// LK6, further cases of what the last cooking keeps: the portions of free
// cooking, added lines that were left out, amounts of added lines at another
// portion count, and what a new sharing of the meal keeps.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import 'last_cook_harness.dart';

void main() {
  test('LK6: free cooking keeps the portions of its finished meals as base '
      'portions, no planned number, and no steps', () async {
    final h = await LastCookHarness.open();
    final run = freeRun(toCookbook: true);
    final recipeId = 'cookbook-${run.cookingId}';

    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'a'),
        portions: 2,
        foods: const [Food('i-a', 'A', kcal: 400)],
      ),
      cookedMeal(
        mealIdOf(run, 'b'),
        portions: 3,
        foods: const [Food('i-b', 'B', kcal: 600)],
      ),
    ], recipeId: recipeId);

    final last = (await h.own(recipeId))!;
    expect(last.basePortions, 5);
    expect(last.runPortions, isNull);
    expect(last.steps, isEmpty);
  });

  test('LK6: an added line that was left out again is not kept', () async {
    final h = await LastCookHarness.open();
    final run = recipeRun(
      lines: [
        textLine('l1', '200 g Linsen'),
        textLine(
          'l2',
          '1 Karotte',
          origin: CookLineOrigin.added,
          settlement: const LineIgnored(),
        ),
        textLine('l3', '1 TL Kümmel', settlement: const LineIgnored()),
      ],
    );

    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 4,
        foods: const [Food('i-1', 'X', kcal: 8)],
      ),
    ]);

    final kept = keptLines((await h.own('linsensuppe'))!);
    expect(kept.map((line) => line.text), ['200 g Linsen', '1 TL Kümmel']);
    expect(
      kept.last.state,
      'omitted',
      reason: 'a recipe line that was left out stays, marked',
    );
  });

  test('LK6: at another portion count a recipe line keeps its amount for '
      'those portions, an added line as the cook set it', () async {
    final h = await LastCookHarness.open();
    // Base 4, cooked for 6: the recipe line "200 g" reads 300 g in this
    // cooking; the cook set 450 g. An added line is not scaled.
    final run = recipeRun(
      portions: 6,
      lines: [
        textLine(
          'l1',
          '200 g Linsen',
          amount: 300,
          unit: TemplateIngredientUnit.gram,
          settlement: LineAssigned(const [
            ItemTake(itemId: 'i-linsen', amount: 450),
          ]),
        ),
        textLine(
          'l2',
          '100 g Hack',
          origin: CookLineOrigin.added,
          amount: 150,
          unit: TemplateIngredientUnit.gram,
          settlement: LineAssigned(const [
            ItemTake(itemId: 'i-hack', amount: 150),
          ]),
        ),
        textLine(
          'l3',
          '80 g Käse',
          origin: CookLineOrigin.added,
          amount: 80,
          unit: TemplateIngredientUnit.gram,
          settlement: LineAssigned(const [
            ItemTake(itemId: 'i-kaese', amount: 80),
          ]),
        ),
      ],
    );

    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 6,
        foods: const [
          Food('i-linsen', 'Linsen', kcal: 800),
          Food('i-hack', 'Hack', kcal: 300),
          Food('i-kaese', 'Käse', kcal: 200),
        ],
      ),
    ]);

    final kept = keptLines((await h.own('linsensuppe'))!);
    expect(kept[0].amount, 450, reason: 'the recipe line, for 6 portions');
    expect(kept[0].unit, 'gram');
    expect(kept[1].amount, 150, reason: 'the added line as set, not 225');
    expect(kept[1].unit, 'gram');
    expect(
      kept[2].amount,
      isNull,
      reason: 'an added line as written is unchanged, not scaled to 120',
    );
    expect(kept[2].unit, isNull);
  });

  group('LK2: "Anders teilen" keeps the rest of the record', () {
    test('LK2: steps, base portions and the planned number stay', () async {
      final h = await LastCookHarness.open();
      final run = recipeRun(portions: 6);
      await h.record(run, [
        cookedMeal(
          mealIdOf(run, 'p'),
          portions: 6,
          foods: const [Food('i-1', 'X', kcal: 1200)],
        ),
      ]);

      await h.service.changePortions(mealId: mealIdOf(run, 'p'), portions: 5);
      await h.settle();

      final last = (await h.own('linsensuppe'))!;
      expect(last.meals.single.portions, 5);
      expect(last.steps, ['one', 'two', 'three']);
      expect(last.basePortions, 4);
      expect(last.runPortions, 6);
    });

    test('LK2: free cooking keeps its base portions as cooked', () async {
      final h = await LastCookHarness.open();
      final run = freeRun(toCookbook: true);
      final recipeId = 'cookbook-${run.cookingId}';
      await h.record(run, [
        cookedMeal(
          mealIdOf(run, 'p'),
          portions: 3,
          foods: const [Food('i-1', 'X', kcal: 600)],
        ),
      ], recipeId: recipeId);

      await h.service.changePortions(mealId: mealIdOf(run, 'p'), portions: 2);
      await h.settle();

      final last = (await h.own(recipeId))!;
      expect(last.meals.single.portions, 2);
      expect(last.basePortions, 3, reason: 'the recipe was saved for 3');
      expect(last.steps, isEmpty);
    });
  });
}
