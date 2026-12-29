import 'package:meta/meta.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';

/// Average eaten kilocalories of the days from `first` to `last`, positions
/// in the days of the trends.
typedef ProgressEatenWeek = ({int first, int last, double kcal});

/// Changes and averages of the days from [first] to [last] of [trends].
@immutable
class ProgressTrendPeriod {
  /// Creates the period; [first] and [last] are positions in the days.
  const new({required this.trends, required this.first, required this.last});

  /// Weight and Verbrauch per day.
  final ProgressTrends trends;

  /// First day of the period.
  final int first;

  /// Last day of the period.
  final int last;

  /// The days of the period, oldest first.
  Iterable<ProgressTrendDay> get days => trends.days.getRange(first, last + 1);

  /// The trend weight at the start, or at the first weigh-in after it.
  double? get fromKg => days.map((day) => day.trendKg).nonNulls.firstOrNull;

  /// The trend weight at the end.
  double? get toKg => trends.days[last].trendKg;

  /// Whether what was eaten on the day at [index] counts for an average:
  /// logged, no pause, and not today, which is not over yet.
  bool _counts(int index) {
    final day = trends.days[index];
    final isToday = trends.endsToday && index == trends.days.length - 1;
    return day.eatenKcal != null && !day.isPauseDay && !isToday;
  }

  Iterable<ProgressTrendDay> _counting(int from, int to) sync* {
    for (var index = from; index <= to; index++) {
      if (_counts(index)) yield trends.days[index];
    }
  }

  /// What was eaten per counting day, or `null` without one.
  ({double kcal, ProgressMacros macros})? get eatenPerDay {
    final counting = _counting(first, last).toList(growable: false);
    if (counting.isEmpty) return null;
    double average(double Function(ProgressTrendDay day) value) =>
        counting.fold<double>(0, (sum, day) => sum + value(day)) /
        counting.length;
    return (
      kcal: average((day) => day.eatenKcal ?? 0),
      macros: (
        fat: average((day) => day.macros?.fat ?? 0),
        carbs: average((day) => day.macros?.carbs ?? 0),
        protein: average((day) => day.macros?.protein ?? 0),
      ),
    );
  }

  /// The average eaten per week, oldest first. The weeks count back from the
  /// last day of the trends, so they stay the same in every period.
  List<ProgressEatenWeek> get eatenWeeks {
    final weeks = <ProgressEatenWeek>[];
    for (
      var end = trends.days.length - 1;
      end >= first;
      end -= DateTime.daysPerWeek
    ) {
      final start = end - DateTime.daysPerWeek + 1;
      if (start > last) continue;
      final from = start < 0 ? 0 : start;
      final counting = _counting(from, end).toList(growable: false);
      if (counting.isEmpty) continue;
      weeks.add((
        first: from,
        last: end,
        kcal:
            counting.fold<double>(0, (sum, day) => sum + day.eatenKcal!) /
            counting.length,
      ));
    }
    return weeks.reversed.toList(growable: false);
  }
}
