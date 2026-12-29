import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_scale.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_line_paint.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_smooth_path.dart';

/// From this many days on to the next weigh-in the curve has a gap.
const int progressWeighInGapDays = 8;

/// Draws the weigh-ins with a thin soft curve and the trend as the strong
/// line.
class ProgressWeightPainter extends ProgressChartPainter {
  /// Creates the painter.
  const new({
    required super.period,
    required super.picked,
    required super.style,
  });

  List<ProgressTrendDay> get _days => period.trends.days;

  @override
  ProgressChartScale get scale {
    final values = [
      for (final day in period.days) ...[?day.weightKg, ?day.trendKg],
    ];
    return ProgressChartScale.around(
      low: values.isEmpty ? 0 : values.reduce(math.min),
      high: values.isEmpty ? 1 : values.reduce(math.max),
      steps: const [0.5, 1, 2, 5, 10, 20, 50],
    );
  }

  @override
  String lineLabel(double value) =>
      NumberFormat('0.#', style.locale).format(value);

  @override
  double? pointValue(ProgressTrendDay day) => day.weightKg ?? day.trendKg;

  @override
  void paintContent(Canvas canvas, ProgressChartPlot plot) {
    final trend = [
      for (var index = period.first; index <= period.last; index++)
        if (_days[index].trendKg case final kg?) (index, kg),
    ];
    // One day makes no line, so the trend is a point, under the weigh-in.
    if (trend case [(final index, final kg)]) {
      canvas.drawCircle(
        Offset(plot.x(index), plot.y(kg)),
        AppProgress.singleDayRadius,
        Paint()..color = style.colors.accent,
      );
    }
    // One weigh-in beyond each edge, so the curve runs on to it.
    final weighIns = [
      for (final (index, day) in _days.indexed)
        if (day.weightKg != null) index,
    ];
    final from = weighIns.lastIndexWhere((index) => index < period.first);
    final to = weighIns.indexWhere((index) => index > period.last);
    final shown = weighIns.sublist(
      math.max(from, 0),
      to < 0 ? weighIns.length : to + 1,
    );
    final runs = <List<int>>[];
    for (final index in shown) {
      if (runs.isEmpty || index - runs.last.last >= progressWeighInGapDays) {
        runs.add([]);
      }
      runs.last.add(index);
    }
    Offset point(int index) =>
        Offset(plot.x(index), plot.y(_days[index].weightKg!));
    final muted = style.colors.muted;
    for (final run in runs) {
      canvas.drawPath(
        progressSmoothPath([for (final index in run) point(index)]),
        progressLinePaint(muted, AppProgress.thinStroke),
      );
    }
    for (final index in shown) {
      canvas.drawCircle(
        point(index),
        AppProgress.weighInRadius,
        Paint()..color = muted,
      );
    }
    _paintTrend(canvas, plot, weighIns);
  }

  void _paintTrend(Canvas canvas, ProgressChartPlot plot, List<int> shown) {
    // The trend goes on from a weigh-in before the first day, too.
    final before = period.trends.daysSinceWeighInBefore;
    final weighIns = [if (before != null) -before, ...shown];
    if (weighIns.isEmpty) return;
    final paint = progressLinePaint(style.colors.accent, AppProgress.wayStroke);
    void draw(int from, int to, {required bool isDashed}) {
      final start = math.max(from, period.first);
      final end = math.min(to, period.last);
      final path = progressSmoothPath([
        for (var index = start; index <= end; index++)
          if (_days[index].trendKg case final kg?)
            Offset(plot.x(index), plot.y(kg)),
      ]);
      if (!isDashed) {
        canvas.drawPath(path, paint);
        return;
      }
      for (final metric in path.computeMetrics()) {
        for (
          var at = 0.0;
          at < metric.length;
          at += 2 * (AppProgress.dash + AppProgress.dashGap)
        ) {
          canvas.drawPath(
            metric.extractPath(
              at,
              at + AppProgress.dash + AppProgress.dashGap / 2,
            ),
            paint,
          );
        }
      }
    }

    var solidFrom = 0;
    final ends = [...weighIns.skip(1), _days.length - 1];
    for (final (position, index) in weighIns.indexed) {
      final next = ends[position];
      if (next - index < progressWeighInGapDays) continue;
      draw(solidFrom, index, isDashed: false);
      draw(index, next, isDashed: true);
      solidFrom = next;
    }
    draw(solidFrom, _days.length - 1, isDashed: false);
  }
}
