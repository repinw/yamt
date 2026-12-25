import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/daily_tdee_estimator.dart';

// Simulated people with a KNOWN true TDEE run through the real estimator.
// Each case bounds how far the TDEE is from the truth over a judged range of
// days, so a change to the estimator shows at once which case gets worse
// (#998). The first group judges from day 21 for a start 300 kcal under the
// truth; the second group judges from day 1 and covers the start from the
// plan: a true start, a start 10 % off, water lost in the first week, weighing
// once a week, and no weigh-ins after day 30.
//
// Assumptions of the simulation, NOT taken from the app:
// - The scale scatters with a standard deviation of 0.4 kg per weigh-in.
// - A day above or below the true TDEE also shifts the scale by 0.3 kg per
//   1,000 kcal on that day and by half of that on the next day (food and
//   water mass).
// - Body weight follows (eaten - true TDEE) / 7,700 kcal per kg.
// - The person eats 2,300 kcal (the planned goal) with a standard deviation
//   of 250 kcal and burns 2,600 kcal.
//
// The bounds are the worst results of the estimator over five seed ranges
// plus about 10 % (mean distance) or 15 kcal (mean direction). They are no
// quality goals: "always logs 15 % too little" shows a known limit (the TDEE
// ends up about 360 kcal too low), not a target.

const _days = 90;
const _runs = 300;
const _firstSeed = 1000;
const _startKcal = 2300.0;
const _floorKcal = 750.0;
const _startWeightKg = 80.0;
const _trueTdeeKcal = 2600.0;
const _usualIntakeKcal = 2300.0;
const _intakeScatterKcal = 250.0;
const _scaleScatterKg = 0.4;
const double _scaleShiftKgPerKcal = 0.3 / 1000;
const _nextDayShiftShare = 0.5;
const _defaultMaxMeanErrorKcal = 15.0;

/// One simulated person: what they burn, eat, log, and when they weigh.
class _Person {
  const new({
    this.trueTdeeKcal = _steadyTdee,
    this.eatenKcal = _usualDay,
    this.loggedKcal = _logsEverything,
    this.weighs = _everyDay,
    this.startKcal = _startKcal,
    this.waterLossKg = 0,
  });

  final double Function(int day) trueTdeeKcal;

  /// The intake of a day, given the intake of a usual day.
  final double Function(int day, double usualKcal) eatenKcal;

  /// What the person enters for a day, or null for an empty day.
  final double? Function(int day, double eatenKcal) loggedKcal;

  final bool Function(int day) weighs;

  /// The TDEE that the calculation starts from.
  final double startKcal;

  /// Water that the scale loses on top of the body weight, evenly over the
  /// first 7 days and kept after that.
  final double waterLossKg;
}

double _steadyTdee(int day) => _trueTdeeKcal;
double _usualDay(int day, double usualKcal) => usualKcal;
double? _logsEverything(int day, double eatenKcal) => eatenKcal;
bool _everyDay(int day) => true;

class _Case {
  const new({
    required this.name,
    required this.person,
    required this.maxMeanAbsErrorKcal,
    required this.minMeanErrorKcal,
    this.maxMeanErrorKcal = _defaultMaxMeanErrorKcal,
    this.firstJudgedDay = 21,
    this.checkpoints = const {},
  });

  final String name;
  final _Person person;
  final double maxMeanAbsErrorKcal;
  final double minMeanErrorKcal;
  final double maxMeanErrorKcal;

  /// The first judged day, counted from 0.
  final int firstJudgedDay;

  /// Days (counted from 0) with the largest distance from the truth that the
  /// mean error of all runs may have on that day.
  final Map<int, double> checkpoints;
}

typedef _Result = ({
  double meanAbsErrorKcal,
  double meanErrorKcal,
  Map<int, double> meanErrorOfDay,
});

