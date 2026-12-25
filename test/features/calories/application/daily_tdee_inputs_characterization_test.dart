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

// The daily TDEE of every day from 2026-03-02 through today, 2026-05-04.
// The numbers are not copied from the code: an independent calculation of the
// rules (start from the planned goal 1942 and the calculator TDEE 2492, the
// weight trend that the plan expects, a hold on day 1 because only one day
// had a weigh-in, then at most 150 / 7 kcal per day) gave the same 64 rows.
const _tolerance = 1e-9;

final List<_Row> _dailyTdee = <_Row>[
  (day: DateTime(2026, 3, 2), base: 2492.0, measured: 2485.7, holding: true),
  (
    day: DateTime(2026, 3, 3),
    base: 2470.5714285714284,
    measured: 2422.325,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 4),
    base: 2449.142857142857,
    measured: 2344.572799999999,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 5),
    base: 2427.7142857142853,
    measured: 2382.4548942500046,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 6),
    base: 2406.2857142857138,
    measured: 2380.4286736250046,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 7),
    base: 2408.1265134537516,
    measured: 2408.1265134537516,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 8),
    base: 2429.555084882323,
    measured: 2447.876411310539,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 9),
    base: 2411.5788418674515,
    measured: 2411.5788418674515,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 10),
    base: 2425.356578315578,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 11),
    base: 2446.7851497441497,
    measured: 2460.651487255985,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 12),
    base: 2468.2137211727213,
    measured: 2523.1768705080744,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 13),
    base: 2489.642292601293,
    measured: 2546.295882666799,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 14),
    base: 2488.468687156529,
    measured: 2488.468687156529,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 15),
    base: 2467.0401157279575,
    measured: 2442.7798977379844,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 16),
    base: 2445.611544299386,
    measured: 2401.5734239143085,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 17),
    base: 2467.0401157279575,
    measured: 2474.4166851227537,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 18),
    base: 2459.82459099692,
    measured: 2459.82459099692,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 19),
    base: 2438.3960195683485,
    measured: 2421.2161052455663,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 20),
    base: 2446.9785858789437,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 21),
    base: 2445.8039557214897,
    measured: 2445.8039557214897,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 22),
    base: 2467.2325271500613,
    measured: 2506.8823781052706,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 23),
    base: 2488.661098578633,
    measured: 2566.54569540857,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 24),
    base: 2510.0896700072044,
    measured: 2588.8483217509965,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 25),
    base: 2531.518241435776,
    measured: 2541.5323580395902,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 26),
    base: 2519.191008371309,
    measured: 2519.191008371309,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 27),
    base: 2516.509948207514,
    measured: 2516.509948207514,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 28),
    base: 2495.0813767789423,
    measured: 2483.789398492596,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 29),
    base: 2473.6528053503707,
    measured: 2461.379355665404,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 30),
    base: 2475.5372620809517,
    measured: 2475.5372620809517,
    holding: false,
  ),
  (
    day: DateTime(2026, 3, 31),
    base: 2458.9005925016863,
    measured: 2458.9005925016863,
    holding: false,
  ),
  (
    day: DateTime(2026, 4),
    base: 2480.329163930258,
    measured: 2545.973597038952,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 2),
    base: 2501.7577353588294,
    measured: 2555.9878488841737,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 3),
    base: 2523.186306787401,
    measured: 2531.9894946825107,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 4),
    base: 2544.6148782159726,
    measured: 2622.702818322046,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 5),
    base: 2534.406160731237,
    measured: 2534.406160731237,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 6),
    base: 2521.496633288381,
    measured: 2521.496633288381,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 7),
    base: 2511.568737643944,
    measured: 2511.568737643944,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 8),
    base: 2490.1401662153726,
    measured: 2445.1139793674392,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 9),
    base: 2468.711594786801,
    measured: 2452.9529413128075,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 10),
    base: 2470.1958479439077,
    measured: 2470.1958479439077,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 11),
    base: 2467.8101838307634,
    measured: 2467.8101838307634,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 12),
    base: 2479.131686792061,
    measured: 2479.131686792061,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 13),
    base: 2500.5602582206325,
    measured: 2508.949671493707,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 14),
    base: 2521.988829649204,
    measured: 2550.935172812717,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 15),
    base: 2543.4174010777756,
    measured: 2557.25409039518,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 16),
    base: 2564.845972506347,
    measured: 2656.4907135336903,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 17),
    base: 2586.2745439349187,
    measured: 2587.3843795460134,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 18),
    base: 2564.845972506347,
    measured: 2502.0378888193,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 19),
    base: 2543.4174010777756,
    measured: 2533.3816240806214,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 20),
    base: 2521.988829649204,
    measured: 2506.6617246754768,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 21),
    base: 2528.230348143189,
    measured: 2528.230348143189,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 22),
    base: 2549.6589195717606,
    measured: 2563.291931804406,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 23),
    base: 2528.230348143189,
    measured: 2519.2630261634545,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 24),
    base: 2546.1010442919483,
    measured: 2546.1010442919483,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 25),
    base: 2567.52961572052,
    measured: 2572.682888562859,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 26),
    base: 2588.9581871490914,
    measured: 2624.5616478256793,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 27),
    base: 2610.386758577663,
    measured: 2637.76201903528,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 28),
    base: 2588.9581871490914,
    measured: 2572.9891346648374,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 29),
    base: 2567.52961572052,
    measured: 2541.793411748739,
    holding: false,
  ),
  (
    day: DateTime(2026, 4, 30),
    base: 2546.1010442919483,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 5),
    base: 2565.93048875575,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 2),
    base: 2544.5019173271785,
    measured: 2537.843028240636,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 3),
    base: 2523.073345898607,
    measured: 2487.6008039695935,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 4),
    base: 2523.073345898607,
    measured: null,
    holding: false,
  ),
];

