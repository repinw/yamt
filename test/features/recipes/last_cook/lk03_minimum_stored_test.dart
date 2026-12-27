// LK3 (changed 2026-12-26): a nutrient that some foods of the cooking give
// and others do not is kept as a minimum. The mark is part of the stored last
// cooking ("at_least"), survives saving and reading, and a record without it
// stays readable and exact.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import 'last_cook_harness.dart';

void main() {
  Future<RecipeLastCook> cooked(List<Food> foods) async {
    final h = await LastCookHarness.open();
    final run = recipeRun();
    await h.record(run, [
      cookedMeal(mealIdOf(run, 'p'), portions: 4, foods: foods),
    ]);
    return (await h.own('linsensuppe'))!;
  }

  test('LK3: Linsen give 6 g fibre, Zwiebel gives none: the record keeps '
      'the fibre as a minimum', () async {
    final last = await cooked([
      const Food('a', 'Linsen', kcal: 100, fiber: 6),
      const Food('b', 'Zwiebel', kcal: 100),
    ]);

    expect(last.atLeast, {Nutrient.fiber});
    expect(last.perPortion.fiber, 1.5, reason: '6 g / 4 portions');
  });

  test('LK3: every food gives its fibre: no minimum', () async {
    final last = await cooked([
      const Food('a', 'Linsen', kcal: 100, fiber: 6),
      const Food('b', 'Karotten', kcal: 100, fiber: 2),
    ]);

    expect(last.atLeast ?? const <Nutrient>{}, isEmpty);
    expect(last.perPortion.fiber, 2, reason: '8 g / 4 portions');
  });

  test('LK3: no food gives its fibre: empty, and no minimum', () async {
    final last = await cooked([
      const Food('a', 'Linsen', kcal: 100),
      const Food('b', 'Zwiebel', kcal: 100),
    ]);

    expect(last.perPortion.fiber, isNull);
    expect(last.atLeast ?? const <Nutrient>{}, isEmpty);
  });

  test(
    'LK3: the mark is stored as "at_least" and reads back the same',
    () async {
      final last = await cooked([
        const Food('a', 'Linsen', kcal: 100, fiber: 6),
        const Food('b', 'Zwiebel', kcal: 100),
      ]);

      final stored = last.toJson();
      expect(stored.containsKey('at_least'), isTrue);
      final again = RecipeLastCook.fromJson(stored);
      expect(again.atLeast, {Nutrient.fiber});
      expect(again.perPortion.fiber, last.perPortion.fiber);
    },
  );

  test('LK3: a record stored without "at_least" stays readable and '
      'exact', () async {
    final last = await cooked([
      const Food('a', 'Linsen', kcal: 100, fiber: 6),
      const Food('b', 'Karotten', kcal: 100, fiber: 2),
    ]);

    final stored = {...last.toJson()}..remove('at_least');
    final read = RecipeLastCook.fromJson(stored);

    expect(read.atLeast ?? const <Nutrient>{}, isEmpty);
    expect(read.perPortion.fiber, 2);
  });
}
