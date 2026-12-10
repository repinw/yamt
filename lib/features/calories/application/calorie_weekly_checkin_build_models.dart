import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/application/'
    'calorie_weekly_checkin_models.dart';
import 'package:yamt/features/calories/domain/calorie_goal_history_entry.dart';
import 'package:yamt/features/calories/domain/calorie_weekly_checkin.dart';
import 'package:yamt/features/calories/domain/calorie_weekly_checkin_weight_point.dart';
import 'package:yamt/features/calories/domain/pending_calorie_goal_weekly_check_in.dart';

/// Per-day data of a weekly check-in window with its calculation result.
class CalorieWeeklyCheckInDayData {
  /// Creates the day data.
  const new({
    required this.days,
    required this.calculation,
    required this.blockedReason,
    required this.missingIntakeDays,
    required this.missingWeightDays,
    required this.lowConfidence,
    required this.inputHash,
    this.macroWeightKg,
  });

  /// The days of the check-in window.
  final List<CalorieWeeklyCheckInWindowDay> days;

  /// The calculation result, or null when the check-in is blocked.
  final CalorieWeeklyCheckInCalculation? calculation;

  /// Why the check-in is blocked, or null when it is not.
  final CalorieWeeklyCheckInBlockedReason? blockedReason;

  /// Window days without a logged intake.
  final List<DateTime> missingIntakeDays;

  /// Window days without a weight.
  final List<DateTime> missingWeightDays;

  /// Whether the data is too thin for a confident result.
  final bool lowConfidence;

  /// Hash of the inputs, or null when there is none.
  final String? inputHash;

  /// Trend weight at the end of the window for the macro targets.
  final double? macroWeightKg;
}

/// Dates and boundaries that define one weekly check-in window.
class CalorieWeeklyCheckInWindowDates {
  /// Creates the window dates.
  const new({
    required this.pendingWeeklyCheckIn,
    required this.anchorEntry,
    required this.anchorWeightSourceDay,
    required this.learningStartDate,
    required this.learningDays,
    required this.windowDays,
    required this.learningPreviousBoundaryDay,
    required this.shouldUseLearningPreviousBoundary,
    required this.isFirstWindow,
    required this.previousBoundaryDay,
    required this.nextBoundaryDay,
  });

  /// The pending weekly check-in this window belongs to.
  final PendingCalorieGoalWeeklyCheckIn pendingWeeklyCheckIn;

  /// The goal history entry the window is anchored to, if any.
  final CalorieGoalHistoryEntry? anchorEntry;

  /// The day the anchor weight comes from, if any.
  final DateTime? anchorWeightSourceDay;

  /// The first day of the learning period.
  final DateTime learningStartDate;

  /// The days of the learning period.
  final List<DateTime> learningDays;

  /// The days of the check-in window.
  final List<DateTime> windowDays;

  /// The day that closes the previous learning period.
  final DateTime learningPreviousBoundaryDay;

  /// Whether the learning boundary replaces the previous boundary.
  final bool shouldUseLearningPreviousBoundary;

  /// Whether this is the first window.
  final bool isFirstWindow;

  /// The day that closes the previous window, if any.
  final DateTime? previousBoundaryDay;

  /// The day that closes this window.
  final DateTime nextBoundaryDay;

  /// The index of [day] within the learning period.
  int dayIndexFor(DateTime day) {
    return localDaysBetween(learningStartDate, day);
  }
}

/// Weights found for a weekly check-in window.
class CalorieWeeklyCheckInWeightData {
  /// Creates the weight data.
  const new({required this.weightByDay, required this.weightPoints});

  /// The weight in kg by day key.
  final Map<String, double> weightByDay;

  /// The weight points in window order.
  final List<CalorieWeeklyCheckInWeightPoint> weightPoints;
}

/// Intake data of a weekly check-in window, ready or blocked.
class CalorieWeeklyWindowIntakeData {
  const new _({
    required this.days,
    required this.missingIntakeDays,
    required this.blockedReason,
  });

  /// Intake data of a window that can be calculated.
  factory ready({
    required List<CalorieWeeklyCheckInWindowDay> days,
    required List<DateTime> missingIntakeDays,
  }) {
    return CalorieWeeklyWindowIntakeData._(
      days: List<CalorieWeeklyCheckInWindowDay>.unmodifiable(days),
      missingIntakeDays: List<DateTime>.unmodifiable(missingIntakeDays),
      blockedReason: null,
    );
  }

  /// Intake data of a window that is blocked for [blockedReason].
  factory blocked({
    required List<CalorieWeeklyCheckInWindowDay> days,
    required CalorieWeeklyCheckInBlockedReason blockedReason,
    required List<DateTime> missingIntakeDays,
  }) {
    return CalorieWeeklyWindowIntakeData._(
      days: List<CalorieWeeklyCheckInWindowDay>.unmodifiable(days),
      missingIntakeDays: List<DateTime>.unmodifiable(missingIntakeDays),
      blockedReason: blockedReason,
    );
  }

  /// The days of the window.
  final List<CalorieWeeklyCheckInWindowDay> days;

  /// Window days without a logged intake.
  final List<DateTime> missingIntakeDays;

  /// Why the window is blocked, or null when it is ready.
  final CalorieWeeklyCheckInBlockedReason? blockedReason;
}
