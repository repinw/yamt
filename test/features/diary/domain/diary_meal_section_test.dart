import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

void main() {
  group('DiaryMealSection macro totals', () {
    test('computes totalProtein, totalCarbs, and totalFat from entries', () {
      final section = DiaryMealSection(
        mealType: MealType.lunch,
        totalKcal: 650,
        plannedEntries: const [],
        countsPlans: false,
        entries: [
          const DiaryMealEntry(
            id: 'chicken',
            mealType: MealType.lunch,
            name: 'Chicken Breast',
            totalKcal: 250,
            totalProtein: 45.5,
            totalCarbs: 0,
            totalFat: 5.2,
          ),
          const DiaryMealEntry(
            id: 'rice',
            mealType: MealType.lunch,
            name: 'White Rice',
            totalKcal: 400,
            totalProtein: 8.2,
            totalCarbs: 85.3,
            totalFat: 1.5,
          ),
        ],
      );

      expect(section.totalProtein, closeTo(53.7, 0.001));
      expect(section.totalCarbs, closeTo(85.3, 0.001));
      expect(section.totalFat, closeTo(6.7, 0.001));
    });

    test('returns 0 when section has no entries', () {
      final section = DiaryMealSection(
        mealType: MealType.dinner,
        totalKcal: 0,
        entries: [],
        plannedEntries: const [],
        countsPlans: false,
      );

      expect(section.totalProtein, 0);
      expect(section.totalCarbs, 0);
      expect(section.totalFat, 0);
    });
  });

  group('DiaryMealSection heading total', () {
    DiaryMealEntry food(String id, double kcal, {bool pending = false}) =>
        DiaryMealEntry(
          id: id,
          mealType: MealType.lunch,
          name: id,
          totalKcal: kcal,
          totalProtein: 0,
          totalCarbs: 0,
          totalFat: 0,
          nutritionPending: pending,
        );
    DiaryMealSection section({required bool countsPlans}) => DiaryMealSection(
      mealType: MealType.lunch,
      totalKcal: countsPlans ? 650 : 400,
      entries: [food('rice', 400)],
      plannedEntries: [food('plan', 250), food('reminder', 0, pending: true)],
      countsPlans: countsPlans,
    );

    test('today adds the plans only when the head counts them', () {
      final today = section(countsPlans: false);

      expect(today.headingTotal(withOpenPlans: false), (kcal: 400, rows: 1));
      expect(today.headingTotal(withOpenPlans: true), (kcal: 650, rows: 2));
    });

    test('a planned day counts its plans once, reminders not as rows', () {
      final planned = section(countsPlans: true);

      expect(planned.headingTotal(withOpenPlans: false), (kcal: 650, rows: 2));
      expect(planned.headingTotal(withOpenPlans: true), (kcal: 650, rows: 2));
    });
  });

  group('DiaryMealSection bar numbers', () {
    DiaryMealEntry food(
      String id,
      double kcal, {
      double protein = 0,
      double carbs = 0,
      double fat = 0,
      bool pending = false,
    }) => DiaryMealEntry(
      id: id,
      mealType: MealType.lunch,
      name: id,
      totalKcal: kcal,
      totalProtein: protein,
      totalCarbs: carbs,
      totalFat: fat,
      nutritionPending: pending,
    );
    DiaryMealSection section({required bool countsPlans}) => DiaryMealSection(
      mealType: MealType.lunch,
      totalKcal: 0,
      entries: [food('rice', 400, protein: 8, carbs: 85, fat: 1)],
      plannedEntries: [
        food('plan', 250, protein: 30, carbs: 2, fat: 10),
        food('reminder', 0, protein: 99, carbs: 99, fat: 99, pending: true),
      ],
      countsPlans: countsPlans,
    );

    test(
      'a day of today keeps the plans out until "Nach Plan" counts them',
      () {
        final today = section(countsPlans: false);

        expect(today.barKcal(withOpenPlans: false), (eaten: 400, planned: 0));
        expect(today.barKcal(withOpenPlans: true), (eaten: 400, planned: 250));
      },
    );

    test('a planned day shows its plans in the planned part, never eaten', () {
      final planned = section(countsPlans: true);

      expect(planned.barKcal(withOpenPlans: false), (eaten: 400, planned: 250));
      expect(planned.barKcal(withOpenPlans: true), (eaten: 400, planned: 250));
    });

    test('the heading macros follow the plans that count, as the total', () {
      final today = section(countsPlans: false);

      expect(today.headingMacros(withOpenPlans: false), (
        protein: 8,
        carbs: 85,
        fat: 1,
      ));
      expect(today.headingMacros(withOpenPlans: true), (
        protein: 38,
        carbs: 87,
        fat: 11,
      ));
      expect(section(countsPlans: true).headingMacros(withOpenPlans: false), (
        protein: 38,
        carbs: 87,
        fat: 11,
      ));
    });

    test('a reminder without kcal never counts in bar or macros', () {
      final only = DiaryMealSection(
        mealType: MealType.lunch,
        totalKcal: 0,
        entries: const [],
        plannedEntries: [food('reminder', 0, protein: 5, pending: true)],
        countsPlans: true,
      );

      expect(only.barKcal(withOpenPlans: true), (eaten: 0, planned: 0));
      expect(only.headingMacros(withOpenPlans: true), (
        protein: 0,
        carbs: 0,
        fat: 0,
      ));
    });
  });

  group('DiaryMealSection.isEmpty', () {
    const entry = DiaryMealEntry(
      id: 'e1',
      mealType: MealType.lunch,
      name: 'Nudeln',
      totalKcal: 300,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
    );
    DiaryMealSection section({
      List<DiaryMealEntry> entries = const [],
      List<DiaryMealEntry> planned = const [],
    }) => DiaryMealSection(
      mealType: MealType.lunch,
      totalKcal: 0,
      entries: entries,
      plannedEntries: planned,
      countsPlans: false,
    );

    test('is true with nothing eaten and nothing planned', () {
      expect(section().isEmpty, isTrue);
    });

    test('is false with one eaten entry', () {
      expect(section(entries: [entry]).isEmpty, isFalse);
    });

    test('is false with only a planned entry', () {
      expect(section(planned: [entry]).isEmpty, isFalse);
    });
  });
}
