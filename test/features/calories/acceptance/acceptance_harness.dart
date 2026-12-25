// Shared setup of the acceptance tests T1 to T10 (TDEE start from the plan and
// hold without weigh-ins). Every person here is invented and has no noise.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/daily_tdee_series.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_calculator.dart';
import 'package:yamt/features/calories/domain/calorie_goal_history_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/daily_tdee_estimator.dart';
import 'package:yamt/features/health/data/health_connection_service_provider.dart';
import 'package:yamt/features/health/data/health_weight_sample_repository.dart';
import 'package:yamt/features/health/data/health_weight_service_provider.dart';
import 'package:yamt/features/health/data/manual_health_weight_repository_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/health/domain/health_weight_sample.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/health/domain/weight_trend_calculator.dart';

import '../../../helpers/fake_health_weight_sample_repository.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../support/fake_calories_repositories.dart';

/// The calendar date of "day [n]": day 1 is the start day (a Monday).
DateTime dayOf(int n) => DateTime(2026, 1, 5 + n - 1);

/// The planned goal, the start value and the weight of the examples.
const plannedGoalKcal = 2050.0;
const startValueKcal = 2600.0;
const startWeightKg = 80.0;

/// How the "Verbrauch" of every day came out: day numbers start at 1.
class Verbrauch {
  new(this._byDay);

  final Map<String, DailyTdeeEstimate> _byDay;

  DailyTdeeEstimate _of(int day) {
    final estimate = _byDay[localDayKey(dayOf(day))];
    if (estimate == null) throw StateError('No Verbrauch for day $day.');
    return estimate;
  }

  /// The Verbrauch of [day] in kcal.
  double operator [](int day) => _of(day).tdeeKcal;

  /// Whether [day] holds.
  bool holds(int day) => _of(day).isHolding;
}

/// An invented person without noise.
///
/// "Eats" is what the person really eats, "burns" is the true use, [logs] is
/// what the diary holds (default: all that is eaten, `null`: nothing logged),
/// and [weighs] says whether the person steps on the scale. The scale moves
/// by exactly (eaten - burned) / 7700 kg per day and shows that weight at the
/// start of the day; the first weight is 80.0 kg on day 1.
class Person {
  new({
    required this.eats,
    this.burns = _burns2600,
    this.logs,
    this.weighs = _always,
    this.horizon = 120,
    this.firstDay = 1,
    this.scaleOffset = _noOffset,
  }) {
    var weight = startWeightKg;
    for (var day = firstDay; day <= horizon; day++) {
      _weights[day] = weight;
      weight += (eats(day) - burns(day)) / 7700;
    }
  }

  final double Function(int day) eats;
  final double Function(int day) burns;
  final double? Function(int day)? logs;
  final bool Function(int day) weighs;
  final int horizon;

  /// The day on which the scale shows 80.0 kg: 1 is the start day, 0 and -1
  /// are the days before it.
  final int firstDay;

  /// kcal-free extra shown by the scale on top of the true weight on `day`
  /// (a water jump); the true weight is not changed by it.
  final double Function(int day) scaleOffset;
  final Map<int, double> _weights = {};

  static double _noOffset(int day) => 0;

  static double _burns2600(int day) => 2600;
  static bool _always(int day) => true;

  /// The true weight on the morning of [day].
  double weightOn(int day) => _weights[day]! + scaleOffset(day);

  /// The kcal in the diary on [day], or `null` for no entry.
  double? loggedOn(int day) => logs == null ? eats(day) : logs!(day);

  /// The diary entries by day key.
  Map<String, List<CalorieEntry>> get entriesByDay => {
    for (final entry in diaryEntries) localDayKey(entry.loggedAt): [entry],
  };

  /// One diary entry per logged day.
  List<CalorieEntry> get diaryEntries => [
    for (var day = 1; day <= horizon; day++)
      if (loggedOn(day) case final kcal?)
        CalorieEntry.placeholder(
          id: 'e$day',
          name: 'Essen',
          mealType: MealType.lunch,
          totalKcal: kcal,
          loggedAt: DateTime(
            dayOf(day).year,
            dayOf(day).month,
            dayOf(day).day,
            12,
          ),
        ),
  ];

