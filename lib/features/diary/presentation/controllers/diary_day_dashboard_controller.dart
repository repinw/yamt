import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/application/burn_week_live_sync_provider.dart';
import 'package:yamt/features/calories/application/burn_week_run_controller.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/application/daily_nutrition_target_resolver_service.dart';
import 'package:yamt/features/calories/application/day_budget.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/diary/application/diary_balance_provider.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/application/'
    'diary_day_dashboard_live_data_provider.dart';
import 'package:yamt/features/diary/data/diary_day_dashboard_cache_repository.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_day_dashboard_refresh_errors.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_state.dart';

export 'diary_day_dashboard_state.dart';

part 'diary_day_dashboard_controller.g.dart';

const _mutationRefreshSettlingDelay = Duration(milliseconds: 650);

/// Loads and caches the render-ready diary dashboard for one day.
@riverpod
class DiaryDayDashboardController extends _$DiaryDayDashboardController {
  Future<void>? _refreshInFlight;
  Future<void>? _mutationRefreshInFlight;
  Timer? _settledMutationRefreshTimer;
  int _refreshGeneration = 0;
  var _refreshQueued = false;
  // The last refresh showed the interim budget and saved no snapshot.
  var _saveSkipped = false;

  @override
  DiaryDayDashboardState build(DateTime selectedDay) {
    final normalizedDay = normalizeLocalDay(selectedDay);
    // Without the data key every read is empty, so a refresh would save zeros
    // over the last good numbers.
    final userId = ref.watch(userDataCipherProvider)?.uid;
    final preferences = ref.watch(appPreferencesProvider);
    final cacheRepository = ref.watch(diaryDayDashboardCacheRepositoryProvider);
    // A planned day may be today now, and then it gets its carryover.
    final today = ref.watch(diaryTodayProvider);
    ref.onDispose(() {
      _settledMutationRefreshTimer?.cancel();
      _mutationRefreshInFlight = null;
    });
    final cachedSnapshot = userId == null
        ? null
        : cacheRepository.readSync(
            preferences: preferences,
            userId: userId,
            day: normalizedDay,
          );
    final cachedData = cachedSnapshot == null
        ? null
        : DiaryDayDashboardData.fromSnapshot(cachedSnapshot, today: today);

    // A rebuild drops the subscription that keeps the live data alive, so a
    // refresh started before it never settles and would block every later one.
    _refreshInFlight = null;
    _mutationRefreshInFlight = null;

    ref.listen<int>(calorieOverviewRevisionProvider, (previous, next) {
      if (previous == null || previous == next) {
        return;
      }
      unawaited(refreshAfterMutation());
    });

    // A run restarted or reset, for example by the live sync after a goal
    // that starts later, changes the day's card without a calorie log write.
    ref.listen<AsyncValue<BurnWeekRunState>>(burnWeekRunControllerProvider, (
      previous,
      next,
    ) {
      final before = previous?.value;
      final after = next.value;
      if (before != null && after != null && !identical(before, after)) {
        unawaited(_refreshSelectedDay(forceRefresh: true));
      }
    });

    // Day type and goal edits change the budget without touching calorie logs,
    // so the overview revision above never fires for them.
    ref.listen<AsyncValue<CalorieGoalSettings>>(calorieBudgetSettingsProvider, (
      previous,
      next,
    ) {
      // Another day's retry loaded the budget again; this day still shows the
      // error, though its goals equal the stored ones.
      final budgetRecovered =
          (previous?.hasError ?? false) &&
          !next.hasError &&
          next.hasValue &&
          state.error != null;
      // The budget failed after the first refresh used the stored goals.
      if (next.hasError && !(previous?.hasError ?? false)) {
        _saveSkipped = false;
        state = DiaryDayDashboardState(
          data: null,
          isFromCache: false,
          isRefreshing: false,
          error: next.error,
        );
      } else if (budgetRecovered ||
          _goalsChanged(previous?.value, next.value)) {
        unawaited(_refreshSelectedDay(forceRefresh: true));
      }
    });

    // Offsets that leave the goals as they are do not notify the budget, so
    // they confirm the interim budget here.
    ref.listen(goalTdeeOffsetsByDayProvider, (_, next) {
      if (_saveSkipped && next.hasValue && !next.isLoading && !next.hasError) {
        unawaited(_refreshSelectedDay(forceRefresh: true));
      }
    });

    unawaited(Future<void>.microtask(_refreshSelectedDay));

    return DiaryDayDashboardState(
      data: cachedData,
      isFromCache: cachedData != null,
      isRefreshing: true,
      error: null,
    );
  }

  /// Refreshes this dashboard from live providers.
  Future<void> retry() {
    if (ref.read(calorieBudgetSettingsProvider).hasError) {
      retryDailyTdeeLoad(ref);
    }
    return _refreshSelectedDay(queueIfInFlight: true);
  }

