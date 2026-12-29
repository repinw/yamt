import 'package:meta/meta.dart';

/// The values that a chart covers, with round values for its lines.
@immutable
class ProgressChartScale {
  const new _({required this.low, required this.high, required this.step});

  /// Covers [low] to [high] with at most [maxLines] lines, one per step of
  /// [steps], which grow.
  factory around({
    required double low,
    required double high,
    required List<double> steps,
    int maxLines = 7,
  }) {
    var scale = ProgressChartScale._aligned(low, high, steps.last);
    for (final step in steps.reversed) {
      final finer = ProgressChartScale._aligned(low, high, step);
      if (finer.lines.length > maxLines) break;
      scale = finer;
    }
    return scale;
  }

  factory _aligned(double low, double high, double step) {
    final from = (low / step).floorToDouble() * step;
    final to = (high / step).ceilToDouble() * step;
    return ProgressChartScale._(
      low: from,
      high: to > from ? to : from + step,
      step: step,
    );
  }

  /// Value at the bottom of the chart.
  final double low;

  /// Value at the top of the chart.
  final double high;

  /// Distance between two lines.
  final double step;

  /// The values of the lines, from the bottom up.
  List<double> get lines => [
    for (var i = 0; low + i * step <= high + step / 100; i++) low + i * step,
  ];
}