  /// The days on which the person weighs.
  List<int> get weighDays => [
    for (var day = firstDay; day <= horizon; day++)
      if (weighs(day)) day,
  ];

  /// The weighings as manual entries (what the weight list holds).
  List<ManualHealthWeightEntry> get manualEntries => [
    for (final day in weighDays)
      ManualHealthWeightEntry(
        day: dayOf(day),
        weightKg: weightOn(day),
        recordedAt: DateTime(
          dayOf(day).year,
          dayOf(day).month,
          dayOf(day).day,
          8,
        ),
        id: 'w$day',
      ),
  ];

  /// The weight series of the weighings.
  DailyWeightSeries get weights =>
      WeightTrendCalculator.fromSources(manualEntries: manualEntries);
}

/// A calculator profile (male, 180 cm, 30 years) whose calculated TDEE is
/// [tdeeKcal], with [weightKg] and the given training days.
///
/// The activity level is computed from the BMR so that the TDEE comes out
/// exactly; training days add kcal on top of the activity level.
CalorieCalculatorProfile profileWithTdee(
  double tdeeKcal, {
  double weightKg = startWeightKg,
  List<int> trainingWeekdays = const [],
  double sessionKcal = 0,
}) {
  final bmr = 10 * weightKg + 6.25 * 180 - 5 * 30 + 5;
  final training = trainingWeekdays.length * sessionKcal / 7;
  final profile = CalorieCalculatorProfile(
    sex: CalorieCalculatorSex.male,
    weightKg: weightKg,
    heightCm: 180,
    ageYears: 30,
    activityLevel: (tdeeKcal - training) / bmr,
    goalMode: CalorieGoalMode.lose,
    goalSpeedKgPerWeek: 0.4,
    trainingWeekdays: trainingWeekdays,
    trainingDayKcalOffset: sessionKcal,
  );
  final calculated = CalorieGoalCalculator.calculate(profile).tdeeKcal;
  if ((calculated - tdeeKcal).abs() > 0.01) {
    throw StateError('The profile gives $calculated, not $tdeeKcal.');
  }
  return profile;
}

/// The saved goal of an example person: the goal [plannedKcal] set explicitly
/// from day 1 on (midnight, so day 1 is the first counting day), with a body
/// profile whose TDEE is [startTdeeKcal], or without a profile when
/// [startTdeeKcal] is `null` (the goal itself is then the start value).
CalorieGoalSettings planSettings({
  double plannedKcal = plannedGoalKcal,
  double? startTdeeKcal = startValueKcal,
  List<int> trainingWeekdays = const [],
  double sessionKcal = 0,
  bool savedInTheMiddleOfDay0 = false,
}) {
  final settings = CalorieGoalSettings.single(
    dailyKcalGoal: plannedKcal,
    calculatorProfile: startTdeeKcal == null
        ? null
        : profileWithTdee(
            startTdeeKcal,
            trainingWeekdays: trainingWeekdays,
            sessionKcal: sessionKcal,
          ),
    // Saved after midnight, the calculation starts on the next day.
    effectiveDate: savedInTheMiddleOfDay0
        ? DateTime(dayOf(0).year, dayOf(0).month, dayOf(0).day, 15)
        : dayOf(1),
  );
  final start = DailyTdeeSeries.startDay(settings, dayOf(30));
  if (start == null || !isSameLocalDay(start, dayOf(1))) {
    throw StateError('The calculation starts on $start, not on day 1.');
  }
  return settings;
}

/// [first] followed by a second goal from day 61 on, with another planned
/// goal and another body profile.
CalorieGoalSettings withSecondGoalOnDay61(CalorieGoalSettings first) {
  const secondKcal = 1800.0;
  final profile = profileWithTdee(2380, weightKg: 70);
  return first.copyWith(
    dailyKcalGoal: secondKcal,
    calculatorProfile: profile,
    goalHistory: [
      ...first.goalHistory,
      CalorieGoalHistoryEntry(
        dailyKcalGoal: secondKcal,
        calculatorProfile: profile,
        effectiveDate: dayOf(61),
        changedAt: dayOf(61),
        countingStartDate: dayOf(61),
      ),
    ],
  );
}

