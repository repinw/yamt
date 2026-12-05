import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/domain/calorie_week_balance.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/domain/diary_macro_targets.dart';

/// Detailed breakdown of today's calorie budget and carryover origin.
class DiaryDailyBudgetDetailsData {
  /// Creates daily budget details data.
  const new({
    required this.selectedDay,
    required this.baseGoalKcal,
    required this.carryoverKcal,
    required this.targetKcal,
    required this.eatenKcal,
    required this.dayLeftKcal,
    required this.isPauseDay,
    required this.runDay,
    required this.previousDays,
    required this.carryoverMacroDelta,
    this.carriesOver = false,
    this.wasSafetyCapActive = false,
    this.unadjustedBaseGoalKcal,
    this.cyclingAdjustmentKcal = 0.0,
  });

  /// Builds budget details for [selectedDayOverview] from its metrics and
  /// the [weekBalance] of the run that holds it, which owns the carryover.
  factory from({
    required WeekBalance? weekBalance,
    required CalorieWeekDayOverview selectedDayOverview,
    required DiaryDailyBalanceMetrics metrics,
    required bool isPauseDay,
    required DiaryMacroTargets carryoverMacroDelta,
  }) {
    final selectedDay = selectedDayOverview.date;
    final unadjustedBase = selectedDayOverview.baseGoalKcal;
    final runDay = weekBalance?.dayOf(selectedDay);
    return DiaryDailyBudgetDetailsData(
      selectedDay: selectedDay,
      unadjustedBaseGoalKcal: unadjustedBase > 0 ? unadjustedBase : null,
      cyclingAdjustmentKcal: unadjustedBase > 0
          ? metrics.baseGoalKcal - unadjustedBase
          : 0.0,
      baseGoalKcal: metrics.baseGoalKcal,
      carryoverKcal: metrics.carryoverKcal,
      targetKcal: metrics.targetKcal,
      eatenKcal: metrics.eatenKcal,
      dayLeftKcal: metrics.dayLeftKcal,
      isPauseDay: isPauseDay,
      runDay: runDay,
      previousDays: List<WeekBalanceDay>.unmodifiable(
        weekBalance?.daysBefore(selectedDay) ?? const <WeekBalanceDay>[],
      ),
      carryoverMacroDelta: carryoverMacroDelta,
      carriesOver: weekBalance?.mode.carriesOver ?? false,
      wasSafetyCapActive: runDay != null && weekBalance!.isCarryoverCut(runDay),
    );
  }

  /// Selected diary day.
  final DateTime selectedDay;

  /// Unadjusted base daily target before calorie cycling (weekly average).
  final double? unadjustedBaseGoalKcal;

  /// Calorie cycling adjustment for this day (positive for training, negative
  /// for rest).
  final double cyclingAdjustmentKcal;

  /// Base daily target before carryover adjustments.
  final double baseGoalKcal;

  /// Distributed carryover adjustment applied to today.
  final double carryoverKcal;

  /// Effective daily target (base goal plus carryover).
  final double targetKcal;

  /// Calories eaten so far today.
  final double eatenKcal;

  /// Calories remaining today.
  final double dayLeftKcal;

  /// Whether today is a pause day.
  final bool isPauseDay;

  /// The selected day in the week balance of its run, or null without a run.
  final WeekBalanceDay? runDay;

  /// The days of the run before the selected day, which the carryover
  /// comes from.
  final List<WeekBalanceDay> previousDays;

  /// The balance the finished days bring into the selected day.
  double get totalCarryoverBeforeTodayKcal => runDay?.balanceBeforeKcal ?? 0;

  /// The days of the run left from the selected day, itself included.
  int get remainingRunDays => runDay?.daysLeft ?? 1;

  /// Whether calorie cycling has modified today's base goal.
  bool get hasCyclingAdjustment => cyclingAdjustmentKcal.round() != 0;

  /// Whether today is an active training day.
  bool get isTrainingDay => cyclingAdjustmentKcal > 0;

  /// Whether the budget of the day includes the carryover (the mode "Mit
  /// Übertrag"), so the sheet explains it.
  final bool carriesOver;

  /// Whether Schutzregel C cut the day's share of a negative balance.
  final bool wasSafetyCapActive;

  /// Change of the macro targets that the carryover causes, taken from the
  /// same rule as the diary targets.
  final DiaryMacroTargets carryoverMacroDelta;

  /// Carbs delta in grams from the carryover.
  double get carryoverCarbsDeltaGrams => carryoverMacroDelta.carbs;

  /// Fat delta in grams from the carryover.
  double get carryoverFatDeltaGrams => carryoverMacroDelta.fat;
}
