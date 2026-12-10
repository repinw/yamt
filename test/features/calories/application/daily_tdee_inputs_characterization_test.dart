import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/calorie_goal_progress_provider.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_daily_tdee.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_models.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_plan_provider.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_provider.dart';
import 'package:yamt/features/calories/application/daily_tdee_provider.dart';
import 'package:yamt/features/calories/application/daily_tdee_series.dart';
import 'package:yamt/features/calories/application/tdee_analytics_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_calculator.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_history.dart';
import 'package:yamt/features/calories/domain/calorie_goal_source.dart';
import 'package:yamt/features/calories/domain/calorie_goal_weekly_check_in_snapshot.dart';
import 'package:yamt/features/calories/domain/tdee_analytics_models.dart';
import 'package:yamt/features/calories/domain/tdee_cycle_resolver.dart';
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

// 2026-03-02 is a Monday. Goal one runs from it; goal two starts six weeks
// later and its runs start on 2026-04-13 and every seven days after. Today is
// the Monday after the window 2026-04-27..2026-05-03, which is pending.
final _goalOneStart = DateTime(2026, 3, 2);
final _goalTwoStart = DateTime(2026, 4, 13);
final _today = DateTime(2026, 5, 4);
final _clockNow = DateTime(2026, 5, 4, 9, 30);
final _pauseDays = [DateTime(2026, 3, 20), DateTime(2026, 4, 30)];
final _dayWithoutIntake = {DateTime(2026, 3, 10), DateTime(2026, 5)};

const _profileOne = CalorieCalculatorProfile(
  sex: CalorieCalculatorSex.male,
  weightKg: 82,
  heightCm: 180,
  ageYears: 34,
  activityLevel: 1.4,
  goalMode: CalorieGoalMode.lose,
  goalSpeedKgPerWeek: 0.5,
  targetWeightKg: 75,
);

const _profileTwo = CalorieCalculatorProfile(
  sex: CalorieCalculatorSex.male,
  weightKg: 79,
  heightCm: 180,
  ageYears: 34,
  activityLevel: 1.55,
  goalMode: CalorieGoalMode.lose,
  goalSpeedKgPerWeek: 0.25,
  targetWeightKg: 74,
);

double _goalKcal(CalorieCalculatorProfile profile) =>
    CalorieGoalCalculator.calculate(profile).finalGoalKcal;

/// Two goals; the second one has two decided check-ins, so the window
/// 2026-04-27..2026-05-03 is the pending one on [_today].
CalorieGoalSettings _settings({DateTime? goalTwoCountingStart}) {
  var settings = CalorieGoalSettings.single(
    dailyKcalGoal: _goalKcal(_profileOne),
    calculatorProfile: _profileOne,
    effectiveDate: _goalOneStart,
  );
  settings = settings.applyGoalChange(
    changedAt: _goalTwoStart,
    dailyKcalGoal: _goalKcal(_profileTwo),
    calculatorProfile: _profileTwo,
    countingStartDate: goalTwoCountingStart,
  );
  if (goalTwoCountingStart == null) {
    for (final week in [0, 1]) {
      final windowStart = addLocalDays(_goalTwoStart, 7 * week);
      settings = settings.applyGoalChange(
        changedAt: addLocalDays(windowStart, 7),
        dailyKcalGoal: 2250.0 + 50 * week,
        calculatorProfile: _profileTwo,
        source: CalorieGoalSource.weeklyCheckIn,
        weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
          windowStartDate: windowStart,
          windowEndDate: addLocalDays(windowStart, 6),
          trendWeightChangePerDay: -0.03,
          calculatedTdeeKcal: 2500,
          lowConfidence: false,
        ),
      );
    }
  }
  for (final day in _pauseDays) {
    settings = settings.setPauseDay(day: day, isPause: true);
  }
  return settings;
}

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

