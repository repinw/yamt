import 'package:yamt/features/calories/domain/calorie_balance_cycle.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_balance_provider.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_budget_details_data.dart';
import 'package:yamt/features/diary/application/diary_day_plans.dart';
import 'package:yamt/features/diary/application/diary_nutrition_bars_data.dart';

/// The three macros of the budget card.
enum DiaryBudgetMacroKind {
  /// Protein.
  protein,

  /// Carbohydrates.
  carbs,

  /// Fat.
  fat,
}

/// One macro of the budget card.
typedef DiaryBudgetMacro = ({
  DiaryBudgetMacroKind kind,
  double eaten,
  double planned,
  double target,
});

/// Why the day does not count yet, while it can be tracked.
sealed class DiaryBudgetNotCounting {
  const new(this.startDate);

  /// First day that counts.
  final DateTime startDate;
}

/// A practice day before the goal starts.
final class DiaryBudgetPracticeDay extends DiaryBudgetNotCounting {
  /// Creates a practice day.
  const new(super.startDate);
}

/// A day after a run ended, before the new run starts.
final class DiaryBudgetRunEnded extends DiaryBudgetNotCounting {
  /// Creates a run-ended day.
  const new(super.startDate);
}

/// Share of the kcal target that eaten plus planned kcal may miss it by,
/// either way, for the card to wear its gold foil (5 %).
const double _trophyBand = 0.05;

/// Render-ready state of the diary budget card.
class DiaryBudgetCardData {
  /// Creates the card data.
  const new({
    required this.day,
    required this.status,
    required this.metrics,
    required this.isPauseDay,
    required this.macros,
    this.plans,
    this.notCounting,
    this.budgetDetails,
    this.canClosePreviousDay = false,
    this.isPreviousDayClosed = false,
    this.overIsMiss = true,
    this.runWeekStart,
    this.runWeekDayCount = calorieGoalRunLengthDays,
    this.paceKcal,
  });

  /// Builds the card data of [card] for [today].
  factory from({
    required DiaryBalanceCardData card,
    required DateTime today,
    DiaryNutritionBarsData? nutrition,
    DiaryDayPlans? plans,
    double? paceShare,
  }) {
    final practice = card.practiceDay;
    final restart = card.scheduledRestart;
    final loaded = card.loadedMetrics;
    final day = loaded?.selectedDay ?? practice?.day ?? restart!.day;
    final metrics = loaded?.daily ?? practice?.daily ?? restart!.daily;
    // A practice day or a restart has no loaded metrics, so no day before
    // counts as closed there; the dashboard status is not used for them.
    final status = loaded?.status ?? DiaryDayStatus.of(day: day, today: today);
    final countedPlans = plans?.counted ?? false ? plans : null;
    final goals = nutrition?.goals;
    DiaryBudgetMacro macro(
      DiaryBudgetMacroKind kind,
      double? eaten,
      double? planned,
      double? target,
    ) => (
      kind: kind,
      eaten: eaten ?? 0,
      planned: planned ?? 0,
      target: target ?? 0,
    );

    return DiaryBudgetCardData(
      day: day,
      status: status,
      metrics: metrics,
      isPauseDay: loaded?.state.isPauseDay ?? false,
      plans: plans,
      notCounting: practice != null
          ? DiaryBudgetPracticeDay(practice.startDate)
          : restart != null
          ? DiaryBudgetRunEnded(restart.startDate)
          : null,
      budgetDetails: loaded?.budgetDetails,
      // Only a future day has a day before to close, and only when closing
      // it brings a carryover. A cached dashboard from yesterday may still
      // carry the values after midnight.
      canClosePreviousDay:
          status.isFuture && loaded?.previousDayCarryoverKcal != null,
      isPreviousDayClosed: status == DiaryDayStatus.afterClosedDay,
      overIsMiss: loaded?.weekBalance?.overIsMiss ?? true,
      runWeekStart: loaded?.runWeekStart,
      runWeekDayCount:
          loaded?.weekBalance?.days.length ?? calorieGoalRunLengthDays,
      paceKcal: paceShare == null || (loaded?.state.isPauseDay ?? false)
          ? null
          : metrics.targetKcal * paceShare,
      macros: nutrition == null
          ? const []
          : [
              macro(
                DiaryBudgetMacroKind.protein,
                nutrition.protein,
                countedPlans?.protein,
                goals?.protein,
              ),
              macro(
                DiaryBudgetMacroKind.carbs,
                nutrition.carbs,
                countedPlans?.carbs,
                goals?.carbs,
              ),
              macro(
                DiaryBudgetMacroKind.fat,
                nutrition.fat,
                countedPlans?.fat,
                goals?.fat,
              ),
            ],
    );
  }

