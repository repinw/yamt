import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/application/calorie_week_balance_builder.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_log_loader.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_balance_cycle.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_extensions.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_queries.dart';
import 'package:yamt/features/calories/domain/calorie_week_balance.dart';
import 'package:yamt/features/calories/domain/day_target_hit.dart';
import 'package:yamt/features/diary/domain/diary_calendar_month.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';

part 'diary_calendar_month_provider.g.dart';

/// What the diary calendar shows of the month of [month].
///
/// Every past day is measured against the budget its card shows, so each
/// section is read from its first day, also when that lies in the month
/// before.
@riverpod
class DiaryCalendarMonthNotifier extends _$DiaryCalendarMonthNotifier {
  @override
  Future<DiaryCalendarMonth> build(DateTime month) => _loadMonth(ref, month);

  /// Loads the month again, and the daily TDEE when the budget failed.
  void retry() {
    if (ref.read(calorieBudgetSettingsProvider).hasError) {
      retryDailyTdeeLoad(ref);
    }
    ref.invalidateSelf();
  }
}

Future<DiaryCalendarMonth> _loadMonth(Ref ref, DateTime month) async {
  ref.watch(calorieOverviewRevisionProvider);
  final today = ref.watch(diaryTodayProvider);
  final repository = ref.watch(calorieLogRepositoryProvider);
  final settings = await ref.watch(calorieBudgetSettingsProvider.future);
  if (!ref.mounted) {
    throw StateError('Diary calendar month disposed.');
  }

  final days = _daysUpToToday(settings: settings, month: month, today: today);
  final pastDays = days.where((day) => day.isBefore(today));
  final sectionStarts = {
    for (final day in pastDays)
      if (settings.countingGoalEntryForDay(day) != null)
        resolveCalorieGoalRunStartDate(settings: settings, day: day),
  };
  final entries = sectionStarts.isEmpty
      ? const <CalorieEntry>[]
      : await readEntriesInRangeOrEmpty(
          repository: repository,
          startInclusive: sectionStarts.first,
          endExclusive: nextLocalDay(pastDays.last),
        );
  final counted = [
    for (final start in sectionStarts)
      ..._sectionDays(
        settings: settings,
        start: start,
        today: today,
        entries: entries,
      ).where(
        (day) =>
            pastDays.contains(day.date) && day.hasEntries && !day.isPauseDay,
      ),
  ];
  Set<DateTime> daysOf(DiaryDayType type) => {
    for (final day in days)
      if (DiaryDayTypeStatus.fromSettings(settings, day).type == type) day,
  };
  return DiaryCalendarMonth(
    hitDays: {
      for (final day in counted)
        if (hitsDayTarget(kcal: day.eatenKcal, targetKcal: day.budgetKcal))
          day.date,
    },
    countedDayCount: counted.length,
    trainingDays: daysOf(DiaryDayType.training),
    pauseDays: daysOf(DiaryDayType.pause),
  );
}

/// The section of the goal that holds today, or null while no goal counts.
@riverpod
DiaryRunningSection? diaryRunningSection(Ref ref) {
  final today = ref.watch(diaryTodayProvider);
  final settings = ref.watch(calorieGoalControllerProvider).value;
  if (settings == null || settings.countingGoalEntryForDay(today) == null) {
    return null;
  }
  return (
    start: resolveCalorieGoalRunStartDate(settings: settings, day: today),
    end: resolveCalorieGoalRunEndDate(settings: settings, day: today),
  );
}

/// The days of [month] from the first goal's start up to [today].
List<DateTime> _daysUpToToday({
  required CalorieGoalSettings settings,
  required DateTime month,
  required DateTime today,
}) {
  final firstGoalDay = settings.firstGoalStartDay;
  if (firstGoalDay == null) {
    return const [];
  }
  return [
    for (
      var day = DateTime(month.year, month.month);
      day.month == month.month && !day.isAfter(today);
      day = nextLocalDay(day)
    )
      if (!day.isBefore(firstGoalDay)) day,
  ];
}

/// The days of the section that starts on [start], with their budgets.
List<WeekBalanceDay> _sectionDays({
  required CalorieGoalSettings settings,
  required DateTime start,
  required DateTime today,
  required List<CalorieEntry> entries,
}) {
  final startEntries =
      entries.groupByDiaryDayKey()[localDayKey(start)] ?? const [];
  final balance = buildCalorieWeekBalance(
    settings: settings,
    overviews: [
      CalorieWeekDayOverview(
        date: start,
        totalKcal: startEntries.fold(0, (sum, entry) => sum + entry.totalKcal),
        goalKcal: settings.goalKcalForDay(start),
        entryCount: startEntries.length,
        isPauseDay: settings.isPauseDay(start),
      ),
    ],
    realToday: today,
    laterEntries: entries,
  );
  return balance?.days ?? const [];
}