/// One entry per day from goal one's start through today, two on some days;
/// none on [_dayWithoutIntake]; a pause day still has an entry (it must not
/// count).
List<CalorieEntry> _entries() {
  final entries = <CalorieEntry>[];
  final lastDay = localDaysBetween(_goalOneStart, _today);
  for (var index = 0; index <= lastDay; index++) {
    final day = addLocalDays(_goalOneStart, index);
    if (_dayWithoutIntake.contains(day)) continue;
    entries.add(
      _entry(
        'main-$index',
        day.add(const Duration(hours: 12)),
        1700 + (index * 53) % 600,
      ),
    );
    if (index % 3 == 0) {
      entries.add(
        _entry(
          'snack-$index',
          day.add(const Duration(hours: 19)),
          200 + (index * 17) % 150,
        ),
      );
    }
  }
  return entries;
}

DailyWeightSeries _weights() {
  final entries = <ManualHealthWeightEntry>[];
  final lastDay = localDaysBetween(_goalOneStart, _today);
  for (var index = 0; index <= lastDay; index++) {
    // A few gaps, never in the check-in window.
    if (index % 9 == 4 && index < 50) continue;
    entries.add(
      ManualHealthWeightEntry(
        day: addLocalDays(_goalOneStart, index),
        weightKg: 82 - index * 0.06 + ((index * 7) % 5 - 2) * 0.15,
      ),
    );
  }
  return WeightTrendCalculator.fromSources(manualEntries: entries);
}

final _blockedDays = {
  DateTime(2026, 4, 28),
  DateTime(2026, 4, 29),
  DateTime(2026, 5, 2),
};

List<CalorieEntry> _entriesWithoutDays(Set<DateTime> days) => [
  for (final entry in _entries())
    if (!days.contains(normalizeLocalDay(entry.loggedAt))) entry,
];

class _Fixture {
  new({
    CalorieGoalSettings? settings,
    List<CalorieEntry>? entries,
    DateTime? now,
  }) : settings = settings ?? _settings(),
       logRepository = FakeCalorieLogRepository(
         initialEntries: entries ?? _entries(),
       ) {
    container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        clockProvider.overrideWithValue(() => now ?? _clockNow),
        calorieLogRepositoryProvider.overrideWithValue(logRepository),
        calorieGoalControllerProvider.overrideWith(
          () => _FakeCalorieGoalController(this.settings),
        ),
        weightSeriesProvider.overrideWith((ref) async => _weights()),
        calorieGoalProgressProvider.overrideWith((ref, endDate) async => null),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(logRepository.dispose);
  }

  final CalorieGoalSettings settings;
  final FakeCalorieLogRepository logRepository;
  late final ProviderContainer container;

  /// Holds a listener on [provider], so that a following read of its future
  /// does not dispose it in between.
  ProviderContainer hold(ProviderListenable<Object?> provider) {
    container.listen(provider, (_, _) {});
    return container;
  }
}

typedef _Row = ({DateTime day, double base, double? measured, bool holding});

// The daily TDEE of every day from 2026-03-02 through today, 2026-05-04, as
// the code computed it before the entries came from one shared loader.
const _tolerance = 1e-9;