  /// Day of the card.
  final DateTime day;

  /// Where the day stands relative to today.
  final DiaryDayStatus status;

  /// Daily kcal values.
  final DiaryDailyBalanceMetrics metrics;

  /// Whether the day is a pause day, which counts nothing.
  final bool isPauseDay;

  /// What the plans of the day mean for the numbers, or null while they
  /// load.
  final DiaryDayPlans? plans;

  /// Set while the day can be tracked but does not count yet.
  final DiaryBudgetNotCounting? notCounting;

  /// Breakdown for the budget sheet, or null on a planned day.
  final DiaryDailyBudgetDetailsData? budgetDetails;

  /// Whether the day before can be closed (or reopened) from here.
  final bool canClosePreviousDay;

  /// Whether the day before is closed.
  final bool isPreviousDayClosed;

  /// Whether going over the budget is the miss, so it shows in the error
  /// color: for every weight goal but gaining.
  final bool overIsMiss;

  /// First day of the run week the day belongs to, or null outside a run.
  final DateTime? runWeekStart;

  /// Days of that run: seven, or fewer for a run that a new goal cut short.
  final int runWeekDayCount;

  /// Protein, carbs, and fat, or empty while the macros load.
  final List<DiaryBudgetMacro> macros;

  /// Kcal the day should be at by now, which the kcal line marks; null on
  /// a pause day and while the marker is off or the day is not today.
  final double? paceKcal;

  /// Whether the head offers to count the open plans ("Nach Plan").
  bool get offersPlans => plans?.isOffered ?? false;

  /// Whether the open plans count toward what is left ("Nach Plan").
  bool get countsPlans => plans?.counted ?? false;

  /// Planned kcal that count toward what is left.
  double get countedPlannedKcal => countsPlans ? plans!.kcal : 0;

  /// Whether the whole day is a plan: a future day whose day before is open.
  bool get isPlannedDay => status.isPlanned;

  /// Whether the shown numbers include plans: those of a planned day, which
  /// are the day, or the open plans the user counts.
  bool get includesPlans => countsPlans || isPlannedDay;

  /// Kcal left, after the counted plans; negative when over the target.
  double get leftKcal => metrics.dayLeftKcal - countedPlannedKcal;

  /// Whether what was eaten and planned for the day lands within 5 % of the
  /// target, which the card celebrates with holo foil; never on a pause day
  /// or a day that does not count. Open plans always count here, so a
  /// planned day keeps its reward.
  bool get hitsTarget =>
      !isPauseDay &&
      notCounting == null &&
      metrics.targetKcal > 0 &&
      (metrics.eatenKcal + (plans?.kcal ?? 0) - metrics.targetKcal).abs() <=
          metrics.targetKcal * _trophyBand;

  /// Whether more is eaten (and counted as planned) than the target.
  bool get isOver => !isPauseDay && leftKcal.round() < 0;

  /// Macro with the lowest share of its target, which gets its color. Only
  /// today and later days have one, since only there can it change; none
  /// on a pause day, while all shares are equal, or when all are over.
  DiaryBudgetMacroKind? get lowestMacro {
    if (isPauseDay || status.isPast || macros.isEmpty) {
      return null;
    }
    double share(DiaryBudgetMacro m) =>
        m.target <= 0 ? double.infinity : (m.eaten + m.planned) / m.target;
    final shares = [for (final m in macros) share(m)];
    final lowest = shares.reduce((a, b) => a < b ? a : b);
    if (lowest >= 1 || shares.every((s) => s == lowest)) {
      return null;
    }
    return macros[shares.indexOf(lowest)].kind;
  }
}
