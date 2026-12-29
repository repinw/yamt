import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_mappers.dart';
import 'package:yamt/features/diary/domain/diary_macro_targets.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

void main() {
  group('buildDiaryDashboardMealSections', () {
    test('maps calorie entries into ordered meal sections and sums kcal', () {
      final selectedDay = DateTime(2026, 4, 27, 18);
      final normalizedDay = normalizeLocalDay(selectedDay);

      final entries = <CalorieEntry>[
        _entry(
          id: 'breakfast',
          day: normalizedDay,
          mealType: MealType.breakfast,
          name: 'Oats',
          totalKcal: 320,
          totalProtein: 18,
          totalCarbs: 44,
          totalFat: 8,
          imageUrl: 'https://example.com/oats.png',
          imageAssetId: 'asset-oats',
          consumedAmount: 150,
          consumedUnit: ConsumedUnit.milliliters,
          bundleConsumedPortions: 1,
          bundleTotalPortions: 2,
        ),
        _entry(
          id: 'lunch-1',
          day: normalizedDay,
          mealType: MealType.lunch,
          name: 'Rice',
          totalKcal: 420,
          totalProtein: 8,
          totalCarbs: 90,
          totalFat: 2,
        ),
        _entry(
          id: 'lunch-2',
          day: normalizedDay,
          mealType: MealType.lunch,
          name: 'Chicken',
          totalKcal: 260,
          totalProtein: 50,
          totalFat: 6,
        ),
      ];

      final sections = buildDiaryDashboardMealSections(
        entries,
        plannedEntries: const [],
        countsPlans: false,
      );

      expect(
        sections.map((section) => section.mealType),
        MealType.sectionOrder,
      );
      expect(sections[0].totalKcal, 320);
      expect(sections[0].entries.single.id, 'breakfast');
      expect(sections[0].entries.single.name, 'Oats');
      expect(sections[0].entries.single.totalProtein, 18);
      expect(sections[0].entries.single.totalCarbs, 44);
      expect(sections[0].entries.single.totalFat, 8);
      expect(
        sections[0].entries.single.imageUrl,
        'https://example.com/oats.png',
      );
      expect(sections[0].entries.single.imageAssetId, 'asset-oats');
      expect(sections[0].entries.single.consumedAmount, 150);
      expect(sections[0].entries.single.consumedUnit, ConsumedUnit.milliliters);
      expect(sections[0].entries.single.bundleConsumedPortions, 1);
      expect(sections[0].entries.single.bundleTotalPortions, 2);

      expect(sections[1].totalKcal, 680);
      expect(sections[1].entries.map((entry) => entry.id), [
        'lunch-1',
        'lunch-2',
      ]);

      expect(sections[2].entries, isEmpty);
      expect(sections[2].totalKcal, 0);

      expect(sections[3].entries, isEmpty);
      expect(sections[3].totalKcal, 0);

      expect(
        () => (sections[0].entries as dynamic).add(sections[0].entries.first),
        throwsUnsupportedError,
      );
    });

    test('a quick entry shows its totals without an amount', () {
      final loggedAt = DateTime(2026, 4, 27, 12);
      final quick = buildQuickCalorieEntry(
        id: 'quick',
        userId: 'user-1',
        name: 'Kantine',
        mealType: MealType.lunch,
        loggedAt: loggedAt,
        now: loggedAt,
        kcal: 650,
        protein: 30,
      );

      final sections = buildDiaryDashboardMealSections(
        [quick],
        plannedEntries: const [],
        countsPlans: false,
      );
      final entry = sections[1].entries.single;

      expect(entry.totalKcal, 650);
      expect(entry.totalProtein, 30);
      expect(entry.consumedAmount, isNull);
      expect(entry.consumedUnit, isNull);
      expect(sections[1].totalKcal, 650);
    });

    test('an entry with the AI estimate of a recipe says so', () {
      final day = DateTime(2026, 4, 28);
      final estimated = _entry(
        id: 'estimated',
        day: day,
        mealType: MealType.dinner,
        name: 'Bauerntopf',
        totalKcal: 450,
      ).copyWith(nutritionEstimated: true);
      final counted = _entry(
        id: 'counted',
        day: day,
        mealType: MealType.dinner,
        name: 'Bauerntopf',
        totalKcal: 500,
      );

      final dinner = buildDiaryDashboardMealSections(
        [estimated, counted],
        plannedEntries: [estimated],
        countsPlans: false,
      ).firstWhere((section) => section.mealType == MealType.dinner);

      expect(dinner.entries.map((entry) => entry.nutritionEstimated), [
        true,
        false,
      ]);
      expect(dinner.plannedEntries.single.nutritionEstimated, isTrue);
    });

    test('keeps plans apart from entries and counts them in the meal', () {
      final day = DateTime(2026, 4, 28);
      final eaten = _entry(
        id: 'oats',
        day: day,
        mealType: MealType.breakfast,
        name: 'Oats',
        totalKcal: 300,
      );
      final plan = _entry(
        id: 'plan-oats',
        day: day,
        mealType: MealType.breakfast,
        name: 'Oats',
        totalKcal: 300,
      );

      DiaryMealSection breakfast({required bool countsPlans}) =>
          buildDiaryDashboardMealSections(
            [eaten],
            plannedEntries: [plan],
            countsPlans: countsPlans,
          ).first;

      final counted = breakfast(countsPlans: true);
      expect(counted.entries.map((entry) => entry.id), ['oats']);
      expect(counted.plannedEntries.map((entry) => entry.id), ['plan-oats']);
      expect(counted.entryGroups.single.entries.single.id, 'oats');
      expect(counted.totalKcal, 600);
      expect(breakfast(countsPlans: false).totalKcal, 300);
    });
  });

  test('GP13: a plan without a meal is in no meal and in no meal total', () {
    final day = DateTime(2026, 4, 28);
    final open = _entry(
      id: 'open',
      day: day,
      mealType: MealType.lunch,
      name: 'Rice',
      totalKcal: 420,
    ).copyWith(withoutMeal: true);

    final sections = buildDiaryDashboardMealSections(
      const [],
      plannedEntries: [open],
      countsPlans: true,
    );

    for (final section in sections) {
      expect(section.plannedEntries, isEmpty);
      expect(section.totalKcal, 0);
    }
  });

  test('addDiaryPlansToDay adds the plans to the day total', () {
    final day = DateTime(2026, 4, 28);
    final plan = _entry(
      id: 'plan',
      day: day,
      mealType: MealType.lunch,
      name: 'Rice',
      totalKcal: 420,
    );

    final withPlans = addDiaryPlansToDay(
      CalorieWeekDayOverview(
        date: day,
        totalKcal: 100,
        goalKcal: 2000,
        entryCount: 1,
      ),
      [plan],
    );

    expect(withPlans.totalKcal, 520);
    expect(withPlans.entryCount, 2);
    expect(withPlans.goalKcal, 2000);
  });

  group('buildDiaryDashboardNutritionBars', () {
    test('sums macros from entries and derives macro targets from goal', () {
      final selectedDay = DateTime(2026, 4, 27, 18);
      final normalizedDay = normalizeLocalDay(selectedDay);

      final entries = <CalorieEntry>[
        _entry(
          id: 'breakfast',
          day: normalizedDay,
          mealType: MealType.breakfast,
          name: 'Breakfast',
          totalKcal: 348,
          totalCarbs: 36,
          totalProtein: 24,
          totalFat: 12,
        ),
        _entry(
          id: 'lunch',
          day: normalizedDay,
          mealType: MealType.lunch,
          name: 'Lunch',
          totalKcal: 321,
          totalCarbs: 18,
          totalProtein: 42,
          totalFat: 9,
        ),
      ];

      final data = buildDiaryDashboardNutritionBars(entries, 2400);

      expect(data.carbs, 54);
      expect(data.protein, 66);
      expect(data.fat, 21);
      expect(data.goals.carbs, 270);
      expect(data.goals.protein, 150);
      expect(data.goals.fat, 80);
    });

    test('clamps negative calorie goals to zero macro targets', () {
      final data = buildDiaryDashboardNutritionBars(const [], -838);

      expect(data.goals.carbs, 0);
      expect(data.goals.protein, 0);
      expect(data.goals.fat, 0);
    });

    test('uses custom macro targets when provided', () {
      const customTargets = DiaryMacroTargets(
        carbs: 200,
        protein: 180,
        fat: 60,
      );

      final data = buildDiaryDashboardNutritionBars(
        const [],
        2400,
        macroTargets: customTargets,
      );

      expect(data.goals, customTargets);
    });
  });
}

CalorieEntry _entry({
  required String id,
  required DateTime day,
  required MealType mealType,
  required String name,
  required double totalKcal,
  double totalProtein = 0,
  double totalCarbs = 0,
  double totalFat = 0,
  String? imageUrl,
  String? imageAssetId,
  double consumedAmount = 100,
  ConsumedUnit consumedUnit = ConsumedUnit.grams,
  int? bundleConsumedPortions,
  int? bundleTotalPortions,
}) {
  final loggedAt = day.add(const Duration(hours: 8));
  return CalorieEntry(
    isQuickEntry: false,
    id: id,
    userId: 'user-1',
    name: name,
    mealType: mealType,
    consumedAmount: consumedAmount,
    consumedUnit: consumedUnit,
    per100Kcal: totalKcal,
    per100Protein: totalProtein,
    per100Carbs: totalCarbs,
    per100Fat: totalFat,
    totalKcal: totalKcal,
    totalProtein: totalProtein,
    totalCarbs: totalCarbs,
    totalFat: totalFat,
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
    imageUrl: imageUrl,
    imageAssetId: imageAssetId,
    bundleConsumedPortions: bundleConsumedPortions,
    bundleTotalPortions: bundleTotalPortions,
  );
}
