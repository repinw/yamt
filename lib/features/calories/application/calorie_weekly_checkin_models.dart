import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_weekly_check_in_snapshot.dart';
import 'package:yamt/features/calories/domain/calorie_weekly_checkin.dart';
import 'package:yamt/features/calories/domain/calorie_weekly_checkin_snapshot_rules.dart';
import 'package:yamt/features/calories/domain/pending_calorie_goal_weekly_check_in.dart';

/// Defines calorie weekly check in blocked reason.
enum CalorieWeeklyCheckInBlockedReason {
  /// Documented member.
  missingIntakeDays,

  /// Documented member.
  tooManyMissingIntakeDays,

  /// Documented member.
  skippedDayWithoutPriorAverage,

  /// Documented member.
  missingWindowStartWeight,

  /// Documented member.
  missingWindowEndWeight,

  /// Documented member.
  unstableWeightData,
}

/// Defines calorie learned tdee freshness.
enum CalorieLearnedTdeeFreshness {
  /// None.
  none,

  /// Fresh.
  fresh,

  /// Stale.
  stale,

  /// Urgent.
  urgent,
}

/// Defines calorie weekly check in window day.
class CalorieWeeklyCheckInWindowDay {
  /// The calorie weekly check in window day.
  const new({
    required this.day,
    required this.hasEntries,
    required this.loggedIntakeKcal,
    required this.resolvedIntakeKcal,
    required this.isSkippedIntakeDay,
    required this.isPauseDay,
    required this.weightKg,
  });

  /// The day.
  final DateTime day;

  /// Whether entries.
  final bool hasEntries;

  /// The logged intake kcal.
  final double loggedIntakeKcal;

  /// The resolved intake kcal.
  final double? resolvedIntakeKcal;

  /// Whether skipped intake day.
  final bool isSkippedIntakeDay;

  /// Whether this day is marked as a pause day.
  final bool isPauseDay;

  /// The weight kg.
  final double? weightKg;
}

/// Defines calorie weekly check in data.
class CalorieWeeklyCheckInData {
  /// The calorie weekly check in data.
  const new({
    required this.pendingWeeklyCheckIn,
    required this.shouldAutoOpen,
    required this.days,
    required this.calculation,
    required this.blockedReason,
    required this.missingIntakeDays,
    required this.missingWeightDays,
    required this.freshness,
    required this.latestLearnedTdeeAt,
    required this.lowConfidence,
    required this.goalBeforeKcal,
    this.cacheWeeklyCheckIn,
    this.inputHash,
    this.macroWeightKg,
  });

  /// The pending weekly check in.
  final PendingCalorieGoalWeeklyCheckIn? pendingWeeklyCheckIn;

  /// Weekly window whose learned TDEE cache can be refreshed.
  final PendingCalorieGoalWeeklyCheckIn? cacheWeeklyCheckIn;

  /// Whether auto open.
  final bool shouldAutoOpen;

  /// The days.
  final List<CalorieWeeklyCheckInWindowDay> days;

  /// The calculation.
  final CalorieWeeklyCheckInCalculation? calculation;

  /// The blocked reason.
  final CalorieWeeklyCheckInBlockedReason? blockedReason;

  /// The missing intake days.
  final List<DateTime> missingIntakeDays;

  /// The missing weight days.
  final List<DateTime> missingWeightDays;

  /// The freshness.
  final CalorieLearnedTdeeFreshness freshness;

  /// The latest learned tdee at.
  final DateTime? latestLearnedTdeeAt;

  /// The low confidence.
  final bool lowConfidence;

  /// The base goal on the window end with its daily TDEE correction, set
  /// whenever the window was loaded, also when the check-in is blocked.
  final double? goalBeforeKcal;

  /// Stable hash for inputs used by [calculation].
  final String? inputHash;

  /// Trend weight at the end of the window, saved with the check-in for the
  /// macro targets.
  final double? macroWeightKg;

  /// Whether pending.
  bool get hasPending => pendingWeeklyCheckIn != null;

  /// Whether blocked.
  bool get isBlocked => blockedReason != null;

  /// Whether ready.
  bool get isReady => hasPending && !isBlocked && calculation != null;

  /// The show diary hint.
  bool get showDiaryHint {
    final pending = pendingWeeklyCheckIn;
    if (pending != null) {
      return !pending.isDismissed;
    }
    return freshness == CalorieLearnedTdeeFreshness.stale ||
        freshness == CalorieLearnedTdeeFreshness.urgent;
  }

  /// The window and snapshot that loading this data saves without a user
  /// decision, or `null`.
  ///
  /// The [latestDueWindow] waits for the user's decision, so closing the
  /// sheet keeps it open. Older missed windows are saved on the way, so a
  /// returning user decides only the current one. A rejected window keeps
  /// its rejection.
  ({
    PendingCalorieGoalWeeklyCheckIn window,
    CalorieGoalWeeklyCheckInSnapshot snapshot,
  })?
  snapshotToSaveUndecided({
    required CalorieGoalSettings settings,
    required PendingCalorieGoalWeeklyCheckIn? latestDueWindow,
  }) {
    final window = cacheWeeklyCheckIn ?? pendingWeeklyCheckIn;
    final calculation = this.calculation;
    if (window == null ||
        calculation == null ||
        isBlocked ||
        (window.windowKey == pendingWeeklyCheckIn?.windowKey &&
            window.windowKey == latestDueWindow?.windowKey) ||
        hasRejectedWeeklyCheckInSnapshot(
          settings: settings,
          weeklyCheckIn: window,
        )) {
      return null;
    }
    return (window: window, snapshot: snapshotFor(window, calculation));
  }

  /// The snapshot that a decision on [weeklyCheckIn] with [calculation]
  /// stores.
  CalorieGoalWeeklyCheckInSnapshot snapshotFor(
    PendingCalorieGoalWeeklyCheckIn weeklyCheckIn,
    CalorieWeeklyCheckInCalculation calculation,
  ) {
    return CalorieGoalWeeklyCheckInSnapshot(
      windowStartDate: weeklyCheckIn.windowStartDate,
      windowEndDate: weeklyCheckIn.windowEndDate,
      trendWeightChangePerDay: calculation.trendWeightChangePerDay,
      measuredTdeeKcal: calculation.measuredTdeeKcal,
      calculatedTdeeKcal: calculation.calculatedTdeeKcal,
      baseGoalKcal: calculation.newGoalKcal,
      lowConfidence: lowConfidence,
      inputHash: inputHash,
      macroWeightKg: macroWeightKg,
    );
  }
}