  /// Refreshes after a calorie mutation that may need backend settling time.
  Future<void> refreshAfterMutation() async {
    final Future<void> refresh;
    if (_mutationRefreshInFlight != null) {
      refresh = _mutationRefreshInFlight!;
    } else {
      final inFlight = _refreshSelectedDay(forceRefresh: true);
      _mutationRefreshInFlight = inFlight;
      refresh = inFlight.whenComplete(() {
        if (identical(_mutationRefreshInFlight, inFlight)) {
          _mutationRefreshInFlight = null;
        }
      });
    }
    _settledMutationRefreshTimer?.cancel();
    _settledMutationRefreshTimer = Timer(_mutationRefreshSettlingDelay, () {
      if (!ref.mounted) {
        return;
      }
      unawaited(_refreshSelectedDay(forceRefresh: true));
    });
    // The page may close meanwhile; the state is not read afterwards.
    await refresh;
  }

  Future<void> _refreshSelectedDay({
    bool queueIfInFlight = false,
    bool forceRefresh = false,
  }) async {
    // The last listener may drop this day before the refresh from build runs.
    if (!ref.mounted) return;
    return await _refresh(
      normalizedDay: normalizeLocalDay(selectedDay),
      userId: ref.read(userDataCipherProvider)?.uid,
      preferences: ref.read(appPreferencesProvider),
      cacheRepository: ref.read(diaryDayDashboardCacheRepositoryProvider),
      queueIfInFlight: queueIfInFlight,
      forceRefresh: forceRefresh,
    );
  }

  Future<void> _refresh({
    required DateTime normalizedDay,
    required String? userId,
    required AppPreferences preferences,
    required DiaryDayDashboardCacheRepository cacheRepository,
    bool queueIfInFlight = false,
    bool forceRefresh = false,
  }) async {
    if (!ref.mounted || userId == null) return;
    final inFlight = _refreshInFlight;
    if (inFlight != null && !forceRefresh) {
      if (queueIfInFlight) {
        _refreshQueued = true;
      }
      return await inFlight;
    }

    do {
      _refreshQueued = false;
      final generation = ++_refreshGeneration;
      final refresh = _runRefresh(
        normalizedDay: normalizedDay,
        userId: userId,
        preferences: preferences,
        cacheRepository: cacheRepository,
        generation: generation,
      );
      _refreshInFlight = refresh;
      try {
        await refresh;
      } finally {
        if (identical(_refreshInFlight, refresh)) {
          _refreshInFlight = null;
        }
      }
    } while (_refreshQueued && ref.mounted);
  }

  Future<void> _runRefresh({
    required DateTime normalizedDay,
    required String userId,
    required AppPreferences preferences,
    required DiaryDayDashboardCacheRepository cacheRepository,
    required int generation,
  }) async {
    _saveSkipped = false;
    state = state.copyWith(isRefreshing: true, error: null);
    _invalidateDashboardInputs(normalizedDay);

    // Hold a subscription while awaiting: without a listener the invalidated
    // live data provider is disposed mid-load and its future never completes.
    final liveDataSubscription = ref.listen(
      diaryDayDashboardLiveDataProvider(normalizedDay).future,
      (_, _) {},
    );
    final goals = ref.listen(calorieBudgetSettingsProvider.future, (_, _) {});
    try {
      final liveData = await liveDataSubscription.read();
      // The live data may use stored goals of a budget that failed since.
      await goals.read();
      if (!_isCurrentRefresh(generation)) {
        return;
      }
      final today = ref.read(diaryTodayProvider);
      final budget = resolveDayBudget(
        week: liveData.weekOverview,
        nutrition: ref.read(dailyNutritionTargetResolverProvider),
      );
      final snapshot = DiaryDayDashboardSnapshot.fromLiveData(
        liveData,
        selectedDay: normalizedDay,
        refreshedAt: ref.read(clockProvider)(),
        budget: budget,
      );
      final data = DiaryDayDashboardData.fromSnapshot(snapshot, today: today);
      state = DiaryDayDashboardState(
        data: data,
        isFromCache: false,
        isRefreshing: false,
        error: null,
      );

      // The budget is interim while the daily TDEE loads, and a day opened
      // again would show it after the load failed.
      _saveSkipped = isDailyTdeeLoading(ref);
      if (!_saveSkipped) {
        await cacheRepository.save(
          preferences: preferences,
          userId: userId,
          data: snapshot,
        );
      }
      if (_isCurrentRefresh(generation)) {
        ref.read(burnWeekLiveSyncProvider);
      }
    } on Object catch (error) {
      if (!_isCurrentRefresh(generation)) {
        return;
      }
      if (isDisposedDuringProviderLoad(error)) {
        state = state.copyWith(isRefreshing: false, error: null);
        return;
      }
      state = state.copyWith(isRefreshing: false, error: error);
    } finally {
      liveDataSubscription.close();
      goals.close();
    }
  }

  // Any new budget can change what the day shows: its goal, its carryover,
  // or a goal that starts after the shown days.
  static bool _goalsChanged(
    CalorieGoalSettings? previous,
    CalorieGoalSettings? next,
  ) {
    return previous != null && next != null && !identical(previous, next);
  }

  bool _isCurrentRefresh(int generation) {
    return ref.mounted && generation == _refreshGeneration;
  }

  void _invalidateDashboardInputs(DateTime normalizedDay) {
    ref.read(diaryBalanceActionsProvider).refreshBalance(normalizedDay);
    ref.invalidate(diaryDayDashboardLiveDataProvider(normalizedDay));
  }
}