final List<_Row> _dailyTdee = <_Row>[
  (day: DateTime(2026, 3, 2), base: 2296.64, measured: 1900.0, holding: false),
  (
    day: DateTime(2026, 3, 3),
    base: 2149.3246999999997,
    measured: 1850.229999999999,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 4),
    base: 2031.1908379999982,
    measured: 1791.3432999999952,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 5),
    base: 1971.9724699999992,
    measured: 1851.7412380000014,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 6),
    base: 1932.7127616275,
    measured: 1853.0036567500015,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 7),
    base: 1926.123619426099,
    measured: 1912.745664047497,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 8),
    base: 1964.3229086681945,
    measured: 1984.001330398971,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 9),
    base: 1973.5655126992542,
    measured: 1978.3268541698003,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 10),
    base: 2000.9143452376254,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 11),
    base: 2052.7756658344897,
    measured: 2079.492103717723,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 12),
    base: 2129.924047657604,
    measured: 2169.6671534452694,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 13),
    base: 2188.6199837956237,
    measured: 2218.857284230361,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 14),
    base: 2186.5750150011054,
    measured: 2185.5215462281717,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 15),
    base: 2141.111079034169,
    measured: 2141.111079034169,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 16),
    base: 2127.0645906407567,
    measured: 2127.0645906407567,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 17),
    base: 2148.4931620693283,
    measured: 2224.4117720293657,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 18),
    base: 2169.9217334979,
    measured: 2231.961545552162,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 19),
    base: 2191.3503049264714,
    measured: 2213.389181963499,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 20),
    base: 2212.778876355043,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 21),
    base: 2234.2074477836145,
    measured: 2264.876114102068,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 22),
    base: 2255.636019212186,
    measured: 2342.070651529914,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 23),
    base: 2277.0645906407576,
    measured: 2416.3167590433222,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 24),
    base: 2298.493162069329,
    measured: 2439.7526520888564,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 25),
    base: 2319.9217334979007,
    measured: 2407.617331274386,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 26),
    base: 2341.3503049264723,
    measured: 2398.6846383307497,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 27),
    base: 2362.778876355044,
    measured: 2407.8799480389403,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 28),
    base: 2384.2074477836154,
    measured: 2385.706565241755,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 29),
    base: 2372.687013686148,
    measured: 2372.687013686148,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 30),
    base: 2394.1155851147196,
    measured: 2395.225716231925,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 31),
    base: 2386.085728102889,
    measured: 2386.085728102889,
    holding: false,
  ),
  (
    day: DateTime(2026, 4),
    base: 2407.5142995314604,
    measured: 2479.878916183907,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 2),
    base: 2428.942870960032,
    measured: 2490.155651802227,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 3),
    base: 2450.3714423886036,
    measured: 2473.119286807333,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 4),
    base: 2471.800013817175,
    measured: 2569.9405021381904,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 5),
    base: 2487.019042726519,
    measured: 2487.019042726519,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 6),
    base: 2478.854138655793,
    measured: 2478.854138655793,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 7),
    base: 2473.1264032324993,
    measured: 2473.1264032324993,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 8),
    base: 2451.697831803928,
    measured: 2410.4001471196884,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 9),
    base: 2430.269260375356,
    measured: 2421.5576781059644,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 10),
    base: 2441.7617026601024,
    measured: 2441.7617026601024,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 11),
    base: 2439.4368342369316,
    measured: 2439.4368342369316,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 12),
    base: 2453.8180739416416,
    measured: 2453.8180739416416,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 13),
    base: 2475.246645370213,
    measured: 2486.3113405386575,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 14),
    base: 2496.6752167987847,
    measured: 2530.643537116806,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 15),
    base: 2518.1037882273563,
    measured: 2539.0274107213563,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 16),
    base: 2539.532359655928,
    measured: 2640.0866271074888,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 17),
    base: 2560.9609310844994,
    measured: 2572.5937039824885,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 18),
    base: 2539.532359655928,
    measured: 2488.679475472203,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 19),
    base: 2521.298075941636,
    measured: 2521.298075941636,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 20),
    base: 2499.8695045130644,
    measured: 2494.5922578485506,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 21),
    base: 2517.476264832239,
    measured: 2517.476264832239,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 22),
    base: 2538.9048362608105,
    measured: 2553.6858769168393,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 23),
    base: 2517.476264832239,
    measured: 2510.662236022956,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 24),
    base: 2538.3833442791465,
    measured: 2538.3833442791465,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 25),
    base: 2559.811915707718,
    measured: 2565.743381904013,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 26),
    base: 2581.2404871362896,
    measured: 2618.3099725014763,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 27),
    base: 2602.669058564861,
    measured: 2632.1200720033244,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 28),
    base: 2581.2404871362896,
    measured: 2567.889180769738,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 29),
    base: 2559.811915707718,
    measured: 2537.1765095700644,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 30),
    base: 2538.3833442791465,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 5),
    base: 2559.811915707718,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 2),
    base: 2538.3833442791465,
    measured: 2533.5052473719898,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 3),
    base: 2516.954772850575,
    measured: 2483.7078922008704,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 4),
    base: 2516.954772850575,
    measured: null,
    holding: false,
  ),
];

