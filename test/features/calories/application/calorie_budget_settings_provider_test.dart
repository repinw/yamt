import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_history.dart';
import 'package:yamt/features/calories/domain/calorie_goal_source.dart';
import 'package:yamt/features/calories/domain/calorie_goal_weekly_check_in_snapshot.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/features/health/data/'
    'manual_health_weight_repository_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';

import '../support/fake_calories_repositories.dart';

const _notReadyStatus = HealthConnectionStatus(
  platform: HealthPlatform.android,
  healthConnectAvailability: HealthConnectAvailability.available,
  permissionState: HealthPermissionState.notGranted,
  historyAccess: HealthHistoryAccess.notGranted,
);

CalorieEntry _entry(String id, DateTime day, double kcal) {
  final loggedAt = day.add(const Duration(hours: 12));
  return CalorieEntry.create(
    id: id,
    userId: 'user-1',
    name: 'Item $id',
    mealType: MealType.lunch,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: kcal,
    per100Protein: 10,
    per100Carbs: 5,
    per100Fat: 2,
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
}

void main() {
  final goalStart = DateTime(2026, 4, 8);
  final today = addLocalDays(goalStart, 16);

  CalorieGoalSettings settingsWithCheckIns() {
    var settings = CalorieGoalSettings.single(
      dailyKcalGoal: 2400,
      calculatorProfile: null,
      effectiveDate: goalStart,
    );
    for (final week in [0, 1]) {
      final windowStart = addLocalDays(goalStart, 7 * week);
      settings = settings.applyGoalChange(
        changedAt: addLocalDays(windowStart, 7),
        dailyKcalGoal: 2400,
        calculatorProfile: null,
        source: CalorieGoalSource.weeklyCheckIn,
        weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
          windowStartDate: windowStart,
          windowEndDate: addLocalDays(windowStart, 6),
          trendWeightChangePerDay: 0,
          calculatedTdeeKcal: 2500,
          lowConfidence: false,
        ),
      );
    }
    return settings;
  }

  late FakeCalorieLogRepository logRepository;
  late ProviderContainer container;

  setUp(() {
    logRepository = FakeCalorieLogRepository(
      initialEntries: [
        for (var day = 0; day < 16; day++)
          _entry('entry-$day', addLocalDays(goalStart, day), 2500),
      ],
    );
    container = ProviderContainer(
      // Like ProviderContainer.defaultRetry: an Exception is retried, an
      // Error or ProviderException never; the delay is short so a failure
      // shows at once.
      retry: (count, error) => ProviderContainer.defaultRetry(
        count,
        error,
        maxRetries: 3,
        minDelay: const Duration(milliseconds: 30),
        maxDelay: const Duration(milliseconds: 30),
      ),
      overrides: [
        clockProvider.overrideWith(
          (ref) =>
              () => today,
        ),
        calorieLogRepositoryProvider.overrideWithValue(logRepository),
        calorieSettingsRepositoryProvider.overrideWithValue(
          FakeCalorieSettingsRepository(
            initialSettings: settingsWithCheckIns(),
          ),
        ),
        healthConnectionServiceProvider.overrideWith(
          (ref) => FakeHealthConnectionService(_notReadyStatus),
        ),
        manualHealthWeightRepositoryProvider.overrideWith(
          (ref) => FakeManualHealthWeightRepository([
            for (var day = 0; day < 16; day++)
              ManualHealthWeightEntry(
                day: addLocalDays(goalStart, day),
                weightKg: 80,
              ),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(logRepository.dispose);
  });

  Future<Map<String, double>> offsets() async {
    await container.read(goalTdeeOffsetsByDayProvider.future);
    await pumpEventQueue();
    return (await container.read(goalTdeeOffsetsByDayProvider.future)).byDay;
  }

  test('moves each counting day with the daily TDEE', () async {
    container.listen(calorieBudgetSettingsProvider, (_, _) {});
    final offsetsByDay = await offsets();
    final budget = await container.read(calorieBudgetSettingsProvider.future);
    final stored = settingsWithCheckIns();

    // The first week rests on a goal without check-in or profile; the
    // finished second week keeps its offsets.
    expect(offsetsByDay.keys, [
      for (var day = 7; day <= 20; day++)
        localDayKey(addLocalDays(goalStart, day)),
    ]);
    for (var day = 0; day <= 20; day++) {
      final date = addLocalDays(goalStart, day);
      expect(
        budget.goalKcalForDay(date),
        closeTo(
          stored.goalKcalForDay(date) + (offsetsByDay[localDayKey(date)] ?? 0),
          1e-9,
        ),
      );
    }
  });

  test('recomputes when an entry of the running week changes', () async {
    container.listen(calorieBudgetSettingsProvider, (_, _) {});
    final before = (await offsets())[localDayKey(today)]!;

    await logRepository.saveEntry(
      _entry('extra', previousLocalDay(today), 1500),
    );
    final after = (await offsets())[localDayKey(today)]!;

    expect(after, greaterThan(before));
  });

  group('daily TDEE load', () {
    final storedGoals = settingsWithCheckIns();

    Future<ProviderSubscription<AsyncValue<CalorieGoalSettings>>> listenBudget(
      List<AsyncValue<CalorieGoalSettings>> states,
    ) async {
      return container.listen(
        calorieBudgetSettingsProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );
    }

    // The stored goals stand until the offsets fail, so the failure follows.
    Future<void> untilError(
      List<AsyncValue<CalorieGoalSettings>> states,
    ) async {
      for (var i = 0; i < 50 && !states.any((state) => state.hasError); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await pumpEventQueue();
      }
      expect(states.any((state) => state.hasError), isTrue);
    }

    test('fails when the daily TDEE fails to load', () async {
      logRepository.onWatchEntriesFrom = (_) =>
          Stream<List<CalorieEntry>>.error(Exception('entries failed'));
      final states = <AsyncValue<CalorieGoalSettings>>[];
      final subscription = await listenBudget(states);
      addTearDown(subscription.close);

      await untilError(states);
      expect(states.last.hasError, isTrue);
    });

    test('keeps the stored goals while the daily TDEE loads', () async {
      final never = StreamController<List<CalorieEntry>>();
      addTearDown(never.close);
      logRepository.onWatchEntriesFrom = (_) => never.stream;
      final states = <AsyncValue<CalorieGoalSettings>>[];
      final subscription = await listenBudget(states);
      addTearDown(subscription.close);

      final budget = await container.read(calorieBudgetSettingsProvider.future);
      await pumpEventQueue();

      expect(budget.goalKcalForDay(today), storedGoals.goalKcalForDay(today));
      expect(states.where((state) => state.hasError), isEmpty);
    });

    test('stays failed while the daily TDEE retries after an error', () async {
      var reads = 0;
      logRepository.onWatchEntriesFrom = (_) {
        reads++;
        return Stream<List<CalorieEntry>>.error(Exception('entries failed'));
      };
      final states = <AsyncValue<CalorieGoalSettings>>[];
      final subscription = await listenBudget(states);
      addTearDown(subscription.close);

      await untilError(states);
      // Let the retries of the offsets run.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await pumpEventQueue();

      expect(reads, greaterThan(1), reason: 'the entries load was retried');
      // After the first error the budget never falls back to stored goals.
      final firstError = states.indexWhere((state) => state.hasError);
      expect(
        states.skip(firstError).where((state) => !state.hasError),
        isEmpty,
      );
      expect(container.read(calorieBudgetSettingsProvider).hasError, isTrue);
    });
  });
}
