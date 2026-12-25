import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_provider.dart';
import 'package:yamt/features/calories/application/day_budget.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_balance_loaded_metrics.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_mappers.dart';
import 'package:yamt/features/diary/domain/diary_macro_targets.dart';

part 'diary_balance_provider.g.dart';

/// Resolved card state for the diary balance card.
class DiaryBalanceCardData {
  const new _({this.loadedMetrics, this.scheduledRestart, this.practiceDay});

  /// Creates loaded balance data.
  const new loaded({required DiaryBalanceLoadedMetrics loadedMetrics})
    : this._(loadedMetrics: loadedMetrics);

  /// Creates scheduled restart balance data.
  const new scheduledRestart({
    required DiaryBalanceNotCountingDayData scheduledRestart,
  }) : this._(scheduledRestart: scheduledRestart);

  /// Creates practice day balance data.
  const new practiceDay({required DiaryBalanceNotCountingDayData practiceDay})
    : this._(practiceDay: practiceDay);

  /// Loaded daily metrics.
  final DiaryBalanceLoadedMetrics? loadedMetrics;

  /// A day after the run ended, before the restart on its start date.
  final DiaryBalanceNotCountingDayData? scheduledRestart;

  /// Practice day data, when shown before a future goal starts.
  final DiaryBalanceNotCountingDayData? practiceDay;

  /// Day of the card.
  DateTime get day =>
      loadedMetrics?.selectedDay ?? practiceDay?.day ?? scheduledRestart!.day;

  /// The daily numbers the card shows, whether or not the day counts.
  DiaryDailyBalanceMetrics get daily =>
      loadedMetrics?.daily ?? practiceDay?.daily ?? scheduledRestart!.daily;

  /// Whether the day counts: not a practice day or a day before a restart.
  bool get counts => loadedMetrics != null;

  /// Whether the day is a pause day; a day that does not count never is.
  bool get isPauseDay => loadedMetrics?.state.isPauseDay ?? false;
}

/// A day that can be tracked but does not count yet: a practice day before
/// a future goal starts, or a day before a scheduled restart.
///
/// It renders like a normal day against [daily], without carryover, so the
/// user keeps tracking while nothing counts.
class DiaryBalanceNotCountingDayData {
  /// Creates the data of a day that does not count yet.
  const new({required this.day, required this.startDate, required this.daily});

  /// Day of the card.
  final DateTime day;

  /// First day that counts.
  final DateTime startDate;

  /// Daily metrics measured against the goal of the day, without carryover.
  final DiaryDailyBalanceMetrics daily;
}

/// Adapter source that hides Calories feature types from diary widgets.
class DiaryBalanceSource {
  const new _({
    required this._weekOverview,
    required this._selectedDayOverview,
    required this._runState,
    required this._status,
    required this._carryoverMacroDelta,
    required this._countedPlans,
  });

  /// Creates a balance source from cached dashboard data.
  factory fromDashboardData(DiaryDayDashboardData data) {
    return DiaryBalanceSource._(
      weekOverview: data.weekOverview,
      selectedDayOverview: data.weekOverview.days.last,
      runState: data.runState,
      status: data.status,
      carryoverMacroDelta: data.carryoverMacroDelta,
      countedPlans: data.status.isPlanned
          ? data.plannedEntries
          : const <CalorieEntry>[],
    );
  }

  final CalorieWeekOverview _weekOverview;
  final CalorieWeekDayOverview _selectedDayOverview;
  final BurnWeekRunState _runState;
  final DiaryDayStatus _status;
  final DiaryMacroTargets _carryoverMacroDelta;
  final List<CalorieEntry> _countedPlans;

  /// Week overview backing this source.
  CalorieWeekOverview get weekOverview => _weekOverview;

  /// Selected-day overview backing this source.
  CalorieWeekDayOverview get selectedDayOverview => _selectedDayOverview;

  /// Burn Week run state backing this source.
  BurnWeekRunState get runState => _runState;

  /// Resolves render-ready balance card data for [now].
  DiaryBalanceCardData resolve({required DateTime now}) {
    final selectedDay = _selectedDayOverview.date;
    final selectedDayOverview = addDiaryPlansToDay(
      _selectedDayOverview,
      _countedPlans,
    );
    final isLiveDay = isSameLocalDay(selectedDay, now);
    final scheduledRestartDate = resolveDiaryBalanceScheduledRestartDate(
      runState: _runState,
      today: selectedDay,
      isLiveDay: isLiveDay,
    );
    // Both days are tracked against the goal of the day, without carryover.
    DiaryBalanceNotCountingDayData notCounting(DateTime startDate) {
      final goalKcal = dayTargetKcal(
        _weekOverview,
        isBeforeRestart: scheduledRestartDate != null,
      );
      return DiaryBalanceNotCountingDayData(
        day: selectedDay,
        startDate: startDate,
        daily: resolveDiaryDailyBalanceMetrics(
          flexibleGoalKcal: goalKcal,
          totalKcal: selectedDayOverview.totalKcal,
          goalKcal: goalKcal,
          baseGoalKcal: goalKcal,
        ),
      );
    }

    if (scheduledRestartDate != null) {
      return DiaryBalanceCardData.scheduledRestart(
        scheduledRestart: notCounting(scheduledRestartDate),
      );
    }

    final practiceStartDate = _weekOverview.nextGoalStartDate;
    if (isPracticeDay(week: _weekOverview, day: selectedDay)) {
      return DiaryBalanceCardData.practiceDay(
        practiceDay: notCounting(practiceStartDate!),
      );
    }

    return DiaryBalanceCardData.loaded(
      loadedMetrics: resolveDiaryBalanceLoadedMetrics(
        weekOverview: _weekOverview,
        selectedDayOverview: selectedDayOverview,
        runState: _runState,
        isLiveDay: isLiveDay,
        status: _status,
        carryoverMacroDelta: _carryoverMacroDelta,
      ),
    );
  }
}

/// The kcal budget of [day] as the balance card shows it, with carryover
/// and training days, from the day's week overview alone; null on a pause
/// day. Cheaper than the day's whole dashboard, which also reads the
/// entries and plans, saves a cache and refreshes after every change.
@riverpod
Future<double?> diaryDayBudgetKcal(Ref ref, DateTime day) async {
  final week = await ref.watch(
    calorieWeekOverviewForWindowProvider(normalizeLocalDay(day)).future,
  );
  final lastDay = week.days.last;
  if (lastDay.isPauseDay && !isPracticeDay(week: week, day: lastDay.date)) {
    return null;
  }
  return dayTargetKcal(week);
}
