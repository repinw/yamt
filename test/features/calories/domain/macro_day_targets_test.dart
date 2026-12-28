import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_history.dart';
import 'package:yamt/features/calories/domain/macro_day_targets.dart';
import 'package:yamt/features/calories/domain/macro_goal_settings.dart';

CalorieCalculatorProfile _profile({List<int> trainingWeekdays = const []}) =>
    CalorieCalculatorProfile(
      sex: CalorieCalculatorSex.male,
      weightKg: 80,
      heightCm: 180,
      ageYears: 30,
      activityLevel: 1.55,
      goalMode: CalorieGoalMode.maintain,
      goalSpeedKgPerWeek: 0,
      trainingWeekdays: trainingWeekdays,
    );

CalorieGoalSettings _goal(
  double kcal, {
  DateTime? changedAt,
  List<int> trainingWeekdays = const [],
}) => const CalorieGoalSettings.empty().applyGoalChange(
  changedAt: changedAt ?? DateTime(2026, 2, 1, 8),
  dailyKcalGoal: kcal,
  calculatorProfile: _profile(trainingWeekdays: trainingWeekdays),
);

void main() {
  final today = DateTime(2026, 2, 10);

  group('resolveMacroBaseTargets', () {
    test('without any goal: 2.500 kcal, the carb cap, protein up to 2,0 g/kg '
        'and the rest as fat', () {
      final result = resolveMacroBaseTargets(
        macroSettings: const MacroGoalSettings(),
        goalSettings: null,
        today: today,
      );

      expect(result.baseGoalKcal, 2500);
      expect(result.weightKg, 80);
      expect(result.adjustedWeightKg, isNull);
      expect(result.hasTrainingDays, isFalse);
      expect(result.targets.carbs, closeTo(250, 0.001));
      expect(result.targets.protein, closeTo(160, 0.001));
      expect(result.targets.fat, closeTo(860 / 9, 0.001));
    });

    test('a goal that needs no adjustment gives the recommendations', () {
      final result = resolveMacroBaseTargets(
        macroSettings: const MacroGoalSettings(),
        goalSettings: _goal(2000),
        today: today,
      );

      expect(result.baseGoalKcal, 2000);
      expect(result.weightKg, 80);
      // The 112 kcal above the carb cap go to protein first: 128 + 28 g.
      expect(result.targets.protein, closeTo(156, 0.001));
      expect(result.targets.carbs, closeTo(200, 0.001));
      expect(result.unadjustedFatGrams, closeTo(64, 0.001));
      expect(result.targets.fat, closeTo(64, 0.001));
    });

    test('training weekdays in the profile are reported', () {
      final result = resolveMacroBaseTargets(
        macroSettings: const MacroGoalSettings(),
        goalSettings: _goal(2000, trainingWeekdays: [DateTime.monday]),
        today: today,
      );

      expect(result.hasTrainingDays, isTrue);
    });

    test(
      'a day before the first goal counts with the goal that comes next',
      () {
        final result = resolveMacroBaseTargets(
          macroSettings: const MacroGoalSettings(),
          goalSettings: _goal(1800, changedAt: DateTime(2026, 2, 20, 8)),
          today: today,
        );

        expect(result.baseGoalKcal, 1800);
      },
    );

    test('the chosen fat multiplier moves the unadjusted fat', () {
      final result = resolveMacroBaseTargets(
        macroSettings: const MacroGoalSettings(customFatMultiplier: 1),
        goalSettings: _goal(2800),
        today: today,
      );

      expect(result.unadjustedFatGrams, closeTo(80, 0.001));
      // The carb cap sends the excess to protein first, then to fat.
      expect(result.targets.fat, greaterThanOrEqualTo(80));
    });
  });
}
