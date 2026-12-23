// LK2: values per portion, for one meal, several meals and free cooking.
import 'package:flutter_test/flutter_test.dart';

import 'last_cook_harness.dart';

/// A food whose every nutrient is a fixed share of its kcal, so that one
/// check covers every nutrient ("the same division holds for every one").
Food _food(String id, double kcal) => Food(
  id,
  'Food $id',
  kcal: kcal,
  protein: kcal / 10,
  carbs: kcal / 5,
  fat: kcal / 20,
  saturatedFat: kcal / 40,
  sugar: kcal / 50,
  fiber: kcal / 100,
  salt: kcal / 1000,
);

void _expectPerPortion(Map<String, double?> values, double kcal) {
  expect(values['kcal'], closeTo(kcal, 0.001), reason: 'kcal');
  expect(values['protein'], closeTo(kcal / 10, 0.001), reason: 'protein');
  expect(values['carbs'], closeTo(kcal / 5, 0.001), reason: 'carbs');
  expect(values['fat'], closeTo(kcal / 20, 0.001), reason: 'fat');
  expect(
    values['saturatedFat'],
    closeTo(kcal / 40, 0.001),
    reason: 'saturated fat',
  );
  expect(values['sugar'], closeTo(kcal / 50, 0.001), reason: 'sugar');
  expect(values['fiber'], closeTo(kcal / 100, 0.001), reason: 'fiber');
  expect(values['salt'], closeTo(kcal / 1000, 0.001), reason: 'salt');
}

void main() {
  test('LK2: one meal, 4 portions, 2800 kcal: 700 per portion', () async {
    final h = await LastCookHarness.open();
    final run = recipeRun();

    await h.record(run, [
      cookedMeal(mealIdOf(run, 'p'), portions: 4, foods: [_food('a', 2800)]),
    ]);

    _expectPerPortion(perPortion((await h.own('linsensuppe'))!), 700);
  });

  test('LK2: "Anders teilen" into 5 before anything was eaten: 560', () async {
    final h = await LastCookHarness.open();
    final run = recipeRun();
    final id = mealIdOf(run, 'p');
    await h.record(run, [
      cookedMeal(id, portions: 4, foods: [_food('a', 2800)]),
    ]);

    await h.service.changePortions(mealId: id, portions: 5);
    await h.settle();

    _expectPerPortion(perPortion((await h.own('linsensuppe'))!), 560);
  });

  test('LK2: cooked for 4, Nudeln (4 portions) and Soße (4 portions) in two '
      'pots: 700 (sum / 4)', () async {
    final h = await LastCookHarness.open();
    final run = recipeRun();

    await h.record(run, [
      cookedMeal(mealIdOf(run, 'a'), portions: 4, foods: [_food('a', 1800)]),
      cookedMeal(mealIdOf(run, 'b'), portions: 4, foods: [_food('b', 1000)]),
    ]);

    _expectPerPortion(perPortion((await h.own('linsensuppe'))!), 700);
  });

  test(
    'LK2: cooked for 8, Chili in two pots of 4 portions: 700 (sum / 8)',
    () async {
      final h = await LastCookHarness.open();
      final run = recipeRun(portions: 8);

      await h.record(run, [
        cookedMeal(mealIdOf(run, 'a'), portions: 4, foods: [_food('a', 2800)]),
        cookedMeal(mealIdOf(run, 'b'), portions: 4, foods: [_food('b', 2800)]),
      ]);

      _expectPerPortion(perPortion((await h.own('linsensuppe'))!), 700);
    },
  );

  test('LK2: several meals, then "Anders teilen" on one: no change', () async {
    final h = await LastCookHarness.open();
    final run = recipeRun();
    await h.record(run, [
      cookedMeal(mealIdOf(run, 'a'), portions: 4, foods: [_food('a', 1800)]),
      cookedMeal(mealIdOf(run, 'b'), portions: 4, foods: [_food('b', 1000)]),
    ]);

    await h.service.changePortions(mealId: mealIdOf(run, 'a'), portions: 2);
    await h.settle();

    final last = (await h.own('linsensuppe'))!;
    _expectPerPortion(perPortion(last), 700);
    expect(last.meals.map((meal) => meal.portions), [
      4,
      4,
    ], reason: 'the meals of a cooking with several meals stay as cooked');
  });

  test('LK2: a meal that is not of the last cooking changes nothing', () async {
    final h = await LastCookHarness.open();
    final run = recipeRun();
    await h.record(run, [
      cookedMeal(mealIdOf(run, 'p'), portions: 4, foods: [_food('a', 2800)]),
    ]);

    await h.service.changePortions(mealId: 'other-cooking-p', portions: 9);
    await h.settle();

    _expectPerPortion(perPortion((await h.own('linsensuppe'))!), 700);
    expect(await h.documentCount(), 1);
  });

  test('LK2: "Frei kochen" with "Ins Kochbuch", one meal of 3 portions, '
      '1500 kcal: 500', () async {
    final h = await LastCookHarness.open();
    final run = freeRun(toCookbook: true);
    final recipeId = 'cookbook-${run.cookingId}';

    await h.record(run, [
      cookedMeal(mealIdOf(run, 'p'), portions: 3, foods: [_food('a', 1500)]),
    ], recipeId: recipeId);

    _expectPerPortion(perPortion((await h.own(recipeId))!), 500);
  });

  test('LK2: "Frei kochen" with "Ins Kochbuch", two meals of 2 portions, '
      '2000 kcal: 500 (sum / 4)', () async {
    final h = await LastCookHarness.open();
    final run = freeRun(toCookbook: true);
    final recipeId = 'cookbook-${run.cookingId}';

    await h.record(run, [
      cookedMeal(mealIdOf(run, 'a'), portions: 2, foods: [_food('a', 1200)]),
      cookedMeal(mealIdOf(run, 'b'), portions: 2, foods: [_food('b', 800)]),
    ], recipeId: recipeId);

    _expectPerPortion(perPortion((await h.own(recipeId))!), 500);
  });

  test('LK2: cooked for 4, one meal kept as 12 pieces, 2400 kcal: 600 '
      '(sum / 4)', () async {
    final h = await LastCookHarness.open();
    final run = recipeRun();

    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 12,
        inPieces: true,
        foods: [_food('a', 2400)],
      ),
    ]);

    _expectPerPortion(perPortion((await h.own('linsensuppe'))!), 600);
  });
}
