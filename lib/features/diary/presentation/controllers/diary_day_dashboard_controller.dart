import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/application/burn_week_live_sync_provider.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_provider.dart';
import 'package:yamt/features/calories/application/daily_nutrition_target_resolver_service.dart';
import 'package:yamt/features/calories/application/day_budget.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/calories/application/macro_goal_settings_controller.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/application/'
    'diary_day_dashboard_live_data_provider.dart';
import 'package:yamt/features/diary/data/diary_day_dashboard_cache_repository.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_day_dashboard_refresh_errors.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_state.dart';

export 'diary_day_dashboard_state.dart';

part 'diary_day_dashboard_controller.g.dart';

/// Shows and caches the render-ready diary dashboard for one day.
///
/// The live data loads again by itself when one of its inputs changes; this
/// controller shows what it delivers. When the macro goal settings change, it
/// shows the day again without loading again. During the first load attempt of
/// the daily TDEE, the saved copy stays instead of the live data, whose budget
/// is interim then.
@riverpod
class DiaryDayDashboardController extends _$DiaryDayDashboardController {
  @override
  DiaryDayDashboardState build(DateTime selectedDay) {
    final normalizedDay = normalizeLocalDay(selectedDay);
    // Without the data key every read is empty, so the live data would save
    // zeros over the last good numbers.
    final userId = ref.watch(userDataCipherProvider)?.uid;
    final preferences = ref.watch(appPreferencesProvider);
    final cacheRepository = ref.watch(diaryDayDashboardCacheRepositoryProvider);
    // A planned day may be today now, and then it gets its carryover.
    final today = ref.watch(diaryTodayProvider);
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

    // The budget failing is shown at once: the live data fails only after its
    // own retries, and shows no numbers from a budget that failed.
    ref.listen(calorieBudgetSettingsProvider, (previous, next) {
      if (next.hasError && !(previous?.hasError ?? false)) {
        state = DiaryDayDashboardState(
          data: null,
          isFromCache: false,
          isRefreshing: false,
          error: next.error,
        );
      }
    });

    if (userId != null) {
      final liveData = diaryDayDashboardLiveDataProvider(normalizedDay);
      // A widget that resumes can flush a provider in its build.
      void show(AsyncValue<DiaryDayDashboardLiveData> next) => unawaited(
        Future<void>.microtask(
          () => _show(
            next,
            day: normalizedDay,
            userId: userId,
            preferences: preferences,
            cacheRepository: cacheRepository,
          ),
        ),
      );
      // Started after the build in progress: a day that opens loads its week
      // overview from the server once, for edits from another device. The
      // listener also hears the value that is there already.
      unawaited(
        Future<void>.microtask(() {
          if (!ref.mounted) return;
          ref
            ..invalidate(calorieWeekOverviewForWindowProvider(normalizedDay))
            ..listen(liveData, (_, next) => show(next), fireImmediately: true)
            // The macro targets follow these settings, which load nothing
            // else again.
            ..listen(
              macroGoalSettingsControllerProvider,
              (_, _) => show(ref.read(liveData)),
            );
        }),
      );
    }

    return DiaryDayDashboardState(
      data: cachedData,
      isFromCache: cachedData != null,
      isRefreshing: true,
      error: null,
    );
  }

  /// Loads the inputs that failed again, and the daily TDEE when the budget
  /// failed. Completes when the live data has settled.
  Future<void> retry() async {
    final day = normalizeLocalDay(selectedDay);
    if (ref.read(calorieBudgetSettingsProvider).hasError) {
      retryDailyTdeeLoad(ref);
    }
    // Without the data key every read is empty.
    if (ref.read(userDataCipherProvider) == null) return;
    state = state.copyWith(isRefreshing: true, error: null);
    // A failed provider keeps its error until it is invalidated, and the live
    // data would read the week overview's again.
    ref
      ..invalidate(calorieWeekOverviewForWindowProvider(day))
      ..invalidate(diaryDayDashboardLiveDataProvider(day));
    // Held while waiting: without a listener the invalidated live data is
    // disposed mid-load and its future never completes.
    final reload = ref.listen(
      diaryDayDashboardLiveDataProvider(day).future,
      (_, _) {},
    );
    try {
      // The controller state shows a failure.
      await AsyncValue.guard(reload.read);
    } finally {
      reload.close();
    }
  }

  Future<void> _show(
    AsyncValue<DiaryDayDashboardLiveData> liveData, {
    required DateTime day,
    required String userId,
    required AppPreferences preferences,
    required DiaryDayDashboardCacheRepository cacheRepository,
  }) async {
    if (!ref.mounted) return;
    // The live data may use stored goals of a budget that failed since.
    final budget = ref.read(calorieBudgetSettingsProvider);
    if (budget.hasError && !budget.isLoading) {
      _showError(budget.error!);
      return;
    }
    // A shown error stays while the app retries a failed load on its own or
    // the budget still fails; any other new load shows the day loading.
    if (liveData.isLoading) {
      final keepsError = liveData.retrying || budget.hasError;
      state = keepsError
          ? state.copyWith(isRefreshing: true)
          : state.copyWith(isRefreshing: true, error: null);
      return;
    }
    if (liveData.hasError) {
      _showError(liveData.error!);
      return;
    }
    // The budget is interim while the daily TDEE loads. The live data loads
    // again when the daily TDEE has loaded or its first attempt failed.
    final tdeeLoad = liveData.requireValue.tdeeLoad;
    if (tdeeLoad == DailyTdeeLoad.firstAttempt && state.isFromCache) {
      ref.read(burnWeekLiveSyncProvider);
      return;
    }

    final snapshot = DiaryDayDashboardSnapshot.fromLiveData(
      liveData.requireValue,
      selectedDay: day,
      refreshedAt: ref.read(clockProvider)(),
      budget: resolveDayBudget(
        week: liveData.requireValue.weekOverview,
        nutrition: ref.read(dailyNutritionTargetResolverProvider),
      ),
    );
    state = DiaryDayDashboardState(
      data: DiaryDayDashboardData.fromSnapshot(
        snapshot,
        today: ref.read(diaryTodayProvider),
      ),
      isFromCache: false,
      isRefreshing: false,
      error: null,
    );

    // A day opened again would show a saved interim budget after the daily
    // TDEE failed.
    if (tdeeLoad == DailyTdeeLoad.done) {
      await cacheRepository.save(
        preferences: preferences,
        userId: userId,
        data: snapshot,
      );
      if (!ref.mounted) return;
    }
    ref.read(burnWeekLiveSyncProvider);
  }

  void _showError(Object error) {
    state = state.copyWith(
      isRefreshing: false,
      error: isDisposedDuringProviderLoad(error) ? null : error,
    );
  }
}
