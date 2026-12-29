import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/application/daily_nutrition_target_resolver_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_balance_cycle.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_carryover_history.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_extensions.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/calories/domain/daily_nutrition_target_resolver.dart';
import 'package:yamt/features/progress/domain/progress_day.dart';
import 'package:yamt/features/progress/domain/progress_intake.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';

part 'progress_intake_provider.g.dart';

/// Intake of the current 7-day run and, by day type, of the period of
/// [scope].
///
/// Logging, editing, or removing an entry refreshes it through the calorie
/// overview revision.
@riverpod
Future<ProgressIntake> progressIntake(Ref ref, ProgressScope scope) async {
  ref.watch(calorieOverviewRevisionProvider);
  final today = normalizeLocalDay(ref.watch(clockProvider)());
  final repository = ref.watch(calorieLogRepositoryProvider);
  final targetResolver = ref.watch(dailyNutritionTargetResolverProvider);
  final settings = await ref.watch(calorieBudgetSettingsProvider.future);
  if (!ref.mounted) {
    throw StateError('Progress intake provider disposed.');
  }

  final weekStart = resolveCalorieGoalRunStartDate(
    settings: settings,
    day: today,
  );
  final weekEnd = resolveCalorieGoalRunEndDate(settings: settings, day: today);
  final comparison = ProgressPeriod.of(
    settings: settings,
    scope: scope,
    today: today,
  );
  // A past goal reads only its own days; the run belongs to the current goal.
  final isPast = comparison.end.isBefore(today);
  final start = !isPast && weekStart.isBefore(comparison.start)
      ? weekStart
      : comparison.start;
  final end = nextLocalDay(isPast ? comparison.end : weekEnd);
  final entries = await repository.readEntriesInRange(
    startInclusive: start,
    endExclusive: end,
  );
  if (!ref.mounted) {
    throw StateError('Progress intake provider disposed.');
  }

  final entriesByDay = entries.groupByDiaryDayKey();
  final days = [
    for (final day in buildCalorieCarryoverDateRange(
      startInclusive: start,
      endExclusive: end,
    ))
      _progressDay(
        day: day,
        today: today,
        entries: entriesByDay[localDayKey(day)] ?? const <CalorieEntry>[],
        goalKcal: settings.goalKcalForDay(day),
        isTrainingDay: settings.isTrainingDay(day),
        isPauseDay: settings.isPauseDay(day),
        targetResolver: targetResolver,
      ),
  ];
  return ProgressIntake.fromDays(
    days: days,
    weekStart: weekStart,
    weekEnd: weekEnd,
    comparisonStart: comparison.start,
    comparisonEnd: comparison.end,
    today: today,
    runNumber: resolveCalorieGoalRunNumber(settings: settings, day: today),
    isGaining: settings.calculatorProfile?.goalMode == CalorieGoalMode.gain,
  );
}

ProgressDay _progressDay({
  required DateTime day,
  required DateTime today,
  required List<CalorieEntry> entries,
  required double goalKcal,
  required bool isTrainingDay,
  required bool isPauseDay,
  required DailyNutritionTargetResolver targetResolver,
}) {
  double sum(double Function(CalorieEntry entry) value) =>
      entries.fold<double>(0, (total, entry) => total + value(entry));
  final target = targetResolver.resolveBaseTarget(day: day, goalKcal: goalKcal);
  return ProgressDay(
    day: day,
    eatenKcal: sum((entry) => entry.totalKcal),
    proteinGrams: sum((entry) => entry.totalProtein),
    carbsGrams: sum((entry) => entry.totalCarbs),
    fatGrams: sum((entry) => entry.totalFat),
    goalKcal: goalKcal,
    proteinGoalGrams: target.proteinGrams,
    carbsGoalGrams: target.carbsGrams,
    fatGoalGrams: target.fatGrams,
    isTrainingDay: isTrainingDay,
    isPauseDay: isPauseDay,
    hasEntries: entries.isNotEmpty,
    isFuture: day.isAfter(today),
  );
}
