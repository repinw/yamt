// Live data that was built while the first load attempt of the daily TDEE
// was still open (so on the stored goals) can reach the controller after the
// offsets have loaded. It is not saved as the final day, and it does not
// replace the phone's saved copy (K151).
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/application/burn_week_live_sync_provider.dart';
import 'package:yamt/features/calories/application/burn_week_run_controller.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_live_data_provider.dart';
import 'package:yamt/features/diary/data/diary_day_dashboard_cache_repository.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';

import '../../../../helpers/auth_user_data_key_session.dart';
import '../../../../helpers/memory_app_preferences.dart';
import '../../../calories/support/fake_calories_repositories.dart';
import '../../../calories/support/fake_planned_entry_repository.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

class _FakeBurnWeekRunController extends BurnWeekRunController {
  @override
  Future<BurnWeekRunState> build() async => const BurnWeekRunState.initial();
}

void main() {
  const userId = 'user-1';
  const cacheRepository = DiaryDayDashboardCacheRepository();
  final selectedDay = DateTime(2026, 5, 24);
  final dayKey = localDayKey(selectedDay);

  /// A container on [preferences] whose daily TDEE loads [offsets].
  ProviderContainer containerOf(
    AppPreferences preferences,
    Future<Map<String, double>> offsets, {
    List<Override> more = const [],
  }) {
    final logRepository = FakeCalorieLogRepository();
    addTearDown(logRepository.dispose);
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    when(() => user.uid).thenReturn(userId);
    when(() => auth.currentUser).thenReturn(user);
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        calorieSettingsRepositoryProvider.overrideWithValue(
          FakeCalorieSettingsRepository(
            initialSettings: CalorieGoalSettings.single(
              dailyKcalGoal: 2000,
              calculatorProfile: null,
              effectiveDate: DateTime(2026, 5),
            ),
          ),
        ),
        authStateChangesProvider.overrideWith(
          (ref) => Stream<User?>.value(user),
        ),
        firebaseAuthProvider.overrideWithValue(auth),
        burnWeekLiveSyncProvider.overrideWith((ref) => null),
        burnWeekRunControllerProvider.overrideWith(
          _FakeBurnWeekRunController.new,
        ),
        calorieLogRepositoryProvider.overrideWithValue(logRepository),
        plannedEntryRepositoryProvider.overrideWithValue(
          FakePlannedEntryRepository(),
        ),
        userDataCipherProvider.overrideWith((ref) => testUserDataCipher),
        goalTdeeOffsetsByDayProvider.overrideWith((ref) async {
          final settings = await ref.watch(
            calorieGoalControllerProvider.future,
          );
          return GoalTdeeOffsets(settings: settings, byDay: await offsets);
        }),
        ...more,
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> settle() async {
    for (var i = 0; i < 10; i += 1) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  Map<String, dynamic>? savedCopy(AppPreferences preferences) => cacheRepository
      .readSync(preferences: preferences, userId: userId, day: selectedDay)
      ?.toJson();

  /// Live data of the day as the first load attempt builds it: the offsets
  /// still load, so the budget stands on the stored goals.
  Future<DiaryDayDashboardLiveData> staleLiveData() async {
    final loading = containerOf(
      MemoryAppPreferences(),
      Completer<Map<String, double>>().future,
    );
    final data = await loading.read(
      diaryDayDashboardLiveDataProvider(selectedDay).future,
    );
    expect(data.tdeeLoad, DailyTdeeLoad.firstAttempt, reason: 'setup');
    return data;
  }

  test('stale live data of the first attempt is not saved as the final '
      'day', () async {
    final stale = await staleLiveData();
    final preferences = MemoryAppPreferences();
    final container = containerOf(
      preferences,
      Future.value({dayKey: 300}),
      more: [
        diaryDayDashboardLiveDataProvider(selectedDay)
            .overrideWith((ref) async => stale),
      ],
    );
    final subscription = container.listen(
      diaryDayDashboardControllerProvider(selectedDay),
      (_, _) {},
    );
    addTearDown(subscription.close);

    await settle();

    expect(
      container.read(diaryDayDashboardControllerProvider(selectedDay)).data,
      isNotNull,
      reason: 'the interim day shows, it is only not saved',
    );
    expect(savedCopy(preferences), isNull);
  });

  test('stale live data of the first attempt does not replace the saved '
      'copy', () async {
    final stale = await staleLiveData();
    final preferences = MemoryAppPreferences();
    // The earlier run: the offsets load, the final day (2.300) is saved.
    final earlier = containerOf(preferences, Future.value({dayKey: 300}));
    final earlierSubscription = earlier.listen(
      diaryDayDashboardControllerProvider(selectedDay),
      (_, _) {},
    );
    await settle();
    final copy = savedCopy(preferences);
    expect(copy, isNotNull, reason: 'setup: the earlier run saved its copy');
    earlierSubscription.close();
    earlier.dispose();

    final container = containerOf(
      preferences,
      Future.value({dayKey: 300}),
      more: [
        diaryDayDashboardLiveDataProvider(selectedDay)
            .overrideWith((ref) async => stale),
      ],
    );
    final subscription = container.listen(
      diaryDayDashboardControllerProvider(selectedDay),
      (_, _) {},
    );
    addTearDown(subscription.close);
    final fromCopy = container
        .read(diaryDayDashboardControllerProvider(selectedDay))
        .data;
    expect(fromCopy, isNotNull, reason: 'setup: the copy shows at the start');

    await settle();

    final state = container.read(
      diaryDayDashboardControllerProvider(selectedDay),
    );
    expect(state.isFromCache, isTrue, reason: 'still the saved copy');
    expect(state.data, same(fromCopy));
    expect(savedCopy(preferences), copy);
  });
}
