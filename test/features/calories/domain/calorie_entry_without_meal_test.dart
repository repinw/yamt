// The data state behind the diary section "Geplant" (diary GP3, GP4, GP17):
// a plan without a meal.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_edits.dart';

final _at = DateTime(2026, 12, 23, 19);

CalorieEntry _entry() => CalorieEntry.create(
  id: 'plan',
  userId: 'user-1',
  name: 'Curry-Pfanne',
  mealType: MealType.dinner,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 621,
  per100Protein: 39,
  per100Carbs: 48,
  per100Fat: 29,
  loggedAt: _at,
  createdAt: _at,
  updatedAt: _at,
);

void main() {
  test('GP4: an entry has a meal unless it says otherwise', () {
    expect(_entry().isWithoutMeal, isFalse);
    expect(_entry().toJson(), isNot(contains('without_meal')));
    expect(CalorieEntry.fromJson(_entry().toJson()).isWithoutMeal, isFalse);
  });

  test('GP17: a plan without a meal keeps a meal that old versions can '
      'read', () {
    final json = _entry().copyWith(withoutMeal: true).toJson();

    expect(json['without_meal'], isTrue);
    expect(json['meal_type'], 'dinner');
    expect(CalorieEntry.fromJson(json).isWithoutMeal, isTrue);
  });

  test('GP3: changing the day or amount keeps the plan without a meal', () {
    final changed = _entry()
        .copyWith(withoutMeal: true)
        .copyWith(loggedAt: DateTime(2026, 12, 24, 19), consumedAmount: 50)
        .recalculateTotals(updatedAt: _at);

    expect(changed.isWithoutMeal, isTrue);
  });

  test('GP6: a plan that gets a meal is no longer without one, also when '
      'the meal is the stored one', () {
    final plan = _entry().copyWith(withoutMeal: true);

    for (final mealType in MealType.values) {
      final assigned = plan.copyWith(mealType: mealType);
      expect(assigned.isWithoutMeal, isFalse);
      expect(assigned.mealType, mealType);
      expect(assigned.toJson(), isNot(contains('without_meal')));
    }
  });

  test('GP3: planning an eaten entry again gives a plan without a meal', () {
    final plan = planCalorieEntryAgain(
      _entry(),
      id: 'again',
      day: DateTime(2026, 12, 25),
      now: _at,
    );

    expect(plan.isWithoutMeal, isTrue);
    expect(plan.loggedAt, DateTime(2026, 12, 25, 19));
  });

  test('GP8: eating something again always gives a meal', () {
    final again = repeatCalorieEntry(
      _entry().copyWith(withoutMeal: true),
      id: 'again',
      now: DateTime(2026, 12, 24, 8),
    );

    expect(again.isWithoutMeal, isFalse);
    expect(again.mealType, MealType.breakfast);
  });
}