// Days after today keep today's estimate.
final List<_Row> _daysAfterToday = <_Row>[
  (
    day: DateTime(2026, 5, 5),
    base: 2516.954772850575,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 6),
    base: 2516.954772850575,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 7),
    base: 2516.954772850575,
    measured: null,
    holding: false,
  ),
];

final _expectedOffsets = <String, double>{
  '2026-3-3': -195.36000000000013,
  '2026-3-4': -342.67530000000033,
  '2026-3-5': -460.80916200000183,
  '2026-3-6': -520.0275300000008,
  '2026-3-7': -559.2872383725,
  '2026-3-8': -565.8763805739011,
  '2026-3-9': -527.6770913318055,
  '2026-3-10': -518.4344873007458,
  '2026-3-11': -491.0856547623746,
  '2026-3-12': -439.2243341655103,
  '2026-3-13': -362.0759523423958,
  '2026-3-14': -303.38001620437626,
  '2026-3-15': -305.4249849988946,
  '2026-3-16': -350.88892096583095,
  '2026-3-17': -364.9354093592433,
  '2026-3-18': -343.50683793067174,
  '2026-3-19': -322.0782665021002,
  '2026-3-20': -300.6496950735286,
  '2026-3-21': -279.22112364495706,
  '2026-3-22': -257.7925522163855,
  '2026-3-23': -236.36398078781394,
  '2026-3-24': -214.93540935924239,
  '2026-3-25': -193.50683793067083,
  '2026-3-26': -172.07826650209927,
  '2026-3-27': -150.6496950735277,
  '2026-3-28': -129.22112364495615,
  '2026-3-29': -107.79255221638459,
  '2026-3-30': -119.31298631385198,
  '2026-3-31': -97.88441488528042,
  '2026-4-1': -105.91427189711112,
  '2026-4-2': -84.48570046853956,
  '2026-4-3': -63.057129039968004,
  '2026-4-4': -41.628557611396445,
  '2026-4-5': -20.199986182824887,
  '2026-4-6': -4.980957273481181,
  '2026-4-7': -13.145861344206878,
  '2026-4-8': -18.873596767500658,
  '2026-4-9': -40.302168196072216,
  '2026-4-10': -61.730739624643775,
  '2026-4-11': -50.2382973398976,
  '2026-4-12': -52.563165763068355,
  '2026-4-13': 0.0,
  '2026-4-14': 21.42857142857156,
  '2026-4-15': 42.85714285714312,
  '2026-4-16': 64.28571428571468,
  '2026-4-17': 85.71428571428623,
  '2026-4-18': 107.14285714285779,
  '2026-4-19': 85.71428571428623,
  '2026-4-20': 21.298075941635943,
  '2026-4-21': -0.1304954869356152,
  '2026-4-22': 17.47626483223894,
  '2026-4-23': 38.9048362608105,
  '2026-4-24': 17.47626483223894,
  '2026-4-25': 38.38334427914651,
  '2026-4-26': 59.81191570771807,
  '2026-4-27': 81.24048713628963,
  '2026-4-28': 102.66905856486119,
  '2026-4-29': 81.24048713628963,
  '2026-4-30': 59.81191570771807,
  '2026-5-1': 38.38334427914651,
  '2026-5-2': 59.81191570771807,
  '2026-5-3': 38.38334427914651,
  '2026-5-4': 16.954772850574955,
  '2026-5-5': 16.954772850574955,
  '2026-5-6': 16.954772850574955,
  '2026-5-7': 16.954772850574955,
  '2026-5-8': 16.954772850574955,
  '2026-5-9': 16.954772850574955,
  '2026-5-10': 16.954772850574955,
};