// Days after today keep today's estimate.
final List<_Row> _daysAfterToday = <_Row>[
  (
    day: DateTime(2026, 5, 5),
    base: 2523.073345898607,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 6),
    base: 2523.073345898607,
    measured: null,
    holding: false,
  ),
  (
    day: DateTime(2026, 5, 7),
    base: 2523.073345898607,
    measured: null,
    holding: false,
  ),
];

// The offset of a day is the daily TDEE of the day before minus the one that
// its goal started from: 2492 for goal one, the TDEE of 2026-04-12 for goal
// two, and the check-in's TDEE (2500) from 2026-04-20 on. Checked against the
// independent calculation above.
final _expectedOffsets = <String, double>{
  '2026-3-3': 0.0,
  '2026-3-4': -21.42857142857156,
  '2026-3-5': -42.85714285714312,
  '2026-3-6': -64.28571428571468,
  '2026-3-7': -85.71428571428623,
  '2026-3-8': -83.87348654624839,
  '2026-3-9': -62.44491511767683,
  '2026-3-10': -80.4211581325485,
  '2026-3-11': -66.64342168442181,
  '2026-3-12': -45.21485025585025,
  '2026-3-13': -23.786278827278693,
  '2026-3-14': -2.3577073987071344,
  '2026-3-15': -3.5313128434709142,
  '2026-3-16': -24.959884272042473,
  '2026-3-17': -46.38845570061403,
  '2026-3-18': -24.959884272042473,
  '2026-3-19': -32.17540900307995,
  '2026-3-20': -53.60398043165151,
  '2026-3-21': -45.021414121056296,
  '2026-3-22': -46.19604427851027,
  '2026-3-23': -24.767472849938713,
  '2026-3-24': -3.3389014213671544,
  '2026-3-25': 18.089670007204404,
  '2026-3-26': 39.51824143577596,
  '2026-3-27': 27.19100837130918,
  '2026-3-28': 24.509948207513844,
  '2026-3-29': 3.0813767789422855,
  '2026-3-30': -18.347194649629273,
  '2026-3-31': -16.462737919048323,
  '2026-4-1': -33.09940749831367,
  '2026-4-2': -11.670836069742109,
  '2026-4-3': 9.75773535882945,
  '2026-4-4': 31.18630678740101,
  '2026-4-5': 52.61487821597257,
  '2026-4-6': 42.40616073123692,
  '2026-4-7': 29.496633288380963,
  '2026-4-8': 19.568737643944132,
  '2026-4-9': -1.8598337846274262,
  '2026-4-10': -23.288405213198985,
  '2026-4-11': -21.804152056092335,
  '2026-4-12': -24.189816169236565,
  '2026-4-13': 0.0,
  '2026-4-14': 21.42857142857156,
  '2026-4-15': 42.85714285714312,
  '2026-4-16': 64.28571428571468,
  '2026-4-17': 85.71428571428623,
  '2026-4-18': 107.14285714285779,
  '2026-4-19': 85.71428571428623,
  '2026-4-20': 43.417401077775594,
  '2026-4-21': 21.988829649204035,
  '2026-4-22': 28.230348143189076,
  '2026-4-23': 49.658919571760634,
  '2026-4-24': 28.230348143189076,
  '2026-4-25': 46.101044291948256,
  '2026-4-26': 67.52961572051981,
  '2026-4-27': 88.95818714909137,
  '2026-4-28': 110.38675857766293,
  '2026-4-29': 88.95818714909137,
  '2026-4-30': 67.52961572051981,
  '2026-5-1': 46.101044291948256,
  '2026-5-2': 65.93048875575005,
  '2026-5-3': 44.50191732717849,
  '2026-5-4': 23.07334589860693,
  '2026-5-5': 23.07334589860693,
  '2026-5-6': 23.07334589860693,
  '2026-5-7': 23.07334589860693,
  '2026-5-8': 23.07334589860693,
  '2026-5-9': 23.07334589860693,
  '2026-5-10': 23.07334589860693,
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
        closeTo(-0.057065584893729975, _tolerance),
      );
      expect(calculation.averageIntakeKcal, closeTo(1990.2, _tolerance));
      expect(
        calculation.previousTdeeKcal,
        closeTo(2588.9581871490914, _tolerance),
      );
      expect(
        calculation.previousGoalKcal,
        closeTo(2344.5019173271785, _tolerance),
      );
      expect(
        calculation.measuredTdeeKcal,
        closeTo(2429.605003681721, _tolerance),
      );
      expect(
        calculation.calculatedTdeeKcal,
        closeTo(2523.073345898607, _tolerance),
      );
      expect(calculation.newGoalKcal, closeTo(2248.073345898607, _tolerance));
      expect(
        calculation.dynamicGoalTodayKcal,
        closeTo(2248.073345898607, _tolerance),
      );
      expect(data.macroWeightKg, closeTo(78.82912890839552, _tolerance));
      expect(data.inputHash, 'v3:bf5c187f');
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

      expect(plan!.previousGoalKcal, closeTo(2344.5019173271785, _tolerance));
      expect(
        plan.measurement!.goalKcal,
        closeTo(2248.073345898607, _tolerance),
      );
      expect(
        plan.measurement!.tdeeKcal,
        closeTo(2523.073345898607, _tolerance),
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
      // 2344.5019173271785 for the same day.
      expect(plan!.measurement, isNull);
      expect(plan.previousGoalKcal, closeTo(2403.9517057545922, _tolerance));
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
        closeTo(2323.073345898607, _tolerance),
      );
      expect(
        budget.goalKcalForDay(DateTime(2026, 5, 3)),
        closeTo(2344.5019173271785, _tolerance),
      );
      expect(
        budget.goalKcalForDay(DateTime(2026, 5, 10)),
        closeTo(2323.073345898607, _tolerance),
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
