import 'dart:math' as math;

/// One day of input for [DailyTdeeEstimator]: the logged intake and the
/// weight of that day, each null when missing.
typedef DailyTdeeInput = ({double? intakeKcal, double? weightKg});

/// The TDEE estimate of one day.
class DailyTdeeEstimate {
  /// Creates a daily TDEE estimate.
  const new({
    required this.tdeeKcal,
    required this.measuredTdeeKcal,
    required this.trendKgPerDay,
    required this.isHolding,
  });

  /// The smoothed TDEE after the daily cap and the floor.
  final double tdeeKcal;

  /// The TDEE that the smoothed intake and weight trend of this day imply, or
  /// null on a day without logged intake.
  final double? measuredTdeeKcal;

  /// The smoothed weight trend in kg per day.
  final double trendKgPerDay;

  /// Whether too few logged days or weigh-ins kept the estimate where it was.
  final bool isHolding;
}

/// Estimates TDEE every day from smoothed intake and weight trend:
/// TDEE = smoothed intake - weight trend (kg/day) x 7700.
///
/// Both start from the plan and move with the logged days and weigh-ins.
/// Without enough of either, the estimate holds its last value.
abstract final class DailyTdeeEstimator {
  /// Share of a new weigh-in in the weight level.
  static const weightLevelAlpha = 0.25;

  /// Share of a new level change in the weight trend.
  static const weightTrendBeta = 0.06;

  /// Share of a new day in the smoothed intake.
  static const intakeGamma = 0.15;

  /// Energy of one kilogram of body weight.
  static const kcalPerKilogram = 7700.0;

  /// The largest change from one day to the next.
  static const double maxDailyChangeKcal = 150 / 7;

  /// The estimate holds when this many of the last 7 days have no intake.
  static const holdMissingIntakeDays = 4;

  /// The estimate holds until this many days had a weigh-in, because fewer
  /// give no weight trend.
  static const holdMinimumWeighInDays = 2;

  /// The estimate holds from this many days in a row without a weigh-in on.
  static const holdDaysWithoutWeighIn = 14;

  static const _minimumWeightKg = 25.0;
  static const _maximumIntakeKcal = 50000.0;

  /// Returns one estimate per entry of [days], starting from [seedKcal].
  ///
  /// The start follows the plan: the smoothed intake starts at
  /// [plannedIntakeKcal] and the weight trend at the change that the plan
  /// expects, so the first measured value equals the start value.
  ///
  /// [weightBeforeStartKg] is the weight of the day before the first of
  /// [days], or null. It counts as the first weigh-in day and weight level,
  /// but that day gets no estimate and no intake.
  ///
  /// The estimate holds when [holdMissingIntakeDays] of the last 7 days have
  /// no intake, before [holdMinimumWeighInDays] days had a weigh-in, and from
  /// the [holdDaysWithoutWeighIn]th day in a row without one.
  ///
  /// Every other day moves the estimate towards the measured value by at most
  /// [maxDailyChangeKcal]. A day without intake counts with the intake that
  /// yesterday's TDEE and the weight trend imply.
  static List<DailyTdeeEstimate> estimate({
    required double seedKcal,
    required double floorKcal,
    required double plannedIntakeKcal,
    required double? weightBeforeStartKg,
    required List<DailyTdeeInput> days,
  }) {
    final estimates = <DailyTdeeEstimate>[];
    final loggedDays = <bool>[];
    var tdee = math.max(seedKcal, floorKcal);
    var level = _isWeighIn(weightBeforeStartKg) ? weightBeforeStartKg : null;
    var trend = (plannedIntakeKcal - tdee) / kcalPerKilogram;
    var intake = plannedIntakeKcal;
    var weighInDays = level == null ? 0 : 1;
    var daysWithoutWeighIn = 0;
    for (final day in days) {
      final weight = day.weightKg;
      if (weight != null && _isWeighIn(weight)) {
        weighInDays++;
        daysWithoutWeighIn = 0;
        if (level == null) {
          level = weight;
        } else {
          final predicted = level + trend;
          final newLevel = predicted + weightLevelAlpha * (weight - predicted);
          trend += weightTrendBeta * (newLevel - level - trend);
          level = newLevel;
        }
      } else {
        daysWithoutWeighIn++;
        if (level != null) level += trend;
      }

      final logged = day.intakeKcal;
      final isLogged =
          logged != null && logged > 0 && logged < _maximumIntakeKcal;
      loggedDays.add(isLogged);
      final dayIntake = isLogged ? logged : tdee + trend * kcalPerKilogram;
      intake += intakeGamma * (dayIntake - intake);

      final recentMissing = loggedDays
          .skip(math.max(0, loggedDays.length - 7))
          .where((logged) => !logged)
          .length;
      final isHolding =
          recentMissing >= holdMissingIntakeDays ||
          weighInDays < holdMinimumWeighInDays ||
          daysWithoutWeighIn >= holdDaysWithoutWeighIn;
      final measured = intake - trend * kcalPerKilogram;
      if (!isHolding) {
        final change = (measured - tdee).clamp(
          -maxDailyChangeKcal,
          maxDailyChangeKcal,
        );
        tdee = math.max(floorKcal, tdee + change);
      }
      estimates.add(
        DailyTdeeEstimate(
          tdeeKcal: tdee,
          measuredTdeeKcal: isLogged ? measured : null,
          trendKgPerDay: trend,
          isHolding: isHolding,
        ),
      );
    }
    return List<DailyTdeeEstimate>.unmodifiable(estimates);
  }

  static bool _isWeighIn(double? weightKg) =>
      weightKg != null && weightKg >= _minimumWeightKg;
}
