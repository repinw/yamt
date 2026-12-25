import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/application/daily_tdee_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/health/application/weight_series_provider.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/health/domain/weight_trend_calculator.dart';

import '../../../helpers/memory_app_preferences.dart';
import '../support/fake_calories_repositories.dart';

class _FakeCalorieGoalController extends CalorieGoalController {
  new(this.settings);

  final CalorieGoalSettings settings;

  @override
  FutureOr<CalorieGoalSettings> build() => settings;
}

class _FailingReadLogRepository extends FakeCalorieLogRepository {
  new();

  @override
  Future<List<CalorieEntry>> readEntriesInRange({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    readEntriesInRangeStarts.add(startInclusive);
    throw StateError('read failed');
  }
}

class _FailingLogRepository extends FakeCalorieLogRepository {
  new();

  @override
  Stream<List<CalorieEntry>> watchEntriesFrom(DateTime startInclusive) {
    watchEntriesFromStarts.add(startInclusive);
    return Stream<List<CalorieEntry>>.error(StateError('stream failed'));
  }
}

final _goalStart = DateTime(2026, 4, 8);
final _today = DateTime(2026, 4, 15);
final _clockNow = DateTime(2026, 4, 15, 9, 30);

CalorieEntry _entry(String id, DateTime loggedAt, double kcal) {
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

CalorieGoalSettings _goal() => CalorieGoalSettings.single(
  dailyKcalGoal: 2400,
  calculatorProfile: null,
  effectiveDate: _goalStart,
);

List<CalorieEntry> _weekOfEntries({double kcal = 2000}) => [
  for (var index = 0; index < 7; index += 1)
    _entry(
      'entry-$index',
      addLocalDays(_goalStart, index).add(const Duration(hours: 12)),
      kcal,
    ),
];

/// One weighing of 80.0 kg on every day of the week: the daily TDEE holds
/// until two days had a weigh-in, so these tests need weights to say anything
/// about what an entry does to it.
DailyWeightSeries _weekOfWeights() => WeightTrendCalculator.fromSources(
  manualEntries: [
    for (var index = 0; index < 7; index += 1)
      ManualHealthWeightEntry(
        day: addLocalDays(_goalStart, index),
        weightKg: 80,
        recordedAt: addLocalDays(
          _goalStart,
          index,
        ).add(const Duration(hours: 8)),
        id: 'weight-$index',
      ),
  ],
);

ProviderContainer _container({
  required CalorieGoalSettings settings,
  required FakeCalorieLogRepository repository,
}) {
  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => _clockNow),
      calorieLogRepositoryProvider.overrideWithValue(repository),
      calorieGoalControllerProvider.overrideWith(
        () => _FakeCalorieGoalController(settings),
      ),
      weightSeriesProvider.overrideWith((ref) async => _weekOfWeights()),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(repository.dispose);
  return container;
}

Future<DailyTdee> _load(ProviderContainer container) {
  container.listen(dailyTdeeProvider, (_, _) {});
  return container.read(dailyTdeeProvider.future);
}

Future<DailyTdee> _loadConfirmed(ProviderContainer container) {
  container.listen(confirmedDailyTdeeProvider, (_, _) {});
  return container.read(confirmedDailyTdeeProvider.future);
}

void main() {
  test(
    'without a counting goal the series is empty and no entries load',
    () async {
      final repository = FakeCalorieLogRepository(
        initialEntries: _weekOfEntries(),
      );
      final container = _container(
        settings: const CalorieGoalSettings.empty(),
        repository: repository,
      );

      final tdee = await _load(container);

      expect(tdee.startDay, isNull);
      expect(tdee.byDay, isEmpty);
      expect(tdee.entriesByDay, isEmpty);
      expect(tdee.through(DateTime(2026, 4, 20)), isEmpty);
      expect(repository.watchEntriesFromStarts, isEmpty);
    },
  );

  test(
    'a goal starts the series at its first day and reads entries from it',
    () async {
      final repository = FakeCalorieLogRepository(
        initialEntries: _weekOfEntries(),
      );
      final container = _container(settings: _goal(), repository: repository);

      final tdee = await _load(container);

      expect(tdee.startDay, _goalStart);
      expect(tdee.today, _today);
      expect(repository.watchEntriesFromStarts, [_goalStart]);
      expect(tdee.byDay.keys.first, localDayKey(_goalStart));
      expect(tdee.byDay.keys.last, localDayKey(_today));
      expect(tdee.byDay, hasLength(8));
    },
  );

  test(
    'through before and at today returns the series through today',
    () async {
      final repository = FakeCalorieLogRepository(
        initialEntries: _weekOfEntries(),
      );
      final container = _container(settings: _goal(), repository: repository);

      final tdee = await _load(container);

      expect(tdee.through(DateTime(2026, 4, 10)), tdee.byDay);
      expect(tdee.through(_today), tdee.byDay);
    },
  );

  test(
    'through after today extends the series and holds the last value',
    () async {
      final repository = FakeCalorieLogRepository(
        initialEntries: _weekOfEntries(),
      );
      final container = _container(settings: _goal(), repository: repository);

      final tdee = await _load(container);
      final extended = tdee.through(DateTime(2026, 4, 18));

      expect(extended, hasLength(11));
      expect(extended.keys.last, localDayKey(DateTime(2026, 4, 18)));
      for (final key in tdee.byDay.keys) {
        expect(extended[key]!.tdeeKcal, tdee.byDay[key]!.tdeeKcal);
      }
      final held = tdee.byDay[localDayKey(_today)]!.tdeeKcal;
      for (final day in [16, 17, 18]) {
        expect(extended[localDayKey(DateTime(2026, 4, day))]!.tdeeKcal, held);
      }
    },
  );

  test('a new entry on the live stream rebuilds the series', () async {
    final repository = FakeCalorieLogRepository(
      initialEntries: _weekOfEntries(),
    );
    final container = _container(settings: _goal(), repository: repository);
    final before = await _load(container);

    await repository.saveEntry(_entry('heavy', DateTime(2026, 4, 9, 20), 6000));
    await pumpEventQueue();
    final after = await container.read(dailyTdeeProvider.future);

    expect(after.entriesByDay[localDayKey(DateTime(2026, 4, 9))], hasLength(2));
    expect(
      after.byDay[localDayKey(_today)]!.tdeeKcal,
      isNot(before.byDay[localDayKey(_today)]!.tdeeKcal),
    );
  });

  test('entries from a pause day do not count', () async {
    final pauseDay = DateTime(2026, 4, 10);
    final extra = _entry(
      'pause-entry',
      pauseDay.add(const Duration(hours: 9)),
      5000,
    );
    final withoutExtra = _container(
      settings: _goal().setPauseDay(day: pauseDay, isPause: true),
      repository: FakeCalorieLogRepository(initialEntries: _weekOfEntries()),
    );
    final withExtra = _container(
      settings: _goal().setPauseDay(day: pauseDay, isPause: true),
      repository: FakeCalorieLogRepository(
        initialEntries: [..._weekOfEntries(), extra],
      ),
    );
    final notPaused = _container(
      settings: _goal(),
      repository: FakeCalorieLogRepository(
        initialEntries: [..._weekOfEntries(), extra],
      ),
    );

    final base = await _load(withoutExtra);
    final paused = await _load(withExtra);
    final counted = await _load(notPaused);

    expect(
      paused.byDay[localDayKey(_today)]!.tdeeKcal,
      base.byDay[localDayKey(_today)]!.tdeeKcal,
    );
    expect(
      counted.byDay[localDayKey(_today)]!.tdeeKcal,
      isNot(base.byDay[localDayKey(_today)]!.tdeeKcal),
    );
  });

  test(
    'a stream error is an error of the provider, not an empty diary',
    () async {
      final container = _container(
        settings: _goal(),
        repository: _FailingLogRepository(),
      )..listen(dailyTdeeProvider, (_, _) {});

      await expectLater(
        container.read(dailyTdeeProvider.future),
        // The original error, not the wrapper of the parallel wait.
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'stream failed',
          ),
        ),
      );
      expect(container.read(dailyTdeeProvider).hasError, isTrue);
    },
  );

  group('confirmedDailyTdee', () {
    test('reads the entries from the server, not the stream', () async {
      final repository = FakeCalorieLogRepository(
        initialEntries: _weekOfEntries(),
      );
      final container = _container(settings: _goal(), repository: repository);

      final tdee = await _loadConfirmed(container);

      expect(repository.readEntriesInRangeStarts, [_goalStart]);
      expect(repository.watchEntriesFromStarts, isEmpty);
      expect(tdee.startDay, _goalStart);
      expect(tdee.entriesByDay.values.expand((day) => day), hasLength(7));
      final live = await _load(
        _container(
          settings: _goal(),
          repository: FakeCalorieLogRepository(
            initialEntries: _weekOfEntries(),
          ),
        ),
      );
      expect(tdee.byDay.keys, live.byDay.keys);
      expect(
        tdee.byDay[localDayKey(_today)]!.tdeeKcal,
        live.byDay[localDayKey(_today)]!.tdeeKcal,
      );
    });

    test('a revision bump recomputes it after a saved entry', () async {
      final repository = FakeCalorieLogRepository(
        initialEntries: _weekOfEntries(),
      );
      final container = _container(settings: _goal(), repository: repository);
      final before = await _loadConfirmed(container);

      await repository.saveEntry(
        _entry('heavy', DateTime(2026, 4, 9, 20), 6000),
      );
      container.read(calorieOverviewRevisionProvider.notifier).markChanged();
      final after = await container.read(confirmedDailyTdeeProvider.future);

      expect(repository.readEntriesInRangeStarts, hasLength(2));
      expect(
        after.entriesByDay[localDayKey(DateTime(2026, 4, 9))],
        hasLength(2),
      );
      expect(
        after.byDay[localDayKey(_today)]!.tdeeKcal,
        isNot(before.byDay[localDayKey(_today)]!.tdeeKcal),
      );
    });

    test('without a start day nothing is read', () async {
      final repository = FakeCalorieLogRepository(
        initialEntries: _weekOfEntries(),
      );
      final container = _container(
        settings: const CalorieGoalSettings.empty(),
        repository: repository,
      );

      final tdee = await _loadConfirmed(container);

      expect(tdee.startDay, isNull);
      expect(tdee.entriesByDay, isEmpty);
      expect(repository.readEntriesInRangeStarts, isEmpty);
    });

    test('a failed read is an error, not an empty diary', () async {
      final container = _container(
        settings: _goal(),
        repository: _FailingReadLogRepository(),
      )..listen(confirmedDailyTdeeProvider, (_, _) {});

      await expectLater(
        container.read(confirmedDailyTdeeProvider.future),
        // The original error, not the wrapper of the parallel wait.
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'read failed',
          ),
        ),
      );
      expect(container.read(confirmedDailyTdeeProvider).hasError, isTrue);
    });
  });
}