/// The Verbrauch of days 1 to [days] of [person], through the public series.
Verbrauch verbrauchOf(
  Person person,
  CalorieGoalSettings settings, {
  int days = 60,
  DailyWeightSeries? weights,
}) {
  return Verbrauch(
    DailyTdeeSeries.estimate(
      startDate: dayOf(1),
      endDate: dayOf(days),
      // The series estimates finished days only.
      today: dayOf(days + 1),
      settings: settings,
      entriesByDay: person.entriesByDay,
      weights: weights ?? person.weights,
    ),
  );
}

/// The Health cloud fake with the read that the start weight flow uses.
class SeedableHealthCloud extends FakeHealthWeightSampleRepository {
  new([super.samples]);

  @override
  Future<List<HealthWeightSample>> loadSamples() async => samples;
}

/// The repository layer under the real providers, so that weights, diary and
/// settings take the way of the app. Today is [todayDay] at noon.
class ProviderRig {
  new({
    required this.person,
    required this.settings,
    required this.todayDay,
    List<ManualHealthWeightEntry>? manualEntries,
    List<HealthWeightSample> cloudSamples = const [],
  }) : manual = FakeManualHealthWeightRepository([
         ...(manualEntries ?? person.manualEntries),
       ]),
       cloud = SeedableHealthCloud(cloudSamples),
       log = FakeCalorieLogRepository(initialEntries: person.diaryEntries),
       settingsRepository = FakeCalorieSettingsRepository(
         initialSettings: settings,
       );

  final Person person;
  final CalorieGoalSettings settings;
  final int todayDay;
  final FakeManualHealthWeightRepository manual;
  final SeedableHealthCloud cloud;
  final FakeCalorieLogRepository log;
  final FakeCalorieSettingsRepository settingsRepository;

  List<Override> get _overrides => [
    appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
    clockProvider.overrideWithValue(
      () => DateTime(
        dayOf(todayDay).year,
        dayOf(todayDay).month,
        dayOf(todayDay).day,
        12,
      ),
    ),
    calorieSettingsRepositoryProvider.overrideWithValue(settingsRepository),
    calorieLogRepositoryProvider.overrideWithValue(log),
    manualHealthWeightRepositoryProvider.overrideWithValue(manual),
    healthWeightSampleRepositoryProvider.overrideWithValue(cloud),
    healthWeightServiceProvider.overrideWithValue(FakeHealthWeightService([])),
    healthConnectionServiceProvider.overrideWithValue(
      FakeHealthConnectionService(const HealthConnectionStatus.unsupported()),
    ),
  ];

  /// Runs [action] in a fresh container over the fakes, then disposes it.
  /// What [action] writes stays in the fakes.
  Future<T> use<T>(
    Future<T> Function(ProviderContainer container) action,
  ) async {
    final container = ProviderContainer(overrides: _overrides);
    try {
      return await action(container);
    } finally {
      container.dispose();
    }
  }

  /// Disposes the fakes.
  Future<void> dispose() async {
    await cloud.dispose();
    await log.dispose();
    await settingsRepository.dispose();
  }
}

/// "Stays [kcal]": every day from 1 through [days] is within 1 kcal.
void expectStays(Verbrauch verbrauch, double kcal, {int days = 60}) {
  for (var day = 1; day <= days; day++) {
    expect(verbrauch[day], closeTo(kcal, 1), reason: 'day $day');
  }
}

/// The two days hold the same value (the Verbrauch kept yesterday's value).
void expectEqualDays(Verbrauch verbrauch, int day, int other) {
  expect(
    verbrauch[day],
    closeTo(verbrauch[other], 1e-6),
    reason: 'day $day should equal day $other',
  );
}

/// The two days differ (the Verbrauch moved).
void expectDifferentDays(Verbrauch verbrauch, int day, int other) {
  expect(
    (verbrauch[day] - verbrauch[other]).abs(),
    greaterThan(1e-6),
    reason: 'day $day should differ from day $other',
  );
}
