import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_goal_history_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';

/// Goal resolution and querying extension for [CalorieGoalSettings].
extension CalorieGoalSettingsQueries on CalorieGoalSettings {
  /// The weight goal that holds on [day], also before the goal counts.
  CalorieGoalMode weightGoalForDay(DateTime day) =>
      goalEntryForDay(day)?.calculatorProfile?.goalMode ??
      calculatorProfile?.goalMode ??
      CalorieGoalMode.maintain;

  /// Earliest counting start day of any user-set goal, if a plan exists.
  DateTime? get firstGoalStartDay {
    DateTime? earliest;
    for (final entry in goalHistory) {
      if (!entry.hasGoal || entry.isWeeklyCheckIn) {
        continue;
      }
      final start = normalizeLocalDay(entry.effectiveCountingStartDate);
      if (earliest == null || start.isBefore(earliest)) {
        earliest = start;
      }
    }
    return earliest;
  }

  /// Learned TDEE entry effective for the given day.
  CalorieGoalHistoryEntry? learnedTdeeEntryForDay(DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    CalorieGoalHistoryEntry? resolvedEntry;
    for (final entry in sortedGoalHistory) {
      if (entry.effectiveDate.isAfter(normalizedDay)) {
        break;
      }
      if (entry.hasLearnedTdee) {
        resolvedEntry = entry;
      }
    }
    return resolvedEntry;
  }

  /// Cycle anchor entry for day.
  CalorieGoalHistoryEntry? cycleAnchorEntryForDay(DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    CalorieGoalHistoryEntry? anchorEntry;
    for (final entry in sortedGoalHistory) {
      if (entry.effectiveDate.isAfter(normalizedDay)) {
        break;
      }
      if (entry.effectiveCountingStartDate.isAfter(normalizedDay)) {
        continue;
      }
      if (!entry.hasGoal || entry.isWeeklyCheckIn) {
        continue;
      }
      anchorEntry = entry;
    }
    return anchorEntry;
  }

  /// Goal entry for day.
  CalorieGoalHistoryEntry? goalEntryForDay(DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    CalorieGoalHistoryEntry? resolvedEntry;
    for (final entry in sortedGoalHistory) {
      if (entry.effectiveDate.isAfter(normalizedDay)) {
        break;
      }
      if (entry.isWeeklyCheckIn) {
        continue;
      }
      resolvedEntry = entry;
    }
    return resolvedEntry;
  }

  /// Body weight that the macro targets of [day] use.
  ///
  /// The weight changes only at two moments: a weekly check-in saves the trend
  /// weight at the end of its window, and a new calculated goal saves its start
  /// weight. The latest of these on or before [day] wins. Without one, the
  /// current calculator profile weight applies.
  double? macroWeightKgForDay(DateTime day) {
    final entry = macroWeightEntryForDay(day);
    if (entry == null) {
      return calculatorProfile?.weightKg;
    }
    return entry.weeklyCheckInSnapshot?.macroWeightKg ??
        entry.calculatorProfile?.weightKg;
  }

  /// The goal history entry that set the macro weight of [day], or `null`
  /// when the calculator profile weight applies.
  CalorieGoalHistoryEntry? macroWeightEntryForDay(DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    CalorieGoalHistoryEntry? source;
    for (final entry in sortedGoalHistory) {
      if (entry.effectiveDate.isAfter(normalizedDay)) {
        break;
      }
      if (entry.weeklyCheckInSnapshot?.macroWeightKg != null ||
          entry.calculatorProfile != null) {
        source = entry;
      }
    }
    return source;
  }

  /// Active goal entry for day.
  CalorieGoalHistoryEntry? activeGoalEntryForDay(DateTime day) {
    final entry = goalEntryForDay(day);
    if (entry?.hasGoal != true) {
      return null;
    }
    return entry;
  }

  /// Goal entry that is already counted for the given day.
  CalorieGoalHistoryEntry? countingGoalEntryForDay(DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    final entry = goalEntryForDay(normalizedDay);
    if (entry?.hasGoal != true) {
      return null;
    }
    if (entry!.effectiveCountingStartDate.isAfter(normalizedDay)) {
      return null;
    }
    return entry;
  }

  /// Next official counting start after day.
  DateTime? nextGoalStartAfterDay(DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    for (final entry in sortedGoalHistory) {
      if (!entry.hasGoal || entry.isWeeklyCheckIn) {
        continue;
      }
      final countingStartDate = entry.effectiveCountingStartDate;
      if (countingStartDate.isAfter(normalizedDay)) {
        return countingStartDate;
      }
    }
    return null;
  }

  /// First day after [day] on which another goal takes effect, check-ins
  /// excluded, or `null` when none does. The goal that counts on [day] ends
  /// the day before, even if the next one counts only from a later day.
  DateTime? nextGoalEffectiveDateAfterDay(DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    for (final entry in sortedGoalHistory) {
      if (!entry.isWeeklyCheckIn &&
          entry.effectiveDate.isAfter(normalizedDay)) {
        return entry.effectiveDate;
      }
    }
    return null;
  }

  /// The latest entry with a goal, check-ins included, in effect on [day].
  CalorieGoalHistoryEntry? baseGoalEntryForDay(DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    CalorieGoalHistoryEntry? latest;
    for (final entry in sortedGoalHistory) {
      if (entry.effectiveDate.isAfter(normalizedDay)) {
        break;
      }
      if (entry.hasGoal) {
        latest = entry;
      }
    }
    return latest;
  }

  /// The base goal to plan [day] with: like [baseGoalKcalForDay], but a day
  /// before the first goal takes the goal that comes next.
  double plannedBaseGoalKcalForDay(DateTime day) => baseGoalKcalForDay(
    baseGoalEntryForDay(day) == null ? nextGoalStartAfterDay(day) ?? day : day,
  );

  /// Base goal kcal for day: the stored goal plus the day's goal offset.
  double baseGoalKcalForDay(DateTime day) {
    final normalizedDay = normalizeLocalDay(day);
    final latest = baseGoalEntryForDay(normalizedDay);
    if (latest?.dailyKcalGoal != null) {
      return latest!.dailyKcalGoal! +
          (goalOffsetsByDay[localDayKey(normalizedDay)] ?? 0);
    }
    return nextGoalStartAfterDay(normalizedDay) == null
        ? defaultDailyCalorieGoalKcal
        : 0.0;
  }
}
