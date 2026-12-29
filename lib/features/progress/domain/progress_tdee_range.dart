import 'dart:math' as math;

/// One day of input for [progressTdeeHalfWidths], each value null when
/// missing: what was eaten, the weigh-in, the shown TDEE and the TDEE that
/// the smoothed intake and weight trend of the day imply.
typedef ProgressTdeeRangeInput = ({
  double? eatenKcal,
  double? weightKg,
  double? tdeeKcal,
  double? measuredKcal,
});

/// Energy of one kilogram of body weight.
const _kcalPerKg = 7700.0;

/// The start value comes from a formula and is off by about this much.
const _startErrorKcal = 300.0;

/// How far the real TDEE moves from one day to the next.
const _dailyDriftKcal = 30.0;

/// How far a logged day is off, and a day without an entry.
const _loggedErrorKcal = 100.0;
const _unloggedErrorKcal = 400.0;

/// Daily swing of the weight that food does not explain.
const _dailyWaterKg = 0.05;

/// Scatter of the scale until enough weigh-ins show the real one, and the
/// limits of the real one.
const _defaultScatterKg = 1.0;
const _minScatterKg = 0.7;
const _maxScatterKg = 2.5;
const _scatterMargin = 1.15;
const _minScatterWeighIns = 5;
const _maxScatterWeighIns = 14;

/// Shares of a new weigh-in in the weight level, and of a new day in the
/// distance between the day value and the line.
const _levelShare = 0.25;
const _distanceShare = 0.1;

/// Four of five days lie within this many standard deviations.
const _deviations = 1.28;

/// Half the width of the range in which the real TDEE probably lies, one
/// value per entry of [days], in kcal.
///
/// It starts wide, narrows with every logged day and weigh-in, and widens
/// with gaps, with a scale that jumps, and while the line still runs after
/// the day values.
List<double> progressTdeeHalfWidths(List<ProgressTdeeRangeInput> days) {
  final widths = <double>[];
  final misses = <double>[];
  double? level;
  var distance = 0.0;
  // Uncertainty of the weight, of the TDEE, and how both belong together.
  var weightVariance = 0.0;
  var shared = 0.0;
  var tdeeVariance = _startErrorKcal * _startErrorKcal;
  for (final day in days) {
    final weight = day.weightKg;
    final scatter = _scatterKg(misses);
    if (weight != null && level == null) {
      level = weight;
      weightVariance = scatter * scatter;
    } else if (weight != null && level != null) {
      misses.add(weight - level);
      final total = weightVariance + scatter * scatter;
      final weightGain = weightVariance / total;
      final tdeeGain = shared / total;
      level += _levelShare * (weight - level);
      tdeeVariance -= tdeeGain * shared;
      shared -= weightGain * shared;
      weightVariance -= weightGain * weightVariance;
    }
    if ((day.measuredKcal, day.tdeeKcal) case (final measured?, final shown?)) {
      distance += _distanceShare * ((measured - shown).abs() - distance);
    }
    widths.add(
      math.sqrt(_deviations * _deviations * tdeeVariance + distance * distance),
    );
    if (level != null) {
      final foodError =
          (day.eatenKcal == null ? _unloggedErrorKcal : _loggedErrorKcal) /
          _kcalPerKg;
      weightVariance +=
          -2 * shared / _kcalPerKg +
          tdeeVariance / _kcalPerKg / _kcalPerKg +
          foodError * foodError +
          _dailyWaterKg * _dailyWaterKg;
      shared -= tdeeVariance / _kcalPerKg;
    }
    tdeeVariance += _dailyDriftKcal * _dailyDriftKcal;
  }
  return widths;
}

/// How far the last weigh-ins scatter around the weight level before them.
///
/// A steady loss or gain keeps every weigh-in on the same side of the level;
/// that common part is no scatter.
double _scatterKg(List<double> misses) {
  if (misses.length < _minScatterWeighIns) {
    return _defaultScatterKg * _scatterMargin;
  }
  final recent = misses.sublist(
    math.max(0, misses.length - _maxScatterWeighIns),
  );
  final mean = recent.reduce((sum, miss) => sum + miss) / recent.length;
  final squares = recent.fold<double>(
    0,
    (sum, miss) => sum + (miss - mean) * (miss - mean),
  );
  return math
          .sqrt(squares / (recent.length - 1))
          .clamp(_minScatterKg, _maxScatterKg) *
      _scatterMargin;
}
