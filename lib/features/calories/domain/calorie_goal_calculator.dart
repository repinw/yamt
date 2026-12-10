import 'package:yamt/features/calories/domain/calorie_budget_calculator.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/training_week_goals.dart';

/// The minimum calorie goal kcal.
const double minimumCalorieGoalKcal = minimumDailyCalorieBudgetKcal;
const _kcalPerKilogram = 7700.0;
const _daysPerWeek = 7.0;

/// Defines calorie goal calculation result.
class CalorieGoalCalculationResult {
  /// The calorie goal calculation result.
  const new({
    required this.bmrKcal,
    required this.tdeeKcal,
    required this.dailyAdjustmentKcal,
    required this.finalGoalKcal,
    required this.wasClampedToMinimum,
  });

  /// The bmr kcal.
  final double bmrKcal;

  /// The tdee kcal.
  final double tdeeKcal;

  /// The daily adjustment kcal.
  final double dailyAdjustmentKcal;

  /// The final goal kcal.
  final double finalGoalKcal;

  /// Whether clamped to minimum.
  final bool wasClampedToMinimum;
}

/// Defines calorie goal calculator.
abstract final class CalorieGoalCalculator {
  /// Calculate.
  static CalorieGoalCalculationResult calculate(
    CalorieCalculatorProfile profile,
  ) {
    final bmrKcal = _calculateBmr(profile);
    // The activity level covers everyday life only; the planned training
    // sessions come on top.
    final tdeeKcal =
        bmrKcal * profile.activityLevel +
        trainingKcalPerDay(
          trainingDays: profile.trainingWeekdays.length,
          sessionKcal: profile.trainingDayKcalOffset,
        );
    final goalSpeedKgPerWeek = profile.goalMode == CalorieGoalMode.maintain
        ? 0.0
        : profile.goalSpeedKgPerWeek;
    final dailyAdjustmentKcal =
        (goalSpeedKgPerWeek * _kcalPerKilogram) / _daysPerWeek;
    final adjustedGoalKcal = switch (profile.goalMode) {
      CalorieGoalMode.lose => tdeeKcal - dailyAdjustmentKcal,
      CalorieGoalMode.maintain => tdeeKcal,
      CalorieGoalMode.gain => tdeeKcal + dailyAdjustmentKcal,
    };
    final wasClampedToMinimum =
        profile.goalMode == CalorieGoalMode.lose &&
        adjustedGoalKcal < minimumCalorieGoalKcal;

    return CalorieGoalCalculationResult(
      bmrKcal: bmrKcal,
      tdeeKcal: tdeeKcal,
      dailyAdjustmentKcal: dailyAdjustmentKcal,
      finalGoalKcal: wasClampedToMinimum
          ? minimumCalorieGoalKcal
          : adjustedGoalKcal,
      wasClampedToMinimum: wasClampedToMinimum,
    );
  }

  static double _calculateBmr(CalorieCalculatorProfile profile) {
    final base =
        (10 * profile.weightKg) +
        (6.25 * profile.heightCm) -
        (5 * profile.ageYears);
    return switch (profile.sex) {
      CalorieCalculatorSex.male => base + 5,
      CalorieCalculatorSex.female => base - 161,
    };
  }
}