final _cases = <_Case>[
  const _Case(
    name: 'calm, 300 kcal under the true TDEE',
    person: _Person(),
    maxMeanAbsErrorKcal: 60,
    minMeanErrorKcal: -32,
  ),
  _Case(
    name: 'five days with 2,000 kcal more from day 60',
    person: _Person(
      eatenKcal: (day, usual) => usual + (day >= 60 && day < 65 ? 2000 : 0),
    ),
    maxMeanAbsErrorKcal: 80,
    minMeanErrorKcal: -30,
  ),
  _Case(
    name: 'every weekend day 900 kcal more',
    person: _Person(
      eatenKcal: (day, usual) => usual + (day % 7 >= 5 ? 900 : 0),
    ),
    maxMeanAbsErrorKcal: 54,
    minMeanErrorKcal: -22,
  ),
  _Case(
    name: 'first 2 days logged by half',
    person: _Person(loggedKcal: (day, eaten) => day < 2 ? eaten * 0.5 : eaten),
    maxMeanAbsErrorKcal: 69,
    minMeanErrorKcal: -45,
  ),
  _Case(
    name: 'always logs 15 % too little',
    person: _Person(loggedKcal: (day, eaten) => eaten * 0.85),
    maxMeanAbsErrorKcal: 398,
    minMeanErrorKcal: -380,
  ),
  _Case(
    name: 'burns 300 kcal more from day 40',
    person: _Person(
      trueTdeeKcal: (day) => _trueTdeeKcal + (day >= 40 ? 300 : 0),
    ),
    maxMeanAbsErrorKcal: 117,
    minMeanErrorKcal: -105,
  ),
  _Case(
    name: 'weighs only twice a week',
    person: _Person(weighs: (day) => day % 7 == 0 || day % 7 == 3),
    maxMeanAbsErrorKcal: 88,
    minMeanErrorKcal: -21,
  ),
  _Case(
    name: 'three sick days with 600 kcal from day 50',
    person: _Person(
      eatenKcal: (day, usual) => day >= 50 && day < 53 ? 600 : usual,
    ),
    maxMeanAbsErrorKcal: 71,
    minMeanErrorKcal: -29,
  ),
  _Case(
    name: 'every fifth day left empty',
    person: _Person(loggedKcal: (day, eaten) => day % 5 == 4 ? null : eaten),
    maxMeanAbsErrorKcal: 62,
    minMeanErrorKcal: -34,
  ),
];

/// A start from the plan: the true TDEE is the start, the person eats the plan.
final _planCases = <_Case>[
  const _Case(
    name: 'starts at the true TDEE and eats to plan',
    person: _Person(startKcal: _trueTdeeKcal),
    firstJudgedDay: 0,
    maxMeanAbsErrorKcal: 62,
    minMeanErrorKcal: -15,
    checkpoints: {13: 40, 41: 40},
  ),
  const _Case(
    name: 'start 10 % under the true TDEE',
    person: _Person(startKcal: _trueTdeeKcal * 0.9),
    firstJudgedDay: 0,
    maxMeanAbsErrorKcal: 95,
    minMeanErrorKcal: -62,
    // T5: within 50 kcal of the truth on day 42.
    checkpoints: {41: 50},
  ),
  const _Case(
    name: 'start 10 % over the true TDEE',
    person: _Person(startKcal: _trueTdeeKcal * 1.1),
    firstJudgedDay: 0,
    maxMeanAbsErrorKcal: 104,
    minMeanErrorKcal: -15,
    maxMeanErrorKcal: 76,
    // T5: within 50 kcal of the truth on day 42.
    checkpoints: {41: 50},
  ),
  const _Case(
    name: '1.5 kg of water lost in the first week',
    person: _Person(startKcal: _trueTdeeKcal, waterLossKg: 1.5),
    firstJudgedDay: 0,
    maxMeanAbsErrorKcal: 125,
    minMeanErrorKcal: -15,
    maxMeanErrorKcal: 108,
    // T11: on day 14 at most 300 over, on day 42 within 150 of the truth.
    checkpoints: {13: 300, 41: 150},
  ),
  _Case(
    name: 'weighs once a week',
    person: _Person(startKcal: _trueTdeeKcal, weighs: (day) => day % 7 == 0),
    firstJudgedDay: 0,
    maxMeanAbsErrorKcal: 80,
    minMeanErrorKcal: -15,
    maxMeanErrorKcal: 23,
    // T6: within 100 kcal of the truth on day 42.
    checkpoints: {41: 100},
  ),
  _Case(
    name: 'no weigh-ins after day 30',
    person: _Person(startKcal: _trueTdeeKcal, weighs: (day) => day < 30),
    firstJudgedDay: 0,
    maxMeanAbsErrorKcal: 90,
    minMeanErrorKcal: -15,
    maxMeanErrorKcal: 22,
    // The hold keeps the value of day 44 to the end.
    checkpoints: {89: 40},
  ),
];

