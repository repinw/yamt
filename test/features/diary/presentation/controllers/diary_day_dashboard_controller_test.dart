import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/application/burn_week_live_sync_provider.dart';
import 'package:yamt/features/calories/application/burn_week_run_controller.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_provider.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_history_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/diary/data/diary_day_dashboard_cache_repository.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/diary_home_widget_summary_provider.dart';

import '../../../../helpers/auth_user_data_key_session.dart';
import '../../../../helpers/memory_app_preferences.dart';
import '../../../calories/support/fake_calories_repositories.dart';
import '../../../calories/support/fake_planned_entry_repository.dart';
import '../../support/diary_dashboard_test_support.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

void main() {
  const userId = 'user-1';
  final selectedDay = DateTime(2026, 5, 24);

  test(
    'reads cached dashboard synchronously then persists fresh data',
    () async {
      final preferences = MemoryAppPreferences();
      const cacheRepository = DiaryDayDashboardCacheRepository();
      final cachedData = diaryDashboardSnapshotForTest(
        selectedDay: selectedDay,
      );
      await cacheRepository.save(
        preferences: preferences,
        userId: userId,
        data: cachedData,
      );
      final logRepository = FakeCalorieLogRepository(
        initialEntries: [_entry(selectedDay, name: 'Fresh oats')],
      );
      addTearDown(logRepository.dispose);

      final container = _dashboardContainer(
        preferences: preferences,
        logRepository: logRepository,
        selectedDay: selectedDay,
        weekOverviewBuilder: () => diaryWeekOverviewForTest(
          selectedDay: selectedDay,
          dayTotals: const <double>[0, 0, 0, 0, 0, 0, 240],
          goalKcal: 2400,
        ),
      );
      addTearDown(container.dispose);

      final initial = container.read(
        diaryDayDashboardControllerProvider(selectedDay),
      );
      expect(initial.data, isNotNull);
      expect(initial.isFromCache, isTrue);
      expect(initial.isRefreshing, isTrue);

      final refreshed = await _waitForDashboardRefresh(container, selectedDay);
      final persisted = cacheRepository.readSync(
        preferences: preferences,
        userId: userId,
        day: selectedDay,
      );

      expect(refreshed.isFromCache, isFalse);
      expect(refreshed.isRefreshing, isFalse);
      expect(refreshed.data?.selectedDayEntries.single.name, 'Fresh oats');
      expect(persisted?.selectedDayEntries.single.name, 'Fresh oats');
    },
  );

  test('keeps cached dashboard visible when refresh fails', () async {
    final preferences = MemoryAppPreferences();
    const cacheRepository = DiaryDayDashboardCacheRepository();
    final cachedData = diaryDashboardSnapshotForTest(selectedDay: selectedDay);
    await cacheRepository.save(
      preferences: preferences,
      userId: userId,
      data: cachedData,
    );
    final logRepository = FakeCalorieLogRepository();
    addTearDown(logRepository.dispose);

    final container = _dashboardContainer(
      preferences: preferences,
      logRepository: logRepository,
      selectedDay: selectedDay,
      weekOverviewBuilder: () => throw StateError('week failed'),
    );
    addTearDown(container.dispose);

    container.read(diaryDayDashboardControllerProvider(selectedDay));

    final failed = await _waitForDashboardRefresh(container, selectedDay);

    expect(failed.data, isNotNull);
    expect(failed.isFromCache, isTrue);
    expect(failed.isRefreshing, isFalse);
    expect(failed.error, isA<StateError>());
  });

  test(
    'leaves the cached dashboard alone until the data key is ready',
    () async {
      final preferences = MemoryAppPreferences();
      const cacheRepository = DiaryDayDashboardCacheRepository();
      await cacheRepository.save(
        preferences: preferences,
        userId: userId,
        data: diaryDashboardSnapshotForTest(
          selectedDay: selectedDay,
          selectedDayEntries: [_entry(selectedDay, name: 'Cached oats')],
        ),
      );
      // Without the data key every read is empty.
      final logRepository = FakeCalorieLogRepository();
      addTearDown(logRepository.dispose);
      UserDataCipher? dataCipher;

      final container = _dashboardContainer(
        preferences: preferences,
        logRepository: logRepository,
        selectedDay: selectedDay,
        calendarNow: () => selectedDay.add(const Duration(hours: 12)),
        dataCipher: () => dataCipher,
        weekOverviewBuilder: () =>
            diaryWeekOverviewForTest(selectedDay: selectedDay),
      );
      addTearDown(container.dispose);
      String? cachedEntryName() => cacheRepository
          .readSync(preferences: preferences, userId: userId, day: selectedDay)
          ?.selectedDayEntries
          .singleOrNull
          ?.name;

      // The app starts the home widget sync during the splash, before the key.
      final summary = container.listen(
        diaryHomeWidgetSummaryProvider,
        (_, _) {},
      );
      addTearDown(summary.close);
      await pumpEventQueue();

      expect(summary.read(), isNull);
      expect(
        container.read(diaryDayDashboardControllerProvider(selectedDay).exists),
        isFalse,
      );
      expect(cachedEntryName(), 'Cached oats');

      dataCipher = testUserDataCipher;
      container.invalidate(userDataCipherProvider);

      expect(summary.read(), isNotNull);
      expect(
        container
            .read(diaryDayDashboardControllerProvider(selectedDay))
            .data
            ?.selectedDayEntries
            .single
            .name,
        'Cached oats',
      );
    },
  );

  test('does not refresh or save without the data key', () async {
    final preferences = MemoryAppPreferences();
    const cacheRepository = DiaryDayDashboardCacheRepository();
    await cacheRepository.save(
      preferences: preferences,
      userId: userId,
      data: diaryDashboardSnapshotForTest(
        selectedDay: selectedDay,
        selectedDayEntries: [_entry(selectedDay, name: 'Cached oats')],
      ),
    );
    final logRepository = FakeCalorieLogRepository();
    addTearDown(logRepository.dispose);
    var weekOverviewReads = 0;

    final container = _dashboardContainer(
      preferences: preferences,
      logRepository: logRepository,
      selectedDay: selectedDay,
      calendarNow: () => selectedDay.add(const Duration(hours: 12)),
      dataCipher: () => null,
      weekOverviewBuilder: () {
        weekOverviewReads += 1;
        return diaryWeekOverviewForTest(selectedDay: selectedDay);
      },
    );
    addTearDown(container.dispose);
    final dashboard = container.listen(
      diaryDayDashboardControllerProvider(selectedDay),
      (_, _) {},
    );
    addTearDown(dashboard.close);
    await container
        .read(diaryDayDashboardControllerProvider(selectedDay).notifier)
        .refreshAfterMutation();
    await pumpEventQueue();

    expect(weekOverviewReads, 0);
    expect(dashboard.read().data, isNull);
    expect(dashboard.read().isRefreshing, isTrue);
    expect(
      cacheRepository
          .readSync(preferences: preferences, userId: userId, day: selectedDay)
          ?.selectedDayEntries
          .single
          .name,
      'Cached oats',
    );
  });

  test(
    'refresh invalidates stale cached week overview before loading',
    () async {
      final preferences = MemoryAppPreferences();
      var weekOverview = _weekOverviewWithTodayExtraGoal(
        selectedDay: selectedDay,
        todayExtraGoalKcal: 0,
      );
      var weekOverviewReadCount = 0;
      final logRepository = FakeCalorieLogRepository();
      addTearDown(logRepository.dispose);

      final container = _dashboardContainer(
        preferences: preferences,
        logRepository: logRepository,
        selectedDay: selectedDay,
        weekOverviewBuilder: () {
          weekOverviewReadCount += 1;
          return weekOverview;
        },
      );
      addTearDown(container.dispose);

      await container.read(
        calorieWeekOverviewForWindowProvider(selectedDay).future,
      );
      weekOverview = _weekOverviewWithTodayExtraGoal(
        selectedDay: selectedDay,
        todayExtraGoalKcal: 674.25,
      );
      container.read(diaryDayDashboardControllerProvider(selectedDay));

      final refreshed = await _waitForDashboardRefresh(container, selectedDay);

      expect(weekOverviewReadCount, greaterThanOrEqualTo(2));
      expect(refreshed.data?.weekOverview.days.last.goalKcal, 2674.25);
    },
  );

  test(
    'queues one follow-up refresh when retry overlaps live refresh',
    () async {
      final preferences = MemoryAppPreferences();
      final logRepository = FakeCalorieLogRepository();
      final weekOverviewCompleter = Completer<CalorieWeekOverview>();
      final observer = _RecordingProviderObserver();
      var weekOverviewReadCount = 0;
      addTearDown(logRepository.dispose);

      final container = _dashboardContainer(
        preferences: preferences,
        logRepository: logRepository,
        selectedDay: selectedDay,
        observers: [observer],
        weekOverviewBuilder: () {
          weekOverviewReadCount += 1;
          return weekOverviewCompleter.future;
        },
      );
      addTearDown(container.dispose);

      final provider = diaryDayDashboardControllerProvider(selectedDay);
      final subscription = container.listen(
        provider,
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      await Future<void>.delayed(Duration.zero);

      final retryFuture = container.read(provider.notifier).retry();
      await Future<void>.delayed(Duration.zero);

      expect(weekOverviewReadCount, 1);

      weekOverviewCompleter.complete(
        diaryWeekOverviewForTest(selectedDay: selectedDay),
      );
      await retryFuture;
      final refreshed = await _waitForDashboardRefresh(container, selectedDay);

      expect(refreshed.isRefreshing, isFalse);
      expect(refreshed.error, isNull);
      expect(observer.failures, isEmpty);
      expect(weekOverviewReadCount, 2);
    },
  );

  test('mutation refresh performs settled follow-up refresh', () async {
    final preferences = MemoryAppPreferences();
    final logRepository = FakeCalorieLogRepository();
    var entryReadCount = 0;
    logRepository.onReadEntriesForDay = (day) async {
      entryReadCount += 1;
      if (entryReadCount < 3) {
        return const <CalorieEntry>[];
      }
      return [_entry(selectedDay, name: 'Settled oats')];
    };
    addTearDown(logRepository.dispose);

    final container = _dashboardContainer(
      preferences: preferences,
      logRepository: logRepository,
      selectedDay: selectedDay,
    );
    addTearDown(container.dispose);

    final provider = diaryDayDashboardControllerProvider(selectedDay);
    final subscription = container.listen(
      provider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    final initial = await _waitForDashboardRefresh(container, selectedDay);
    expect(initial.data?.selectedDayEntries, isEmpty);

    unawaited(container.read(provider.notifier).refreshAfterMutation());
    await Future<void>.delayed(const Duration(milliseconds: 800));

    final refreshed = container.read(provider);
    expect(entryReadCount, greaterThanOrEqualTo(3));
    expect(refreshed.data?.selectedDayEntries.single.name, 'Settled oats');
  });

  test('mutation refresh bypasses blocked initial refresh', () async {
    final preferences = MemoryAppPreferences();
    final logRepository = FakeCalorieLogRepository(
      initialEntries: [_entry(selectedDay, name: 'Mutation oats')],
    );
    final initialWeekOverviewCompleter = Completer<CalorieWeekOverview>();
    var weekOverviewReadCount = 0;
    addTearDown(logRepository.dispose);

    final container = _dashboardContainer(
      preferences: preferences,
      logRepository: logRepository,
      selectedDay: selectedDay,
      weekOverviewBuilder: () {
        weekOverviewReadCount += 1;
        if (weekOverviewReadCount == 1) {
          return initialWeekOverviewCompleter.future;
        }
        return diaryWeekOverviewForTest(
          selectedDay: selectedDay,
          dayTotals: const <double>[0, 0, 0, 0, 0, 0, 240],
        );
      },
    );
    addTearDown(container.dispose);

    final provider = diaryDayDashboardControllerProvider(selectedDay);
    final subscription = container.listen(
      provider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(provider).isRefreshing, isTrue);
    expect(weekOverviewReadCount, 1);

    unawaited(container.read(provider.notifier).refreshAfterMutation());
    final refreshed = await _waitForDashboardRefresh(container, selectedDay);

    expect(weekOverviewReadCount, 2);
    expect(refreshed.data?.selectedDayEntries.single.name, 'Mutation oats');

    initialWeekOverviewCompleter.complete(
      diaryWeekOverviewForTest(selectedDay: selectedDay),
    );
    await Future<void>.delayed(Duration.zero);

    expect(
      container.read(provider).data?.selectedDayEntries.single.name,
      'Mutation oats',
    );
  });

  test('reloads the day budget when rest day becomes training day', () async {
    final preferences = MemoryAppPreferences();
    final logRepository = FakeCalorieLogRepository();
    addTearDown(logRepository.dispose);

    final restDaySettings = CalorieGoalSettings.single(
      dailyKcalGoal: 2000,
      calculatorProfile: null,
      effectiveDate: DateTime(2026, 5),
    ).copyWith(trainingWeekdays: const <int>[], trainingDayKcalOffset: 300);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: restDaySettings,
    );

    final container = _dashboardContainer(
      preferences: preferences,
      logRepository: logRepository,
      selectedDay: selectedDay,
      settingsRepository: settingsRepository,
    );
    addTearDown(container.dispose);

    final provider = diaryDayDashboardControllerProvider(selectedDay);
    final subscription = container.listen(
      provider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    final restDay = await _waitForDashboardRefresh(container, selectedDay);
    expect(restDay.data?.weekOverview.days.last.goalKcal, 2000);
    final restDayCarbs = restDay.data?.nutritionBars.goals.carbs;
    expect(restDayCarbs, isNotNull);

    await container
        .read(calorieGoalControllerProvider.notifier)
        .toggleTrainingDay(selectedDay);
    final trainingDay = await _waitForDashboardGoalKcal(
      container,
      selectedDay,
      // A training day outside the plan gets one session more.
      2300,
    );

    expect(trainingDay.data?.weekOverview.days.last.goalKcal, 2300);
    // The macro row is what stayed stale on screen, so it is asserted too.
    expect(
      trainingDay.data?.nutritionBars.goals.carbs,
      greaterThan(restDayCarbs!),
    );
  });

  test('reloads when an earlier day of the week becomes a pause day', () async {
    final logRepository = FakeCalorieLogRepository();
    addTearDown(logRepository.dispose);
    final settingsRepository = FakeCalorieSettingsRepository(
      initialSettings: CalorieGoalSettings.single(
        dailyKcalGoal: 2000,
        calculatorProfile: null,
        effectiveDate: DateTime(2026, 5),
      ),
    );
    final container = _dashboardContainer(
      preferences: MemoryAppPreferences(),
      logRepository: logRepository,
      selectedDay: selectedDay,
      settingsRepository: settingsRepository,
    );
    addTearDown(container.dispose);
    final provider = diaryDayDashboardControllerProvider(selectedDay);
    final subscription = container.listen(
      provider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    await _waitForDashboardRefresh(container, selectedDay);
    // Two days back, so the whole week counts, not only the day before.
    bool dayBeforeIsPause() {
      final days = container.read(provider).data!.weekOverview.days;
      return days[days.length - 3].isPauseDay;
    }

    expect(dayBeforeIsPause(), isFalse);

    // The earlier days add up to this day's carryover, so this day reloads,
    // although its own budget stays the same.
    await container
        .read(calorieGoalControllerProvider.notifier)
        .setPauseDay(day: addLocalDays(selectedDay, -2), isPause: true);
    for (var i = 0; i < 40 && !dayBeforeIsPause(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    expect(dayBeforeIsPause(), isTrue);
  });

  test('reloads when the day turns from a plan into today', () async {
    final preferences = MemoryAppPreferences();
    final logRepository = FakeCalorieLogRepository();
    addTearDown(logRepository.dispose);
    var now = selectedDay.subtract(const Duration(hours: 12));
    var weekOverviewReadCount = 0;

    final container = _dashboardContainer(
      preferences: preferences,
      logRepository: logRepository,
      selectedDay: selectedDay,
      calendarNow: () => now,
      weekOverviewBuilder: () {
        weekOverviewReadCount += 1;
        return diaryWeekOverviewForTest(selectedDay: selectedDay);
      },
    );
    addTearDown(container.dispose);
    // The diary page keeps the calendar alive while it shows a day.
    final calendar = container.listen(
      diaryCalendarControllerProvider,
      (_, _) {},
    );
    addTearDown(calendar.close);

    final provider = diaryDayDashboardControllerProvider(selectedDay);
    final subscription = container.listen(
      provider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    await _waitForDashboardRefresh(container, selectedDay);
    expect(weekOverviewReadCount, 1);

    now = selectedDay.add(const Duration(hours: 8));
    container.read(diaryTodayProvider.notifier).refresh();
    await _waitForDashboardRefresh(container, selectedDay);

    expect(weekOverviewReadCount, 2);
  });

  test(
    'concurrent refreshAfterMutation calls share in-flight refresh',
    () async {
      final preferences = MemoryAppPreferences();
      final logRepository = FakeCalorieLogRepository(
        initialEntries: [_entry(selectedDay, name: 'Shared oats')],
      );
      final completer = Completer<CalorieWeekOverview>();
      var weekOverviewReadCount = 0;
      addTearDown(logRepository.dispose);

      final container = _dashboardContainer(
        preferences: preferences,
        logRepository: logRepository,
        selectedDay: selectedDay,
        weekOverviewBuilder: () {
          weekOverviewReadCount += 1;
          if (weekOverviewReadCount == 1) {
            return diaryWeekOverviewForTest(
              selectedDay: selectedDay,
              dayTotals: const <double>[0, 0, 0, 0, 0, 0, 240],
            );
          }
          return completer.future;
        },
      );
      addTearDown(container.dispose);

      final provider = diaryDayDashboardControllerProvider(selectedDay);
      final subscription = container.listen(
        provider,
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      await _waitForDashboardRefresh(container, selectedDay);
      expect(weekOverviewReadCount, 1);

      final first = container.read(provider.notifier).refreshAfterMutation();
      final second = container.read(provider.notifier).refreshAfterMutation();

      expect(weekOverviewReadCount, 2);

      completer.complete(diaryWeekOverviewForTest(selectedDay: selectedDay));

      await Future.wait([first, second]);
      expect(weekOverviewReadCount, 2);
      expect(
        container.read(provider).data?.selectedDayEntries.single.name,
        'Shared oats',
      );
    },
  );

  test('a refresh fails when the budget failed after the live data', () async {
    final logRepository = FakeCalorieLogRepository();
    addTearDown(logRepository.dispose);
    final budgetError = StateError('daily TDEE failed');
    final container = _dashboardContainer(
      preferences: MemoryAppPreferences(),
      logRepository: logRepository,
      selectedDay: selectedDay,
      weekOverviewBuilder: () =>
          diaryWeekOverviewForTest(selectedDay: selectedDay),
      extraOverrides: [
        calorieBudgetSettingsProvider.overrideWith((ref) async {
          await Future<void>.delayed(const Duration(milliseconds: 30));
          throw budgetError;
        }),
      ],
    );
    addTearDown(container.dispose);

    final provider = diaryDayDashboardControllerProvider(selectedDay);
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);

    final failed = await _waitForDashboardRefresh(container, selectedDay);

    expect(failed.isRefreshing, isFalse);
    expect(failed.error, same(budgetError));
    expect(failed.data, isNull);
  });

  test(
    'a goal that starts beyond the shown days reaches the dashboard',
    () async {
      final logRepository = FakeCalorieLogRepository();
      addTearDown(logRepository.dispose);
      final settingsRepository = FakeCalorieSettingsRepository(
        initialSettings: CalorieGoalSettings.single(
          dailyKcalGoal: 2000,
          calculatorProfile: null,
          effectiveDate: DateTime(2026, 5),
        ),
      );
      final container = _dashboardContainer(
        preferences: MemoryAppPreferences(),
        logRepository: logRepository,
        selectedDay: selectedDay,
        settingsRepository: settingsRepository,
        calendarNow: () => selectedDay.add(const Duration(hours: 12)),
      );
      addTearDown(container.dispose);
      final provider = diaryDayDashboardControllerProvider(selectedDay);
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      final initial = await _waitForDashboardRefresh(container, selectedDay);
      expect(initial.data?.weekOverview.nextGoalStartDate, isNull);

      // Twenty days ahead: no goal, training or pause signature of the days
      // around the selected day changes, but the overview names the start.
      final start = addLocalDays(selectedDay, 20);
      await container
          .read(calorieGoalControllerProvider.notifier)
          .updateSettings(
            (settings) => settings.copyWith(
              goalHistory: [
                ...settings.goalHistory,
                CalorieGoalHistoryEntry(
                  dailyKcalGoal: 1800,
                  calculatorProfile: null,
                  effectiveDate: start,
                  changedAt: selectedDay,
                ),
              ],
            ),
          );
      for (var i = 0; i < 40; i++) {
        if (container.read(provider).data?.weekOverview.nextGoalStartDate !=
            null) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }

      expect(
        container.read(provider).data?.weekOverview.nextGoalStartDate,
        start,
      );
    },
  );

  test('a restarted run reaches the open day', () async {
    final logRepository = FakeCalorieLogRepository();
    addTearDown(logRepository.dispose);
    final container = _dashboardContainer(
      preferences: MemoryAppPreferences(),
      logRepository: logRepository,
      selectedDay: selectedDay,
      calendarNow: () => selectedDay.add(const Duration(hours: 12)),
    );
    addTearDown(container.dispose);
    final provider = diaryDayDashboardControllerProvider(selectedDay);
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);
    final initial = await _waitForDashboardRefresh(container, selectedDay);
    expect(initial.data?.runState.currentWeekStartDayKey, isNull);

    // What the live sync does after a goal that starts later.
    final restartKey = localDayKey(addLocalDays(selectedDay, 5));
    (container.read(
      burnWeekRunControllerProvider.notifier,
    ) as _FakeBurnWeekRunController).store(
      const BurnWeekRunState.initial().copyWith(
        currentWeekStartDayKey: restartKey,
      ),
    );
    for (var i = 0; i < 40; i++) {
      if (container.read(provider).data?.runState.currentWeekStartDayKey ==
          restartKey) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    expect(
      container.read(provider).data?.runState.currentWeekStartDayKey,
      restartKey,
    );
  });
}

ProviderContainer _dashboardContainer({
  required AppPreferences preferences,
  required FakeCalorieLogRepository logRepository,
  required DateTime selectedDay,
  FutureOr<CalorieWeekOverview> Function()? weekOverviewBuilder,
  FakeCalorieSettingsRepository? settingsRepository,
  List<ProviderObserver> observers = const <ProviderObserver>[],
  DateTime Function()? calendarNow,
  UserDataCipher? Function()? dataCipher,
  List<Override> extraOverrides = const <Override>[],
}) {
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);

  return ProviderContainer(
    observers: observers,
    overrides: [
      appPreferencesProvider.overrideWithValue(preferences),
      calorieSettingsRepositoryProvider.overrideWithValue(
        settingsRepository ?? FakeCalorieSettingsRepository(),
      ),
      authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(user)),
      firebaseAuthProvider.overrideWithValue(auth),
      burnWeekLiveSyncProvider.overrideWith((ref) => null),
      burnWeekRunControllerProvider.overrideWith(
        () => _FakeBurnWeekRunController(const BurnWeekRunState.initial()),
      ),
      calorieLogRepositoryProvider.overrideWithValue(logRepository),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      if (calendarNow != null) clockProvider.overrideWithValue(calendarNow),
      userDataCipherProvider.overrideWith(
        (ref) => dataCipher == null ? testUserDataCipher : dataCipher(),
      ),
      // Without a builder the real week overview pipeline runs, which is what
      // day type changes have to flow through.
      if (weekOverviewBuilder != null)
        calorieWeekOverviewForWindowProvider(selectedDay)
            .overrideWith((ref) => weekOverviewBuilder()),
      ...extraOverrides,
    ],
  );
}

final class _RecordingProviderObserver extends ProviderObserver {
  final failures = <Object>[];

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    failures.add(error);
  }
}

CalorieWeekOverview _weekOverviewWithTodayExtraGoal({
  required DateTime selectedDay,
  required double todayExtraGoalKcal,
}) {
  final normalizedDay = normalizeLocalDay(selectedDay);
  final days = [
    for (var offset = 6; offset >= 0; offset -= 1)
      CalorieWeekDayOverview(
        date: addLocalDays(normalizedDay, -offset),
        totalKcal: 0,
        goalKcal: offset == 0 ? 2000 + todayExtraGoalKcal : 2000,
        baseGoalKcal: 2000,
        entryCount: 0,
      ),
  ];
  return CalorieWeekOverview(
    isPreviousDayClosed: false,
    days: days,
    totalConsumedKcal: 0,
    totalGoalKcal: days.fold<double>(0, (sum, day) => sum + day.goalKcal),
    remainingKcal: days.fold<double>(0, (sum, day) => sum + day.goalKcal),
    balanceStartDate: addLocalDays(normalizedDay, -6),
    carryoverBeforeTodayKcal: 0,
    todayFlexibleGoalKcal: 2000 + todayExtraGoalKcal,
    goalStartsInFuture: false,
    nextGoalStartDate: null,
    futureGoalKcal: null,
  );
}

Future<DiaryDayDashboardState> _waitForDashboardRefresh(
  ProviderContainer container,
  DateTime selectedDay,
) async {
  final provider = diaryDayDashboardControllerProvider(selectedDay);
  final current = container.read(provider);
  if (!current.isRefreshing) {
    return current;
  }

  final completer = Completer<DiaryDayDashboardState>();
  final subscription = container.listen(provider, (previous, next) {
    if (!next.isRefreshing && !completer.isCompleted) {
      completer.complete(next);
    }
  });
  try {
    return await completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () => container.read(provider),
    );
  } finally {
    subscription.close();
  }
}

/// Waits until the dashboard of [selectedDay] reports [goalKcal].
///
/// Waiting on a value instead of a delay keeps the goal change deterministic:
/// the reload runs through several providers before it reaches the dashboard.
Future<DiaryDayDashboardState> _waitForDashboardGoalKcal(
  ProviderContainer container,
  DateTime selectedDay,
  double goalKcal,
) async {
  final provider = diaryDayDashboardControllerProvider(selectedDay);
  bool hasGoalKcal(DiaryDayDashboardState state) =>
      state.data?.weekOverview.days.last.goalKcal == goalKcal;

  final current = container.read(provider);
  if (hasGoalKcal(current)) {
    return current;
  }

  final completer = Completer<DiaryDayDashboardState>();
  final subscription = container.listen(provider, (previous, next) {
    if (hasGoalKcal(next) && !completer.isCompleted) {
      completer.complete(next);
    }
  });
  try {
    return await completer.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () => container.read(provider),
    );
  } finally {
    subscription.close();
  }
}

CalorieEntry _entry(DateTime selectedDay, {required String name}) {
  return CalorieEntry.create(
    id: 'entry-1',
    userId: 'user-1',
    name: name,
    mealType: MealType.breakfast,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 240,
    per100Protein: 12,
    per100Carbs: 36,
    per100Fat: 8,
    loggedAt: selectedDay.add(const Duration(hours: 8)),
    createdAt: selectedDay.add(const Duration(hours: 8)),
    updatedAt: selectedDay.add(const Duration(hours: 8)),
  );
}

class _FakeBurnWeekRunController extends BurnWeekRunController {
  new(this.initialState);

  final BurnWeekRunState initialState;

  @override
  Future<BurnWeekRunState> build() async => initialState;

  /// Stores [next] as a run write would.
  void store(BurnWeekRunState next) {
    state = AsyncData(next);
  }
}
