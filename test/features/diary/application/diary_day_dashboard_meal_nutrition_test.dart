import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

import '../support/diary_dashboard_test_support.dart';

final _day = DateTime(2026, 4, 27);

CalorieEntry _entry(
  String id,
  MealType meal,
  double kcal, {
  CalorieNutrientDetails? details,
}) => CalorieEntry.create(
  id: id,
  userId: 'user-1',
  name: id,
  mealType: meal,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: kcal,
  per100Protein: 10,
  per100Carbs: 20,
  per100Fat: 5,
  loggedAt: _day.add(const Duration(hours: 12)),
  createdAt: _day,
  updatedAt: _day,
  nutrientDetails: details,
);

DiaryMealEntry _row(String id, MealType meal, {bool pending = false}) =>
    DiaryMealEntry(
      id: id,
      mealType: meal,
      name: id,
      totalKcal: 0,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
      nutritionPending: pending,
    );

DiaryDayDashboardData _data() => diaryDashboardLoadedStateForTest(
  selectedDay: _day,
  selectedDayEntries: [
    _entry(
      'eaten',
      MealType.lunch,
      200,
      details: const CalorieNutrientDetails(per100Sugar: 1),
    ),
  ],
  plannedEntries: [
    _entry('plan', MealType.lunch, 100),
    _entry('reminder', MealType.lunch, 999),
  ],
  mealSections: [
    DiaryMealSection(
      mealType: MealType.lunch,
      totalKcal: 200,
      entries: [_row('eaten', MealType.lunch)],
      plannedEntries: [
        _row('plan', MealType.lunch),
        _row('reminder', MealType.lunch, pending: true),
      ],
      countsPlans: false,
    ),
  ],
).data!;

void main() {
  group('DiaryDayDashboardData.sectionOf', () {
    test('returns the meal time that the day has', () {
      final section = _data().sectionOf(MealType.lunch);

      expect(section.entries.single.id, 'eaten');
      expect(section.plannedEntries, hasLength(2));
    });

    test('returns an empty meal time for one the day lacks', () {
      final section = _data().sectionOf(MealType.dinner);

      expect(section.mealType, MealType.dinner);
      expect(section.entries, isEmpty);
      expect(section.plannedEntries, isEmpty);
    });
  });

  group('DiaryDayDashboardData.mealNutrition', () {
    test('without plans it counts the eaten entries only', () {
      final nutrition = _data().mealNutrition(MealType.lunch, withPlans: false);

      expect(nutrition.total.kcal, 200);
      expect(nutrition.total.protein, 10);
      expect(nutrition.total.sugar, 1);
      expect(nutrition.incomplete, isEmpty);
    });

    test('with plans it adds them, skips a reminder, and marks a nutrient '
        'that a plan lacks as a minimum', () {
      final nutrition = _data().mealNutrition(MealType.lunch, withPlans: true);

      expect(nutrition.total.kcal, 300, reason: 'the reminder is not added');
      expect(nutrition.total.protein, 20);
      expect(nutrition.total.sugar, 1);
      expect(nutrition.incomplete, isNotEmpty);
    });

    test('a meal time without entries has no values', () {
      final nutrition = _data().mealNutrition(MealType.dinner, withPlans: true);

      expect(nutrition.total.kcal ?? 0, 0);
    });
  });

  group('DiaryMealSection.empty', () {
    test('has the meal time and nothing else', () {
      final section = DiaryMealSection.empty(MealType.snack);

      expect(section.mealType, MealType.snack);
      expect(section.entries, isEmpty);
      expect(section.plannedEntries, isEmpty);
      expect(section.totalKcal, 0);
      expect(section.countsPlans, isFalse);
    });
  });
}
