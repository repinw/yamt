import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_debug_dump_formatting.dart';
import 'package:yamt/features/calories/application/calorie_debug_weekly_checkin_inputs.dart';
import 'package:yamt/features/calories/application/calorie_debug_weekly_checkin_rows.dart';
import 'package:yamt/features/calories/application/'
    'calorie_weekly_checkin_models.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_provider.dart';
import 'package:yamt/features/calories/data/'
    'burn_week_run_state_repository.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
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

// Pins the whole check-in result of two windows, so a change to the pipeline
// that moves any number shows up here. Each case also checks that the debug
// dump shows the same result.
//
// The daily TDEE numbers (calculated, previous) follow from the rules, worked
// out apart from the code: the TDEE starts at the planned goal 2400, holds
// until two days had a weigh-in, then moves by 150 / 7 = 21.43 kcal a day
// when the measured value is further away. First window (weighed on day 1, 4,
// 7): moves on days 4 to 7, 2400 - 4 x 21.43 = 2314.29. Second window (weighed
// on day 1, 7, 11, 14): moves from day 7, day 7 gives 2421.43, day 14 gives
// 2571.43. Weighed on day 1 and 3 only: moves from day 3, day 7 gives 2507.14
// and day 14 gives 2657.14.

class _FakeBurnWeekRunStateRepository implements BurnWeekRunStateRepository {
  const new();

  @override
  Future<BurnWeekRunState> readState() async =>
      const BurnWeekRunState.initial();

  @override
  Future<bool> saveState(BurnWeekRunState state) async => true;
}

final _goalStart = DateTime(2026, 4, 8);

CalorieEntry _entry(int index, double kcal, {DateTime? from}) {
  final loggedAt = (from ?? _goalStart).add(Duration(days: index, hours: 8));
  return CalorieEntry.create(
    id: 'entry-$index',
    userId: 'user-1',
    name: 'Item $index',
    mealType: MealType.breakfast,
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

CalorieGoalSettings _firstWindowSettings() => CalorieGoalSettings.single(
  dailyKcalGoal: 2400,
  calculatorProfile: null,
  effectiveDate: _goalStart,
);

CalorieGoalSettings _secondWindowSettings() =>
    _firstWindowSettings().applyGoalChange(
      changedAt: DateTime(2026, 4, 15),
      dailyKcalGoal: 2580,
      calculatorProfile: null,
      source: CalorieGoalSource.weeklyCheckIn,
      weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
        windowStartDate: _goalStart,
        windowEndDate: DateTime(2026, 4, 14),
        trendWeightChangePerDay: -0.05,
        calculatedTdeeKcal: 2580,
        lowConfidence: false,
        inputHash: 'v1:week-one',
      ),
    );

Future<CalorieWeeklyCheckInData> _build({
  required DateTime today,
  required CalorieGoalSettings settings,
  required List<CalorieEntry> entries,
  required List<ManualHealthWeightEntry> weights,
}) async {
  final settingsRepository = FakeCalorieSettingsRepository(
    initialSettings: settings,
  );
  final logRepository = FakeCalorieLogRepository(initialEntries: entries);
  addTearDown(logRepository.dispose);
  addTearDown(settingsRepository.dispose);
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWith(
        (ref) =>
            () => today,
      ),
      calorieLogRepositoryProvider.overrideWithValue(logRepository),
      calorieSettingsRepositoryProvider.overrideWithValue(settingsRepository),
      burnWeekRunStateRepositoryProvider.overrideWithValue(
        const _FakeBurnWeekRunStateRepository(),
      ),
      healthConnectionServiceProvider.overrideWith(
        (ref) => FakeHealthConnectionService(
          const HealthConnectionStatus(
            platform: HealthPlatform.android,
            healthConnectAvailability: HealthConnectAvailability.available,
            permissionState: HealthPermissionState.notGranted,
            historyAccess: HealthHistoryAccess.notGranted,
          ),
        ),
      ),
      manualHealthWeightRepositoryProvider.overrideWith(
        (ref) => FakeManualHealthWeightRepository(weights),
      ),
    ],
  );
  addTearDown(container.dispose);
  final data = await container
      .listen(calorieWeeklyCheckInDataProvider.future, (_, _) {})
      .read();
  final debug = await buildCalorieDebugWeeklyCheckInRows(
    settings: settings,
    calorieEntries: entries,
    manualWeightEntries: weights,
    healthWeightSamples: const [],
    today: today,
  );
  _expectDebugShows(data, debug.rows);
  return data;
}