/// A standard normal value (Box-Muller).
double _gauss(math.Random random) {
  final radius = math.sqrt(-2 * math.log(1 - random.nextDouble()));
  return radius * math.cos(2 * math.pi * random.nextDouble());
}

/// The TDEE errors (estimate - truth) of every day of one run.
List<double> _runErrors(_Person person, int seed) {
  final random = math.Random(seed);
  final days = <DailyTdeeInput>[];
  var bodyWeightKg = _startWeightKg;
  var carriedShiftKg = 0.0;
  for (var day = 0; day < _days; day++) {
    final usual = _usualIntakeKcal + _gauss(random) * _intakeScatterKcal;
    final eaten = math.max(0, person.eatenKcal(day, usual)).toDouble();
    final surplus = eaten - person.trueTdeeKcal(day);
    final shiftKg = _scaleShiftKgPerKcal * surplus;
    final waterKg = -person.waterLossKg * math.min(day + 1, 7) / 7;
    final scaleKg =
        bodyWeightKg +
        _gauss(random) * _scaleScatterKg +
        shiftKg +
        carriedShiftKg +
        waterKg;
    carriedShiftKg = _nextDayShiftShare * shiftKg;
    days.add((
      intakeKcal: person.loggedKcal(day, eaten),
      weightKg: person.weighs(day) ? scaleKg : null,
    ));
    bodyWeightKg += surplus / DailyTdeeEstimator.kcalPerKilogram;
  }
  final estimates = DailyTdeeEstimator.estimate(
    seedKcal: person.startKcal,
    floorKcal: _floorKcal,
    plannedIntakeKcal: _usualIntakeKcal,
    weightBeforeStartKg: null,
    days: days,
  );
  return [
    for (var day = 0; day < _days; day++)
      estimates[day].tdeeKcal - person.trueTdeeKcal(day),
  ];
}

/// The mean error over [_runs] runs with fixed seeds, from [firstJudgedDay].
_Result _simulate(_Person person, int firstJudgedDay) {
  var absSum = 0.0;
  var sum = 0.0;
  var count = 0;
  final dayErrors = List<double>.filled(_days, 0);
  for (var run = 0; run < _runs; run++) {
    final errors = _runErrors(person, _firstSeed + run);
    for (var day = 0; day < _days; day++) {
      dayErrors[day] += errors[day];
      if (day < firstJudgedDay) continue;
      absSum += errors[day].abs();
      sum += errors[day];
      count++;
    }
  }
  return (
    meanAbsErrorKcal: absSum / count,
    meanErrorKcal: sum / count,
    meanErrorOfDay: {
      for (var day = 0; day < _days; day++) day: dayErrors[day].abs() / _runs,
    },
  );
}

void _expectCase(_Case simulated) {
  final result = _simulate(simulated.person, simulated.firstJudgedDay);

  expect(
    result.meanAbsErrorKcal,
    lessThan(simulated.maxMeanAbsErrorKcal),
    reason: 'mean distance from the true TDEE',
  );
  expect(
    result.meanErrorKcal,
    inInclusiveRange(simulated.minMeanErrorKcal, simulated.maxMeanErrorKcal),
    reason: 'mean direction of the error',
  );
  for (final MapEntry(key: day, value: bound)
      in simulated.checkpoints.entries) {
    expect(
      result.meanErrorOfDay[day],
      lessThan(bound),
      reason: 'mean error on day ${day + 1}',
    );
  }
}

void main() {
  group('TDEE error against a known true TDEE, from day 21', () {
    for (final simulated in _cases) {
      test(simulated.name, () => _expectCase(simulated));
    }
  });

  group('TDEE error against a known true TDEE, from day 1', () {
    for (final simulated in _planCases) {
      test(simulated.name, () => _expectCase(simulated));
    }
  });
}
