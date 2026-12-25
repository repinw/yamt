import 'dart:math' as math;

import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/domain/calorie_carryover_history.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_calculator.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_queries.dart';
import 'package:yamt/features/calories/domain/calorie_weekly_window_resolver.dart';
import 'package:yamt/features/calories/domain/daily_tdee_estimator.dart';
import 'package:yamt/features/health/domain/weight_trend_calculator.dart';

/// Runs the [DailyTdeeEstimator] over loaded diary entries and weights.
abstract final class DailyTdeeSeries {
  /// First day of the daily TDEE: the earliest first-window day of a goal
  /// that is set and counting on or before [day], or `null` without one.
  static DateTime? startDay(CalorieGoalSettings settings, DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    DateTime? earliest;
    for (final entry in settings.sortedGoalHistory) {
      if (entry.effectiveDate.isAfter(normalizedDay)) break;
      if (!entry.hasGoal || entry.isWeeklyCheckIn) continue;
      final start = CalorieWeeklyWindowResolver.firstWindowStartDate(entry);
      if (start.isAfter(normalizedDay)) continue;
      if (earliest == null || start.isBefore(earliest)) earliest = start;
    }
    return earliest;
  }

  /// Runs the daily TDEE estimator from [startDate] through [endDate].
  ///
  /// Pause days count as days without intake. Today and later days keep
  /// yesterday's estimate, because today's diary is not complete yet. It
  /// starts from [startTdeeKcal] of [startDate] and from the goal saved for
  /// that day as the planned intake. A weight of the day before [startDate]
  /// counts too, because a goal saved during the day starts on the next one.
  static Map<String, DailyTdeeEstimate> estimate({
    required DateTime startDate,
    required DateTime endDate,
    required DateTime today,
    required CalorieGoalSettings settings,
    required Map<String, List<CalorieEntry>> entriesByDay,
    required DailyWeightSeries weights,
  }) {
    final days = buildCalorieCarryoverDateRange(
      startInclusive: startDate,
      endExclusive: nextLocalDay(endDate),
    );
    final start = _startValues(settings, startDate);
    final estimates = DailyTdeeEstimator.estimate(
      seedKcal: start.seedKcal,
      floorKcal: start.floorKcal,
      plannedIntakeKcal: start.plannedIntakeKcal,
      weightBeforeStartKg:
          weights.rawByDay[localDayKey(previousLocalDay(startDate))],
      days: [
        for (final day in days.where((day) => day.isBefore(today)))
          (
            intakeKcal: settings.isPauseDay(day)
                ? null
                : entriesByDay[localDayKey(day)]?.fold<double>(
                    0,
                    (sum, entry) => sum + entry.totalKcal,
                  ),
            weightKg: weights.rawByDay[localDayKey(day)],
          ),
      ],
    );
    return {
      for (final (index, day) in days.indexed)
        if (estimates.isNotEmpty)
          localDayKey(day): index < estimates.length
              ? estimates[index]
              : DailyTdeeEstimate(
                  tdeeKcal: estimates.last.tdeeKcal,
                  measuredTdeeKcal: null,
                  trendKgPerDay: estimates.last.trendKgPerDay,
                  isHolding: estimates.last.isHolding,
                ),
    };
  }

  /// The TDEE the daily estimate starts from on [day]: the calculator TDEE,
  /// or without a profile the saved average goal (without the training-day
  /// shift), never below the floor.
  static double startTdeeKcal(CalorieGoalSettings settings, DateTime day) {
    final start = _startValues(settings, day);
    return math.max(start.seedKcal, start.floorKcal);
  }

  /// The seed is the calculator TDEE of [day], or the planned intake without a
  /// profile; the floor is max(750, 0.85 x BMR). The planned intake is the
  /// average daily goal saved for [day], without the training-day shift and
  /// without the goal offsets.
  static ({double seedKcal, double floorKcal, double plannedIntakeKcal})
  _startValues(CalorieGoalSettings settings, DateTime day) {
    // Without a goal on that day there is nothing saved to read.
    final plannedKcal =
        settings.baseGoalEntryForDay(day)?.dailyKcalGoal ??
        settings.baseGoalKcalForDay(day);
    final profile = CalorieWeeklyWindowResolver.calculatorProfileForDay(
      settings: settings,
      day: day,
    );
    if (profile == null) {
      return (
        seedKcal: plannedKcal,
        floorKcal: 750,
        plannedIntakeKcal: plannedKcal,
      );
    }
    final calculation = CalorieGoalCalculator.calculate(profile);
    return (
      seedKcal: calculation.tdeeKcal,
      floorKcal: math.max(750, 0.85 * calculation.bmrKcal),
      plannedIntakeKcal: plannedKcal,
    );
  }
}