void _expectDebugShows(
  CalorieWeeklyCheckInData data,
  List<CalorieDebugDumpRow> rows,
) {
  final windowEnd = data.cacheWeeklyCheckIn!.windowEndDate;
  final rowsByName = {
    for (final row in rows)
      if (!row.sortAt.isBefore(windowEnd) &&
          row.sortAt.isBefore(nextLocalDay(windowEnd)))
        row.cells[3]: row,
  };
  final calculation = data.calculation;
  if (calculation == null) {
    expect(rowsByName.keys, ['blocked']);
    final extra = rowsByName['blocked']!.cells.last;
    expect(
      extra,
      contains('blocked=${calorieDebugBlockedReasonName(data.blockedReason!)}'),
    );
    expect(
      extra,
      contains(
        'missing_weight=[${formatCalorieDebugDayKeys(data.missingWeightDays)}]',
      ),
    );
    return;
  }
  final summary = rowsByName['learned_tdee']!;
  expect(
    summary.cells[4],
    formatCalorieDebugNumber(calculation.calculatedTdeeKcal),
  );
  expect(summary.cells.last, contains('low_confidence=${data.lowConfidence}'));
  expect(
    rowsByName['new_target']!.cells[4],
    formatCalorieDebugNumber(calculation.newGoalKcal),
  );
}

String? _fixed(double? value) => value?.toStringAsFixed(6);

String _day(DateTime day) => '${day.month}-${day.day}';

Map<String, Object?> _pin(CalorieWeeklyCheckInData data) {
  final window = data.cacheWeeklyCheckIn;
  final calculation = data.calculation;
  return {
    'window': window == null
        ? null
        : '${_day(window.windowStartDate)}..${_day(window.windowEndDate)}',
    'blockedReason': data.blockedReason?.name,
    'missingIntakeDays': data.missingIntakeDays.map(_day).toList(),
    'missingWeightDays': data.missingWeightDays.map(_day).toList(),
    'lowConfidence': data.lowConfidence,
    'inputHash': data.inputHash,
    'macroWeightKg': _fixed(data.macroWeightKg),
    'trendWeightChangePerDay': _fixed(calculation?.trendWeightChangePerDay),
    'averageIntakeKcal': _fixed(calculation?.averageIntakeKcal),
    'measuredTdeeKcal': _fixed(calculation?.measuredTdeeKcal),
    'calculatedTdeeKcal': _fixed(calculation?.calculatedTdeeKcal),
    'previousTdeeKcal': _fixed(calculation?.previousTdeeKcal),
    'previousGoalKcal': _fixed(calculation?.previousGoalKcal),
    'newGoalKcal': _fixed(calculation?.newGoalKcal),
    'dynamicGoalTodayKcal': _fixed(calculation?.dynamicGoalTodayKcal),
    // Day, logged, resolved, weight, skipped, pause.
    'days': [
      for (final day in data.days)
        [
          _day(day.day),
          _fixed(day.loggedIntakeKcal),
          _fixed(day.resolvedIntakeKcal),
          _fixed(day.weightKg),
          day.isSkippedIntakeDay,
          day.isPauseDay,
        ].join(' '),
    ],
  };
}

