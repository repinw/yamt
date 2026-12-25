import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/application/daily_tdee_series.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/calories/domain/daily_tdee_estimator.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/health/domain/weight_trend_calculator.dart';

final _start = DateTime(2026, 4, 6);

DateTime _day(int number) => addLocalDays(_start, number - 1);

CalorieGoalSettings _settings() => CalorieGoalSettings.single(
  dailyKcalGoal: 2000,
  calculatorProfile: null,
  effectiveDate: _start,
);

Map<String, List<CalorieEntry>> _diary(int days, {double kcal = 2000}) => {
  for (var number = 1; number <= days; number++)
    localDayKey(_day(number)): [
      CalorieEntry.placeholder(
        id: 'e$number',
        name: 'Essen',
        mealType: MealType.lunch,
        totalKcal: kcal,
        loggedAt: _day(number).add(const Duration(hours: 12)),
      ),
    ],
};

DailyWeightSeries _weights(Iterable<int> dayNumbers, {double kg = 80}) =>
    WeightTrendCalculator.fromSources(
      manualEntries: [
        for (final number in dayNumbers)
          ManualHealthWeightEntry(
            day: _day(number),
            weightKg: kg,
            recordedAt: _day(number).add(const Duration(hours: 8)),
            id: 'w$number',
          ),
      ],
    );

Map<String, DailyTdeeEstimate> _run(
  CalorieGoalSettings settings, {
  required int days,
  required Map<String, List<CalorieEntry>> diary,
  required DailyWeightSeries weights,
}) => DailyTdeeSeries.estimate(
  startDate: _start,
  endDate: _day(days),
  today: _day(days + 1),
  settings: settings,
  entriesByDay: diary,
  weights: weights,
);

DailyTdeeEstimate _of(Map<String, DailyTdeeEstimate> series, int number) =>
    series[localDayKey(_day(number))]!;

void main() {
  test('the planned goal of a training day is the goal without its shift', () {
    // No body profile: the goal 2000 is the start value. The person eats 2000
    // and the weight stays flat, so the plan expects no change. A planned
    // goal read from a training day (2000 plus its kcal) would expect a gain
    // and move the TDEE.
    final settings = _settings().toggleTrainingDay(_start);
    expect(settings.goalKcalForDay(_start), isNot(2000));

    final series = _run(
      settings,
      days: 30,
      diary: _diary(30),
      weights: _weights(List.generate(30, (index) => index + 1)),
    );

    for (var number = 1; number <= 30; number++) {
      expect(_of(series, number).tdeeKcal, closeTo(2000, 1), reason: '$number');
    }
  });

  test('a pause day counts as a day without food', () {
    // Pause days 5 to 8 carry entries that must not count: 4 of the last 7
    // days are without food, so the TDEE holds from day 8 on.
    var settings = _settings();
    for (var number = 5; number <= 8; number++) {
      settings = settings.setPauseDay(day: _day(number), isPause: true);
    }
    final series = _run(
      settings,
      days: 12,
      diary: _diary(12, kcal: 3000),
      weights: _weights(List.generate(12, (index) => index + 1)),
    );

    expect(_of(series, 7).isHolding, isFalse);
    expect(_of(series, 7).tdeeKcal, greaterThan(_of(series, 2).tdeeKcal));
    expect(_of(series, 8).isHolding, isTrue);
    expect(_of(series, 8).tdeeKcal, _of(series, 7).tdeeKcal);
    expect(_of(series, 5).measuredTdeeKcal, isNull);
  });

  test('the weight of a pause day counts as a weigh-in day', () {
    final settings = _settings().setPauseDay(day: _day(2), isPause: true);
    final withWeight = _run(
      settings,
      days: 3,
      diary: _diary(3),
      weights: _weights([1, 2]),
    );
    final withoutWeight = _run(
      settings,
      days: 3,
      diary: _diary(3),
      weights: _weights([1]),
    );

    // Two weigh-in days end the hold at once; one weigh-in day keeps it.
    expect(_of(withWeight, 2).isHolding, isFalse);
    expect(_of(withoutWeight, 2).isHolding, isTrue);
    expect(_of(withoutWeight, 3).isHolding, isTrue);
  });
}
