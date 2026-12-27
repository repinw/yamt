// RP12 (and RP8, RP11 for such cookings): how many portions a cooking of
// several meals, or a meal in pieces, counts as left. The count is seen
// through the public rule: of six plans, as many are linked as the cooking
// counts as left. Today is Wednesday 2026-12-23.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import 'recipe_plan_fixtures.dart';

List<CalorieEntry> _sixPlans() => [
  for (var i = 0; i < 6; i++) planOf('plan$i', dec(24 + i)),
];

// Nudeln and Soße, cooked for 4, 2.800 kcal.
RecipeLastCook _pasta() => cookOf(
  cookedAt: dec(22, 18),
  meals: const [('nudeln', 4, false), ('sosse', 4, false)],
  kcal: 2800,
);

PreparedMeal _nudeln({num left = 4, double kcal = 1400}) =>
    mealOf('nudeln', left: left, kcal: kcal);

PreparedMeal _sosse({num left = 4, double kcal = 1400}) =>
    mealOf('sosse', left: left, kcal: kcal);

// Frikadellen, 12 pieces, cooked for 4, 2.400 kcal.
RecipeLastCook _balls() => cookOf(
  cookedAt: dec(22, 18),
  meals: const [('frik', 12, true)],
  kcal: 2400,
);

PreparedMeal _frik(num left) =>
    mealOf('frik', portions: 12, left: left, kcal: 2400);

int _linkedOf(RecipeLastCook cook, List<PreparedMeal> meals) =>
    relink(_sixPlans(), cooks: [cook], meals: meals).linked.length;

void main() {
  group('RP12: counts as left', () {
    final rows = <(String, RecipeLastCook, List<PreparedMeal>, int)>[
      ('Nudeln and Soße, all left', _pasta(), [_nudeln(), _sosse()], 4),
      (
        'same, 1.400 of the 2.800 kcal left',
        _pasta(),
        [_nudeln(), _sosse(left: 0)],
        2,
      ),
      (
        'same, only Soße with 1.000 kcal left',
        _pasta(),
        [_nudeln(left: 0, kcal: 1800), _sosse(kcal: 1000)],
        1,
      ),
      ('Frikadellen, 12 pieces left', _balls(), [_frik(12)], 4),
      ('same, 5 pieces left (1.000 kcal)', _balls(), [_frik(5)], 1),
      ('same, 1 piece left (200 kcal), at least 1', _balls(), [_frik(1)], 1),
      ('same, nothing left', _balls(), [_frik(0)], 0),
    ];
    for (final (name, cook, meals, count) in rows) {
      test('$name: $count', () {
        expect(_linkedOf(cook, meals), count);
      });
    }

    test('a cooking of 0 kcal counts by the share of portions', () {
      final cook = cookOf(
        cookedAt: dec(22, 18),
        meals: const [('a', 4, false), ('b', 4, false)],
        kcal: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
      );
      final meals = [
        mealOf('a', left: 2, kcal: 0, protein: 0, carbs: 0, fat: 0),
        mealOf('b', left: 2, kcal: 0, protein: 0, carbs: 0, fat: 0),
      ];

      expect(_linkedOf(cook, meals), 2);
    });

    test('the count rounds down: 7 of 12 pieces of 4 portions is 2', () {
      expect(_linkedOf(_balls(), [_frik(7)]), 2);
    });
  });

  group('RP12: what a linked plan shows', () {
    test('Nudeln and Soße: 700 kcal, 1 Portion', () {
      final result = relink(
        _sixPlans(),
        cooks: [_pasta()],
        meals: [_nudeln(), _sosse()],
      );

      expect(result['plan0'].totalKcal, 700);
      expect(result['plan0'].nutritionEstimated, isFalse);
      expect(result['plan0'].bundleConsumedPortions, 1);
      expect(result['plan0'].recipeCooking!.mealIds, ['nudeln', 'sosse']);
      expect(result['plan0'].recipeCooking!.portions, 4);
      expect(result['plan0'].bundleSourcePreparedMealId, isNull);
    });

    test('Frikadellen in pieces: 600 kcal, 1 Portion', () {
      final result = relink(_sixPlans(), cooks: [_balls()], meals: [_frik(12)]);

      expect(result['plan0'].totalKcal, 600);
      expect(result['plan0'].bundleConsumedPortions, 1);
      expect(result['plan0'].recipeCooking, isNotNull);
    });
  });

  group('RP8: fewer portions than linked plans', () {
    test('the latest fall back when the count of a cooking falls', () {
      final first = relink(
        _sixPlans(),
        cooks: [_pasta()],
        meals: [_nudeln(), _sosse()],
      );
      expect(first.linked, {'plan0', 'plan1', 'plan2', 'plan3'});

      final result = relink(
        first.plans,
        cooks: [_pasta()],
        meals: [_nudeln(), _sosse(left: 0)],
      );

      expect(result.linked, {'plan0', 'plan1'});
      expect(result['plan2'].recipeCooking, isNull);
      expect(result['plan2'].totalKcal, 700);
      expect(result['plan2'].nutritionEstimated, isFalse);
    });

    test('nothing left unlinks them all, the recipe portions are back', () {
      final first = relink(_sixPlans(), cooks: [_balls()], meals: [_frik(12)]);

      final result = relink(first.plans, cooks: [_balls()], meals: [_frik(0)]);

      expect(result.linked, isEmpty);
      expect(result['plan0'].bundleTotalPortions, 4);
    });

    test('a discarded meal of the cooking counts as nothing left', () {
      final first = relink(
        _sixPlans(),
        cooks: [_pasta()],
        meals: [_nudeln(), _sosse()],
      );

      final result = relink(first.plans, cooks: [_pasta()], meals: [_nudeln()]);

      expect(result.linked, {'plan0', 'plan1'});
    });
  });

  test('RP10: a new cooking links the plans the first one left over', () {
    final first = relink(_sixPlans(), cooks: [_balls()], meals: [_frik(5)]);
    expect(first.linked, {'plan0'});
    final again = cookOf(
      cookedAt: dec(23, 8),
      cookingId: 'c2',
      meals: const [('frik2', 4, false)],
      kcal: 1404,
    );

    final result = relink(
      first.plans,
      cooks: [again],
      meals: [_frik(5), mealOf('frik2')],
    );

    expect(result['plan0'].recipeCooking!.cookingId, 'c1');
    expect(result['plan1'].bundleSourcePreparedMealId, 'frik2');
    expect(result.linked.length, 5);
  });
}