void main() {
  test('the first window', () async {
    final data = await _build(
      today: DateTime(2026, 4, 15),
      settings: _firstWindowSettings(),
      entries: [for (var index = 0; index < 7; index++) _entry(index, 2100)],
      weights: [
        ManualHealthWeightEntry(day: _goalStart, weightKg: 82),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 11), weightKg: 81.8),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 14), weightKg: 81.4),
      ],
    );

    expect(_pin(data), <String, Object?>{
      'window': '4-8..4-14',
      'blockedReason': null,
      'missingIntakeDays': [],
      'missingWeightDays': [],
      'lowConfidence': false,
      'inputHash': 'v3:770cfbac',
      'macroWeightKg': '81.843735',
      'trendWeightChangePerDay': '-0.011115',
      'averageIntakeKcal': '2100.000000',
      'measuredTdeeKcal': '2185.585500',
      'calculatedTdeeKcal': '2314.285714',
      'previousTdeeKcal': '2400.000000',
      'previousGoalKcal': '2400.000000',
      'newGoalKcal': '2314.285714',
      'dynamicGoalTodayKcal': '2314.285714',
      'days': [
        '4-8 2100.000000 2100.000000 82.000000 false false',
        '4-9 2100.000000 2100.000000 null false false',
        '4-10 2100.000000 2100.000000 null false false',
        '4-11 2100.000000 2100.000000 81.800000 false false',
        '4-12 2100.000000 2100.000000 null false false',
        '4-13 2100.000000 2100.000000 null false false',
        '4-14 2100.000000 2100.000000 81.400000 false false',
      ],
    });
  });

  test('the second window', () async {
    final data = await _build(
      today: DateTime(2026, 4, 22),
      settings: _secondWindowSettings(),
      entries: [
        for (var index = 0; index < 14; index++)
          if (index != 16 - 8) _entry(index, 2900 + index * 15),
      ],
      weights: [
        ManualHealthWeightEntry(day: _goalStart, weightKg: 82),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 14), weightKg: 81.5),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 18), weightKg: 81.2),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 21), weightKg: 81),
      ],
    );

    expect(_pin(data), <String, Object?>{
      'window': '4-15..4-21',
      'blockedReason': null,
      'missingIntakeDays': ['4-16'],
      'missingWeightDays': [],
      'lowConfidence': false,
      'inputHash': 'v3:402b6a1a',
      'macroWeightKg': '81.499907',
      'trendWeightChangePerDay': '-0.026658',
      'averageIntakeKcal': '3055.000000',
      'measuredTdeeKcal': '3260.269488',
      'calculatedTdeeKcal': '2571.428571',
      'previousTdeeKcal': '2421.428571',
      'previousGoalKcal': '2550.000000',
      'newGoalKcal': '2571.428571',
      'dynamicGoalTodayKcal': '2571.428571',
      'days': [
        '4-15 3005.000000 3005.000000 81.500000 false false',
        '4-16 0.000000 3055.000000 null true false',
        '4-17 3035.000000 3035.000000 null false false',
        '4-18 3050.000000 3050.000000 81.200000 false false',
        '4-19 3065.000000 3065.000000 null false false',
        '4-20 3080.000000 3080.000000 null false false',
        '4-21 3095.000000 3095.000000 81.000000 false false',
      ],
    });
  });

  test('the second window with one weigh-in', () async {
    final data = await _build(
      today: DateTime(2026, 4, 22),
      settings: _secondWindowSettings(),
      entries: [for (var index = 0; index < 14; index++) _entry(index, 2900)],
      weights: [ManualHealthWeightEntry(day: _goalStart, weightKg: 82)],
    );

    expect(_pin(data), <String, Object?>{
      'window': '4-15..4-21',
      'blockedReason': 'missingWindowEndWeight',
      'missingIntakeDays': [],
      'missingWeightDays': ['4-21'],
      'lowConfidence': false,
      'inputHash': null,
      'macroWeightKg': null,
      'trendWeightChangePerDay': null,
      'averageIntakeKcal': null,
      'measuredTdeeKcal': null,
      'calculatedTdeeKcal': null,
      'previousTdeeKcal': null,
      'previousGoalKcal': null,
      'newGoalKcal': null,
      'dynamicGoalTodayKcal': null,
      'days': [
        '4-15 2900.000000 2900.000000 null false false',
        '4-16 2900.000000 2900.000000 null false false',
        '4-17 2900.000000 2900.000000 null false false',
        '4-18 2900.000000 2900.000000 null false false',
        '4-19 2900.000000 2900.000000 null false false',
        '4-20 2900.000000 2900.000000 null false false',
        '4-21 2900.000000 2900.000000 null false false',
      ],
    });
  });

  test('the second window with weigh-ins only before it', () async {
    final data = await _build(
      today: DateTime(2026, 4, 22),
      settings: _secondWindowSettings(),
      entries: [for (var index = 0; index < 14; index++) _entry(index, 2900)],
      weights: [
        ManualHealthWeightEntry(day: _goalStart, weightKg: 82),
        ManualHealthWeightEntry(day: DateTime(2026, 4, 10), weightKg: 81.8),
      ],
    );

    expect(_pin(data), <String, Object?>{
      'window': '4-15..4-21',
      'blockedReason': null,
      'missingIntakeDays': [],
      'missingWeightDays': [],
      'lowConfidence': true,
      'inputHash': 'v3:988886ca',
      'macroWeightKg': '81.971000',
      'trendWeightChangePerDay': '-0.003000',
      'averageIntakeKcal': '2900.000000',
      'measuredTdeeKcal': '2923.100000',
      'calculatedTdeeKcal': '2657.142857',
      'previousTdeeKcal': '2507.142857',
      'previousGoalKcal': '2635.714286',
      'newGoalKcal': '2657.142857',
      'dynamicGoalTodayKcal': '2657.142857',
      'days': [
        '4-15 2900.000000 2900.000000 null false false',
        '4-16 2900.000000 2900.000000 null false false',
        '4-17 2900.000000 2900.000000 null false false',
        '4-18 2900.000000 2900.000000 null false false',
        '4-19 2900.000000 2900.000000 null false false',
        '4-20 2900.000000 2900.000000 null false false',
        '4-21 2900.000000 2900.000000 null false false',
      ],
    });
  });

  test('a long goal with weigh-ins only in its first weeks', () async {
    final goalStart = DateTime(2026, 3, 2);
    final data = await _build(
      today: DateTime(2026, 4, 22),
      // Six decided windows, so the seventh, 13 to 19 April, is pending.
      settings:
          [
            for (var week = 1; week <= 6; week++)
              addLocalDays(goalStart, week * 7),
          ].fold(
            CalorieGoalSettings.single(
              dailyKcalGoal: 2400,
              calculatorProfile: null,
              effectiveDate: goalStart,
            ),
            (settings, dueDate) => settings.applyGoalChange(
              changedAt: dueDate,
              dailyKcalGoal: 2500,
              calculatorProfile: null,
              source: CalorieGoalSource.weeklyCheckIn,
              weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
                windowStartDate: addLocalDays(dueDate, -7),
                windowEndDate: addLocalDays(dueDate, -1),
                trendWeightChangePerDay: 0,
                calculatedTdeeKcal: 2500,
                lowConfidence: false,
                inputHash: 'v1:${localDayKey(dueDate)}',
              ),
            ),
          ),
      entries: [
        for (var index = 0; index < 51; index++)
          _entry(index, 2500, from: goalStart),
      ],
      weights: [
        for (var day = 2; day <= 12; day += 2)
          ManualHealthWeightEntry(
            day: DateTime(2026, 3, day),
            weightKg: 84 - day * 0.1,
          ),
      ],
    );

    expect(_pin(data), <String, Object?>{
      'window': '4-13..4-19',
      'blockedReason': 'missingWindowStartWeight',
      'missingIntakeDays': [],
      'missingWeightDays': ['3-23'],
      'lowConfidence': false,
      'inputHash': null,
      'macroWeightKg': null,
      'trendWeightChangePerDay': null,
      'averageIntakeKcal': null,
      'measuredTdeeKcal': null,
      'calculatedTdeeKcal': null,
      'previousTdeeKcal': null,
      'previousGoalKcal': null,
      'newGoalKcal': null,
      'dynamicGoalTodayKcal': null,
      'days': [
        '4-13 2500.000000 2500.000000 null false false',
        '4-14 2500.000000 2500.000000 null false false',
        '4-15 2500.000000 2500.000000 null false false',
        '4-16 2500.000000 2500.000000 null false false',
        '4-17 2500.000000 2500.000000 null false false',
        '4-18 2500.000000 2500.000000 null false false',
        '4-19 2500.000000 2500.000000 null false false',
      ],
    });
  });
}
