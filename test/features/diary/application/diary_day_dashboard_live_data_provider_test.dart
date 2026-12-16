import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/application/burn_week_run_controller.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/diary/application/'
    'diary_day_dashboard_live_data_provider.dart';

import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';

final _noGoalOffsets = GoalTdeeOffsets(
  settings: CalorieGoalSettings.single(
    dailyKcalGoal: 2000,
    calculatorProfile: null,
    effectiveDate: DateTime(2026, 4),
  ),
  byDay: const {},
);

void main() {
  test('combines week overview, run state, and selected day entries', () async {
    final selectedDay = DateTime(2026, 4, 27, 18);
    final normalizedDay = normalizeLocalDay(selectedDay);
    final weekOverview = _weekOverview(selectedDay: normalizedDay);
    final entries = <CalorieEntry>[_entry(id: 'breakfast', day: normalizedDay)];
    final runState = const BurnWeekRunState.initial().copyWith(
      currentWeekStartDayKey: localDayKey(normalizedDay),
      runWeekNumber: 3,
    );
    DateTime? readDay;
    final repository = FakeCalorieLogRepository()
      ..onReadEntriesForDay = (day) async {
        readDay = day;
        return entries;
      };
    final container = ProviderContainer(
      overrides: [
        calorieLogRepositoryProvider.overrideWithValue(repository),
        plannedEntryRepositoryProvider.overrideWithValue(
          FakePlannedEntryRepository(),
        ),
        calorieWeekOverviewForWindowProvider(normalizedDay)
            .overrideWith((ref) => weekOverview),
        burnWeekRunControllerProvider.overrideWith(
          () => _FakeBurnWeekRunController(runState),
        ),
      ],
    );
    addTearDown(repository.dispose);
    addTearDown(container.dispose);

    final data = await container.read(
      diaryDayDashboardLiveDataProvider(selectedDay).future,
    );

    expect(readDay, normalizedDay);
    expect(data.weekOverview, same(weekOverview));
    expect(data.runState, same(runState));
    expect(data.selectedDayEntries, same(entries));
    expect(data.selectedDayOverview, same(weekOverview.days.last));
  });

  test('keeps read future alive while week overview loads', () async {
    final selectedDay = DateTime(2026, 4, 27, 18);
    final normalizedDay = normalizeLocalDay(selectedDay);
    final completions = <Completer<CalorieWeekOverview>>[];
    final observer = _RecordingProviderObserver();
    final repository = FakeCalorieLogRepository();
    final container = ProviderContainer(
      observers: [observer],
      overrides: [
        calorieLogRepositoryProvider.overrideWithValue(repository),
        plannedEntryRepositoryProvider.overrideWithValue(
          FakePlannedEntryRepository(),
        ),
        goalTdeeOffsetsByDayProvider.overrideWith(
          (ref) async => _noGoalOffsets,
        ),
        calorieWeekOverviewForWindowProvider(normalizedDay).overrideWith((ref) {
          final completer = Completer<CalorieWeekOverview>();
          completions.add(completer);
          return completer.future;
        }),
        burnWeekRunControllerProvider.overrideWith(
          () => _FakeBurnWeekRunController(const BurnWeekRunState.initial()),
        ),
      ],
    );
    addTearDown(repository.dispose);
    addTearDown(container.dispose);

    // Loading the offsets later builds the live data again, as intended.
    final offsets = container.listen(
      goalTdeeOffsetsByDayProvider.future,
      (_, _) {},
    );
    addTearDown(offsets.close);
    await offsets.read();
    final dataFuture = container.read(
      diaryDayDashboardLiveDataProvider(selectedDay).future,
    );
    await container.pump();

    expect(completions, hasLength(1));
    expect(observer.failures, isEmpty);

    final weekOverview = _weekOverview(selectedDay: normalizedDay);
    completions.single.complete(weekOverview);
    final data = await dataFuture.timeout(const Duration(seconds: 1));

    expect(data.weekOverview, same(weekOverview));
    expect(observer.failures, isEmpty);
  });

  test(
    'a failed day read fails the live data without an unhandled error',
    () async {
      final selectedDay = DateTime(2026, 4, 27, 18);
      final normalizedDay = normalizeLocalDay(selectedDay);
      final weekOverview = Completer<CalorieWeekOverview>();
      final repository = FakeCalorieLogRepository()
        ..onReadEntriesForDay = (_) async =>
            throw StateError('day read failed');
      final container = ProviderContainer(
        overrides: [
          calorieLogRepositoryProvider.overrideWithValue(repository),
          plannedEntryRepositoryProvider.overrideWithValue(
            FakePlannedEntryRepository(),
          ),
          goalTdeeOffsetsByDayProvider.overrideWith(
            (ref) async => _noGoalOffsets,
          ),
          calorieWeekOverviewForWindowProvider(normalizedDay)
              .overrideWith((ref) => weekOverview.future),
          burnWeekRunControllerProvider.overrideWith(
            () => _FakeBurnWeekRunController(const BurnWeekRunState.initial()),
          ),
        ],
      );
      addTearDown(repository.dispose);
      addTearDown(container.dispose);

      // Loading the offsets later builds the live data again, as intended.
      final offsets = container.listen(
        goalTdeeOffsetsByDayProvider.future,
        (_, _) {},
      );
      addTearDown(offsets.close);
      await offsets.read();
      final dataFuture = container.read(
        diaryDayDashboardLiveDataProvider(selectedDay).future,
      );
      await container.pump();
      weekOverview.complete(_weekOverview(selectedDay: normalizedDay));

      await expectLater(dataFuture, throwsA(isA<StateError>()));
    },
  );

  group('plans', () {
    final selectedDay = DateTime(2026, 4, 28);
    final eaten = _entry(id: 'eaten', day: selectedDay);
    final plan = _entry(id: 'plan', day: selectedDay);

    Future<DiaryDayDashboardLiveData> load({bool plansFail = false}) async {
      final repository = FakeCalorieLogRepository()
        ..onReadEntriesForDay = (_) async => [eaten];
      addTearDown(repository.dispose);
      final container = ProviderContainer(
        overrides: [
          calorieLogRepositoryProvider.overrideWithValue(repository),
          plannedEntryRepositoryProvider.overrideWithValue(
            FakePlannedEntryRepository(plans: [plan])
              ..loadShouldFail = plansFail,
          ),
          calorieWeekOverviewForWindowProvider(selectedDay)
              .overrideWith((ref) => _weekOverview(selectedDay: selectedDay)),
          burnWeekRunControllerProvider.overrideWith(
            () => _FakeBurnWeekRunController(const BurnWeekRunState.initial()),
          ),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        diaryDayDashboardLiveDataProvider(selectedDay).future,
        (_, _) {},
      );
      addTearDown(subscription.close);
      return await subscription.read();
    }

    test('loads the eaten food and the plans of the day', () async {
      final data = await load();

      expect(data.selectedDayEntries, [eaten]);
      expect(data.plannedEntries, [plan]);
    });

    test('a failed plan read fails the live data', () async {
      await expectLater(load(plansFail: true), throwsA(isA<StateError>()));
    });
  });
}

class _FakeBurnWeekRunController extends BurnWeekRunController {
  new(this.runState);

  final BurnWeekRunState runState;

  @override
  Future<BurnWeekRunState> build() async {
    return runState;
  }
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

CalorieWeekOverview _weekOverview({required DateTime selectedDay}) {
  final days = [
    for (var offset = 6; offset >= 0; offset -= 1)
      CalorieWeekDayOverview(
        date: addLocalDays(selectedDay, -offset),
        totalKcal: (100 + offset).toDouble(),
        goalKcal: 2200,
        entryCount: offset == 0 ? 1 : 0,
      ),
  ];
  return CalorieWeekOverview(
    isPreviousDayClosed: false,
    days: days,
    totalConsumedKcal: days.fold<double>(0, (sum, day) => sum + day.totalKcal),
    totalGoalKcal: days.fold<double>(0, (sum, day) => sum + day.goalKcal),
    remainingKcal: 14700,
    balanceStartDate: days.first.date,
    carryoverBeforeTodayKcal: 50,
    todayFlexibleGoalKcal: 2250,
    goalStartsInFuture: false,
    nextGoalStartDate: null,
    futureGoalKcal: null,
  );
}

CalorieEntry _entry({required String id, required DateTime day}) {
  final loggedAt = day.add(const Duration(hours: 8));
  return CalorieEntry(
    isQuickEntry: false,
    id: id,
    userId: 'user-1',
    name: id,
    mealType: MealType.breakfast,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 120,
    per100Protein: 6,
    per100Carbs: 18,
    per100Fat: 3,
    totalKcal: 120,
    totalProtein: 6,
    totalCarbs: 18,
    totalFat: 3,
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
}