void _expectRows(List<TdeeAnalyticsPoint> points, List<_Row> expected) {
  expect(points.length, expected.length);
  for (final (index, row) in expected.indexed) {
    final point = points[index];
    final reason = 'day ${localDayKey(row.day)}';
    expect(point.day, row.day, reason: reason);
    expect(
      point.learnedBaseTdeeKcal,
      closeTo(row.base, _tolerance),
      reason: reason,
    );
    if (row.measured == null) {
      expect(point.totalTdeeKcal, isNull, reason: reason);
    } else {
      expect(
        point.totalTdeeKcal,
        closeTo(row.measured!, _tolerance),
        reason: reason,
      );
    }
    expect(point.isHolding, row.holding, reason: reason);
  }
}

Future<List<TdeeAnalyticsPoint>> _points(
  _Fixture fixture,
  Set<String> cycleIds,
) async {
  final provider = tdeeAnalyticsProvider(
    TdeeAnalyticsQuery(cycleIds: cycleIds),
  );
  fixture.container.listen(provider, (_, _) {});
  return (await fixture.hold(provider).read(provider.future)).points;
}

void main() {
  late List<String> cycleIds;

  setUp(() {
    // Newest first, after the combined cycle: [all, goal two, goal one].
    cycleIds = [
      for (final cycle in TdeeCycleResolver.resolveGoalCycles(_settings()))
        cycle.id,
    ];
  });

  group('the first day of the daily TDEE', () {
    test('is the same for the window end and for today', () {
      final settings = _settings();
      final atWindowEnd = DailyTdeeSeries.startDay(
        settings,
        DateTime(2026, 5, 3),
      );
      final atToday = DailyTdeeSeries.startDay(settings, _today);

      expect(atWindowEnd, DateTime(2026, 3, 2));
      expect(atToday, atWindowEnd);
    });

    test('ignores a second goal that has not started counting', () {
      final settings = _settings(goalTwoCountingStart: DateTime(2026, 5, 8));

      expect(DailyTdeeSeries.startDay(settings, _today), DateTime(2026, 3, 2));
      expect(
        DailyTdeeSeries.startDay(settings, DateTime(2026, 5, 7)),
        DateTime(2026, 3, 2),
      );
    });
  });

  group('tdeeAnalytics', () {
    test('all cycles: every day from the first goal to today', () async {
      final points = await _points(_Fixture(), {'all'});

      _expectRows(points, _dailyTdee);
    });

    test(
      'the first goal alone ends before today and shows the same values',
      () async {
        final points = await _points(_Fixture(), {cycleIds.last});

        // 2026-03-02 through 2026-04-12.
        _expectRows(points, _dailyTdee.take(42).toList());
      },
    );

    test('the active goal alone starts with its own first day', () async {
      final points = await _points(_Fixture(), {cycleIds[1]});

      // 2026-04-13 through today.
      _expectRows(points, _dailyTdee.skip(42).toList());
    });

    test(
      'a cycle that reaches past today keeps today estimate for later days',
      () async {
        final settings = _settings(goalTwoCountingStart: DateTime(2026, 5, 8));
        final futureCycles = TdeeCycleResolver.resolveGoalCycles(settings);
        final points = await _points(_Fixture(settings: settings), {
          futureCycles.last.id,
        });

        expect(futureCycles.last.endDate, DateTime(2026, 5, 7));
        _expectRows(points, [..._dailyTdee, ..._daysAfterToday]);
      },
    );
  });

  group('weekly check-in', () {
    test('a ready check-in calculates from the daily TDEE', () async {
      final fixture = _Fixture();
      final data = await fixture
          .hold(calorieWeeklyCheckInDataProvider)
          .read(calorieWeeklyCheckInDataProvider.future);

      expect(data.pendingWeeklyCheckIn?.windowStartDate, DateTime(2026, 4, 27));
      expect(data.pendingWeeklyCheckIn?.windowEndDate, DateTime(2026, 5, 3));
      expect(data.isReady, isTrue);
      expect(data.blockedReason, isNull);
      expect(data.lowConfidence, isFalse);
      expect(data.missingIntakeDays, [
        DateTime(2026, 4, 30),
        DateTime(2026, 5),
      ]);
      final calculation = data.calculation!;
      expect(
        calculation.trendWeightChangePerDay,
        closeTo(-0.05665905768604342, _tolerance),
      );
      expect(calculation.averageIntakeKcal, closeTo(1990.2, _tolerance));
      expect(
        calculation.previousTdeeKcal,
        closeTo(2581.2404871362896, _tolerance),
      );
      expect(
        calculation.previousGoalKcal,
        closeTo(2338.3833442791465, _tolerance),
      );
      expect(
        calculation.measuredTdeeKcal,
        closeTo(2426.4747441825343, _tolerance),
      );
      expect(
        calculation.calculatedTdeeKcal,
        closeTo(2516.954772850575, _tolerance),
      );
      expect(calculation.newGoalKcal, closeTo(2241.954772850575, _tolerance));
      expect(
        calculation.dynamicGoalTodayKcal,
        closeTo(2241.954772850575, _tolerance),
      );
      expect(data.macroWeightKg, closeTo(78.82912890839552, _tolerance));
      expect(data.inputHash, 'v3:278caabf');
    });

    test('the daily TDEE at the window end is the one of the chart', () async {
      final fixture = _Fixture();
      final data = await fixture
          .hold(calorieWeeklyCheckInDataProvider)
          .read(calorieWeeklyCheckInDataProvider.future);
      final windowEnd = _dailyTdee.singleWhere(
        (row) => row.day == DateTime(2026, 5, 3),
      );

      expect(
        data.calculation!.calculatedTdeeKcal,
        closeTo(windowEnd.base, _tolerance),
      );
    });

    test('a window with too many days without intake is blocked', () async {
      final fixture = _Fixture(entries: _entriesWithoutDays(_blockedDays));
      final data = await fixture
          .hold(calorieWeeklyCheckInDataProvider)
          .read(calorieWeeklyCheckInDataProvider.future);

      expect(data.isBlocked, isTrue);
      expect(
        data.blockedReason,
        CalorieWeeklyCheckInBlockedReason.tooManyMissingIntakeDays,
      );
      expect(data.calculation, isNull);
      expect(data.inputHash, isNull);
      expect(data.missingIntakeDays, [
        DateTime(2026, 4, 28),
        DateTime(2026, 4, 29),
        DateTime(2026, 4, 30),
        DateTime(2026, 5),
        DateTime(2026, 5, 2),
      ]);
    });
  });

  group('goal before the check-in', () {
    test(
      'a blocked window shows the corrected goal of the window end',
      () async {
        final fixture = _Fixture(entries: _entriesWithoutDays(_blockedDays));
        final data = await fixture
            .hold(calorieWeeklyCheckInDataProvider)
            .read(calorieWeeklyCheckInDataProvider.future);
        final tdee = await fixture
            .hold(dailyTdeeProvider)
            .read(dailyTdeeProvider.future);
        final expected = correctedBaseGoalAtWindowEnd(
          settings: fixture.settings,
          windowEnd: DateTime(2026, 5, 3),
          tdeeByDay: tdee.byDay,
        );

        expect(data.isBlocked, isTrue);
        expect(data.goalBeforeKcal, closeTo(expected, _tolerance));
        expect(data.goalBeforeKcal, isNot(closeTo(2300, _tolerance)));
      },
    );

    test('a ready window shows the goal of its calculation', () async {
      final fixture = _Fixture();
      final data = await fixture
          .hold(calorieWeeklyCheckInDataProvider)
          .read(calorieWeeklyCheckInDataProvider.future);

      expect(data.isReady, isTrue);
      expect(data.goalBeforeKcal, data.calculation!.previousGoalKcal);
    });

    test('data without a loaded window has no goal before', () async {
      // Today is inside the first run: no check-in is due yet.
      final fixture = _Fixture(now: DateTime(2026, 3, 5, 9, 30));
      final data = await fixture
          .hold(calorieWeeklyCheckInDataProvider)
          .read(calorieWeeklyCheckInDataProvider.future);

      expect(data.pendingWeeklyCheckIn, isNull);
      expect(data.goalBeforeKcal, isNull);
    });
  });

  group('weekly check-in plan', () {
    test('a ready check-in plans from the goal of its calculation', () async {
      final fixture = _Fixture();
      final plan = await fixture
          .hold(calorieWeeklyCheckInPlanProvider)
          .read(calorieWeeklyCheckInPlanProvider.future);

      expect(plan!.previousGoalKcal, closeTo(2338.3833442791465, _tolerance));
      expect(
        plan.measurement!.goalKcal,
        closeTo(2241.954772850575, _tolerance),
      );
      expect(
        plan.measurement!.tdeeKcal,
        closeTo(2516.954772850575, _tolerance),
      );
    });

    test('blocked check-in shows the corrected goal of the window end as goal '
        'before', () async {
      final fixture = _Fixture(entries: _entriesWithoutDays(_blockedDays));
      final plan = await fixture
          .hold(calorieWeeklyCheckInPlanProvider)
          .read(calorieWeeklyCheckInPlanProvider.future);

      // Like a ready check-in, it shows the stored goal (2300) moved by the
      // daily TDEE of the window end. The blocked fixture has fewer entries
      // than the ready one, so its series differs: the ready fixture gives
      // 2338.3833442791465 for the same day.
      expect(plan!.measurement, isNull);
      expect(plan.previousGoalKcal, closeTo(2399.2281463236905, _tolerance));
    });
  });

  group('goal offsets and budget', () {
    test(
      'the offsets follow the daily TDEE through the running week',
      () async {
        final fixture = _Fixture();
        final offsets = await fixture
            .hold(goalTdeeOffsetsByDayProvider)
            .read(goalTdeeOffsetsByDayProvider.future);

        expect(offsets.byDay.keys, _expectedOffsets.keys);
        for (final entry in _expectedOffsets.entries) {
          expect(
            offsets.byDay[entry.key],
            closeTo(entry.value, _tolerance),
            reason: entry.key,
          );
        }
      },
    );

    test('the budget goal moves with the offset of its day', () async {
      final fixture = _Fixture();
      fixture.container.listen(calorieBudgetSettingsProvider, (_, _) {});
      // The budget rests on the stored goals until the offsets are there.
      await fixture
          .hold(goalTdeeOffsetsByDayProvider)
          .read(goalTdeeOffsetsByDayProvider.future);
      await pumpEventQueue();
      final budget = await fixture
          .hold(calorieBudgetSettingsProvider)
          .read(calorieBudgetSettingsProvider.future);

      expect(fixture.settings.goalKcalForDay(_today), 2300);
      expect(
        budget.goalKcalForDay(_today),
        closeTo(2316.954772850575, _tolerance),
      );
      expect(
        budget.goalKcalForDay(DateTime(2026, 5, 3)),
        closeTo(2338.3833442791465, _tolerance),
      );
      expect(
        budget.goalKcalForDay(DateTime(2026, 5, 10)),
        closeTo(2316.954772850575, _tolerance),
      );
      for (final day in [DateTime(2026, 4, 12), DateTime(2026, 4, 13)]) {
        expect(
          budget.goalKcalForDay(day),
          closeTo(
            fixture.settings.goalKcalForDay(day) +
                (_expectedOffsets[localDayKey(day)] ?? 0),
            _tolerance,
          ),
        );
      }
    });
  });
}
