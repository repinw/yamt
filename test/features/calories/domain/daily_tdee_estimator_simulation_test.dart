import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/daily_tdee_estimator.dart';

// Simulated people with a KNOWN true TDEE run through the real estimator.
// Each case bounds how far the TDEE is from the truth from day 21 on, so a
// change to the estimator shows at once which case gets worse (#998).
//
// Assumptions of the simulation, NOT taken from the app:
// - The scale scatters with a standard deviation of 0.4 kg per weigh-in.
// - A day above or below the true TDEE also shifts the scale by 0.3 kg per
//   1,000 kcal on that day and by half of that on the next day (food and
//   water mass).
// - Body weight follows (eaten - true TDEE) / 7,700 kcal per kg.
// - The person eats 2,300 kcal with a standard deviation of 250 kcal and
//   burns 2,600 kcal; the estimator starts at 2,300 kcal, 300 under the truth.
//
// The bounds are the worst results of today's estimator over five seed ranges
// plus about 10 % (mean distance) or 15 kcal (mean direction). They are no
// quality goals: "always logs 15 % too little" shows a known limit (the TDEE
// ends up about 360 kcal too low), not a target. Today every case errs
// downwards, so the direction may reach zero and [_maxMeanErrorKcal] above it.

const _days = 90;
const _firstJudgedDay = 21;
const _runs = 300;
const _firstSeed = 1000;
const _seedKcal = 2300.0;
const _floorKcal = 750.0;
const _startWeightKg = 80.0;
const _trueTdeeKcal = 2600.0;
const _usualIntakeKcal = 2300.0;
const _intakeScatterKcal = 250.0;
const _scaleScatterKg = 0.4;
const double _scaleShiftKgPerKcal = 0.3 / 1000;
const _nextDayShiftShare = 0.5;
const _maxMeanErrorKcal = 15.0;

/// One simulated person: what they burn, eat, log, and when they weigh.
class _Person {
  const new({
    this.trueTdeeKcal = _steadyTdee,
    this.eatenKcal = _usualDay,
    this.loggedKcal = _logsEverything,
    this.weighs = _everyDay,
  });

  final double Function(int day) trueTdeeKcal;

  /// The intake of a day, given the intake of a usual day.
  final double Function(int day, double usualKcal) eatenKcal;

  /// What the person enters for a day, or null for an empty day.
  final double? Function(int day, double eatenKcal) loggedKcal;

  final bool Function(int day) weighs;
}

double _steadyTdee(int day) => _trueTdeeKcal;
double _usualDay(int day, double usualKcal) => usualKcal;
double? _logsEverything(int day, double eatenKcal) => eatenKcal;
bool _everyDay(int day) => true;

typedef _Case = ({
  String name,
  _Person person,
  double maxMeanAbsErrorKcal,
  double minMeanErrorKcal,
});

typedef _Result = ({double meanAbsErrorKcal, double meanErrorKcal});

final _cases = <_Case>[
  (
    name: 'calm, 300 kcal under the true TDEE',
    person: const _Person(),
    maxMeanAbsErrorKcal: 60,
    minMeanErrorKcal: -32,
  ),
  (
    name: 'five days with 2,000 kcal more from day 60',
    person: _Person(
      eatenKcal: (day, usual) => usual + (day >= 60 && day < 65 ? 2000 : 0),
    ),
    maxMeanAbsErrorKcal: 80,
    minMeanErrorKcal: -30,
  ),
  (
    name: 'every weekend day 900 kcal more',
    person: _Person(
      eatenKcal: (day, usual) => usual + (day % 7 >= 5 ? 900 : 0),
    ),
    maxMeanAbsErrorKcal: 54,
    minMeanErrorKcal: -22,
  ),
  (
    name: 'first 2 days logged by half',
    person: _Person(loggedKcal: (day, eaten) => day < 2 ? eaten * 0.5 : eaten),
    maxMeanAbsErrorKcal: 69,
    minMeanErrorKcal: -45,
  ),
  (
    name: 'always logs 15 % too little',
    person: _Person(loggedKcal: (day, eaten) => eaten * 0.85),
    maxMeanAbsErrorKcal: 398,
    minMeanErrorKcal: -380,
  ),
  (
    name: 'burns 300 kcal more from day 40',
    person: _Person(
      trueTdeeKcal: (day) => _trueTdeeKcal + (day >= 40 ? 300 : 0),
    ),
    maxMeanAbsErrorKcal: 117,
    minMeanErrorKcal: -105,
  ),
  (
    name: 'weighs only twice a week',
    person: _Person(weighs: (day) => day % 7 == 0 || day % 7 == 3),
    maxMeanAbsErrorKcal: 88,
    minMeanErrorKcal: -21,
  ),
  (
    name: 'three sick days with 600 kcal from day 50',
    person: _Person(
      eatenKcal: (day, usual) => day >= 50 && day < 53 ? 600 : usual,
    ),
    maxMeanAbsErrorKcal: 71,
    minMeanErrorKcal: -29,
  ),
  (
    name: 'every fifth day left empty',
    person: _Person(loggedKcal: (day, eaten) => day % 5 == 4 ? null : eaten),
    maxMeanAbsErrorKcal: 62,
    minMeanErrorKcal: -34,
  ),
];

/// A standard normal value (Box-Muller).
double _gauss(math.Random random) {
  final radius = math.sqrt(-2 * math.log(1 - random.nextDouble()));
  return radius * math.cos(2 * math.pi * random.nextDouble());
}

/// The TDEE errors (estimate - truth) of one run from [_firstJudgedDay] on.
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
    final scaleKg =
        bodyWeightKg +
        _gauss(random) * _scaleScatterKg +
        shiftKg +
        carriedShiftKg;
    carriedShiftKg = _nextDayShiftShare * shiftKg;
    days.add((
      intakeKcal: person.loggedKcal(day, eaten),
      weightKg: person.weighs(day) ? scaleKg : null,
    ));
    bodyWeightKg += surplus / DailyTdeeEstimator.kcalPerKilogram;
  }
  final estimates = DailyTdeeEstimator.estimate(
    seedKcal: _seedKcal,
    floorKcal: _floorKcal,
    days: days,
  );
  return [
    for (var day = _firstJudgedDay; day < _days; day++)
      estimates[day].tdeeKcal - person.trueTdeeKcal(day),
  ];
}

/// The mean error over [_runs] runs with fixed seeds.
_Result _simulate(_Person person) {
  var absSum = 0.0;
  var sum = 0.0;
  var count = 0;
  for (var run = 0; run < _runs; run++) {
    for (final error in _runErrors(person, _firstSeed + run)) {
      absSum += error.abs();
      sum += error;
      count++;
    }
  }
  return (meanAbsErrorKcal: absSum / count, meanErrorKcal: sum / count);
}

void main() {
  group(
    'TDEE error against a known true TDEE, days 21 to 89 (counted from 0)',
    () {
      for (final simulated in _cases) {
        test(simulated.name, () {
          final result = _simulate(simulated.person);

          expect(
            result.meanAbsErrorKcal,
            lessThan(simulated.maxMeanAbsErrorKcal),
            reason: 'mean distance from the true TDEE',
          );
          expect(
            result.meanErrorKcal,
            inInclusiveRange(simulated.minMeanErrorKcal, _maxMeanErrorKcal),
            reason: 'mean direction of the error',
          );
        });
      }
    },
  );
}
