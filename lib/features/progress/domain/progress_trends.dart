import 'package:meta/meta.dart';
import 'package:yamt/features/progress/domain/progress_way.dart';

/// Nutrients eaten on a day or per day, in grams.
typedef ProgressMacros = ({double fat, double carbs, double protein});

/// Weight and Verbrauch of one day in the charts of Fortschritt.
@immutable
class ProgressTrendDay {
  /// Creates one chart day.
  const new({
    required this.day,
    required this.weightKg,
    required this.trendKg,
    required this.eatenKcal,
    required this.macros,
    required this.isPauseDay,
    required this.tdeeKcal,
    required this.tdeeHalfWidthKcal,
  });

  /// The local day.
  final DateTime day;

  /// The measured weight, or `null` without a weigh-in.
  final double? weightKg;

  /// The trend weight of the day, or of the last weigh-in before it; `null`
  /// before the first weigh-in.
  final double? trendKg;

  /// Eaten kilocalories, or `null` when nothing was logged.
  final double? eatenKcal;

  /// Eaten nutrients, or `null` when nothing was logged.
  final ProgressMacros? macros;

  /// Whether the user paused the goal on this day.
  final bool isPauseDay;

  /// The calculated Verbrauch, or `null` before the first goal.
  final double? tdeeKcal;

  /// Half the width of the area in which the real Verbrauch probably lies.
  final double? tdeeHalfWidthKcal;
}

/// How certain the Verbrauch of a day is.
enum ProgressCertainty {
  /// The area is narrow.
  fairlySure,

  /// The area still narrows.
  gettingSurer,

  /// The area is wide.
  unsure,

  /// The last weigh-in is too long ago.
  notWeighed;

  /// The certainty for the distance [halfWidthKcal] from the line to the edge
  /// of the area, [daysWithoutWeighIn] days after the last weigh-in.
  static ProgressCertainty of({
    required double halfWidthKcal,
    required int daysWithoutWeighIn,
  }) {
    if (daysWithoutWeighIn >= _maxDaysWithoutWeighIn) return notWeighed;
    return switch (halfWidthKcal.round()) {
      <= _sureKcal => fairlySure,
      <= _unsureKcal => gettingSurer,
      _ => unsure,
    };
  }
}

const _maxDaysWithoutWeighIn = 7;
const _sureKcal = 250;
const _unsureKcal = 350;

/// Weight and Verbrauch per day for the days of the chosen goal.
@immutable
class ProgressTrends {
  /// Creates the trends.
  const new({
    required this.days,
    required this.way,
    required this.daysWithoutWeighIn,
    required this.nextCheckInDay,
    required this.isCheckInOpen,
    required this.today,
    required this.daysSinceWeighInBefore,
  });

  /// Days of the chosen goal without a gap, oldest first.
  final List<ProgressTrendDay> days;

  /// The way to the goal, or `null` without any weigh-in. An earlier goal and
  /// all goals have no goal to go to.
  final ProgressWay? way;

  /// Days from the last weigh-in, also one before [days], to the last of
  /// [days]; `null` without one.
  final int? daysWithoutWeighIn;

  /// Day on which the next Rückblick is due; `null` for an earlier goal.
  final DateTime? nextCheckInDay;

  /// Whether a Rückblick waits for the user.
  final bool isCheckInOpen;

  /// The current day; an earlier goal ends before it.
  final DateTime today;

  /// Days from the last weigh-in before [days] to the first of them; `null`
  /// without one.
  final int? daysSinceWeighInBefore;

  /// Whether the last of [days] is today.
  bool get endsToday => days.lastOrNull?.day == today;

  /// The first day with a trend weight.
  ProgressTrendDay? get firstWeighed =>
      days.where((day) => day.trendKg != null).firstOrNull;

  /// The trend weight of the last day.
  double? get lastTrendKg => days.lastOrNull?.trendKg;

  /// How certain the Verbrauch of the last day is; `null` without one.
  ProgressCertainty? get certainty {
    final width = days.lastOrNull?.tdeeHalfWidthKcal;
    if (width == null) return null;
    return ProgressCertainty.of(
      halfWidthKcal: width,
      daysWithoutWeighIn: daysWithoutWeighIn ?? days.length,
    );
  }
}
