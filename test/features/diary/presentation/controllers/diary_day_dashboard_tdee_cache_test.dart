// The dashboard cache while the daily TDEE goal offsets load: no snapshot is
// saved on the interim budget, and the final budget is saved once it stands,
// also when the offsets leave the day's goals unchanged.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  late MemoryAppPreferences preferences;
  late Completer<Map<String, double>> offsets;
  late ProviderContainer container;

  setUp(() {
    preferences = MemoryAppPreferences();
    offsets = Completer<Map<String, double>>();
    final logRepository = FakeCalorieLogRepository();
    addTearDown(logRepository.dispose);
    final auth = _MockFirebaseAuth();
    final user = _MockUser();
    when(() => user.uid).thenReturn(userId);
    when(() => auth.currentUser).thenReturn(user);
    container = ProviderContainer(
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
        // The offsets load until the test completes them; the settings they
        // belong to are the stored ones.
        goalTdeeOffsetsByDayProvider.overrideWith((ref) async {
          final settings = await ref.watch(
            calorieGoalControllerProvider.future,
          );
          return GoalTdeeOffsets(
            settings: settings,
            byDay: await offsets.future,
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      diaryDayDashboardControllerProvider(selectedDay),
      (_, _) {},
    );
    addTearDown(subscription.close);
  });

  double? savedGoalKcal() => cacheRepository
      .readSync(preferences: preferences, userId: userId, day: selectedDay)
      ?.goalKcal;

  Future<void> settle() async {
    for (var i = 0; i < 10; i += 1) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  Future<void> firstRefreshDone() async {
    await settle();
    expect(
      container.read(diaryDayDashboardControllerProvider(selectedDay)),
      isA<DiaryDayDashboardState>()
          .having((s) => s.isRefreshing, 'isRefreshing', isFalse)
          .having((s) => s.data, 'data', isNotNull),
    );
  }

  test('saves no snapshot while the goal offsets load', () async {
    await firstRefreshDone();

    expect(savedGoalKcal(), isNull);
  });

  test('saves no snapshot when the goal offsets then fail', () async {
    await firstRefreshDone();

    offsets.completeError(StateError('offsets failed'));
    await settle();

    expect(savedGoalKcal(), isNull);
  });

  test(
    'saves the snapshot when the offsets load without changing the goals',
    () async {
      await firstRefreshDone();
      expect(savedGoalKcal(), isNull);

      offsets.complete(const <String, double>{});
      await settle();

      expect(savedGoalKcal(), 2000);
    },
  );

  test('saves the final goal when the offsets change the day goal', () async {
    await firstRefreshDone();
    expect(savedGoalKcal(), isNull);

    offsets.complete({localDayKey(selectedDay): 300});
    await settle();

    expect(savedGoalKcal(), 2300);
  });
}
