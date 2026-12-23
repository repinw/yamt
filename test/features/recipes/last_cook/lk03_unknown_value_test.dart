// LK3: an unknown value stays empty, never 0.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'last_cook_harness.dart';

Future<Map<String, double?>> _cook(List<Food> foods) async {
  final h = await LastCookHarness.open();
  final run = recipeRun();
  await h.record(run, [
    cookedMeal(mealIdOf(run, 'p'), portions: 4, foods: foods),
  ]);
  return perPortion((await h.own('linsensuppe'))!);
}

void main() {
  test('LK3: every food gives its fat: the sum per portion', () async {
    final values = await _cook([
      const Food('a', 'A', kcal: 100, fat: 8),
      const Food('b', 'B', kcal: 100, fat: 4),
    ]);

    expect(values['fat'], 3, reason: '(8 + 4) / 4');
  });

  test('LK3: one food gives 0 g fat, the others give none: 0 (a given 0 '
      'stays 0)', () async {
    final values = await _cook([
      const Food('a', 'A', kcal: 100, fat: 0),
      const Food('b', 'B', kcal: 100),
      const Food('c', 'C', kcal: 100),
    ]);

    expect(values['fat'], 0);
  });

  test('LK3: no food gives a fat value: empty, not 0', () async {
    final values = await _cook([
      const Food('a', 'A', kcal: 100),
      const Food('b', 'B', kcal: 100),
    ]);

    expect(values['fat'], isNull);
    expect(values['kcal'], 50, reason: 'the known values still count');
  });

  test('LK3: the other nutrients follow the same rule', () async {
    final values = await _cook([
      const Food('a', 'A', kcal: 100, salt: 2),
      const Food('b', 'B', kcal: 100),
    ]);

    expect(values['salt'], 0.5, reason: 'one food gives salt, the sum counts');
    expect(values['sugar'], isNull);
    expect(values['fiber'], isNull);
    expect(values['saturatedFat'], isNull);
  });

  test(
    'LK3: an unknown value stays unknown through storing and reading',
    () async {
      final h = await LastCookHarness.open();
      final run = recipeRun();
      await h.record(run, [
        cookedMeal(
          mealIdOf(run, 'p'),
          portions: 4,
          foods: [const Food('a', 'A', kcal: 100)],
        ),
      ]);

      final last = (await h.all()).single;

      expect(perPortion(last)['fat'], isNull);
      expect(jsonEncode(last.toJson()), isNot(contains('"fat":0')));
    },
  );
}
