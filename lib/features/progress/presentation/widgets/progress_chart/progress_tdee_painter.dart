import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_scale.dart';

/// Draws the Verbrauch with its area over one bar per week of what was eaten.
class ProgressTdeePainter extends ProgressChartPainter {
  /// Creates the painter.
  const new({
    required super.period,
    required super.picked,
    required super.style,
  });

  @override
  ProgressChartScale get scale => ProgressChartScale.around(
    // Bars start at zero, or their lengths would say something wrong.
    low: 0,
    high: [
      1.0,
      for (final day in period.days)
        (day.tdeeKcal ?? 0) + (day.tdeeHalfWidthKcal ?? 0),
      for (final week in period.eatenWeeks) week.kcal,
    ].reduce(math.max),
    steps: const [500, 1000, 2000, 5000],
    maxLines: 6,
  );

  @override
  String lineLabel(double value) => value == 0
      ? ''
      : NumberFormat.decimalPattern(style.locale).format(value.round());

  @override
  double? pointValue(ProgressTrendDay day) => day.tdeeKcal;

  @override
  void paintContent(Canvas canvas, ProgressChartPlot plot) {
    final bar = Paint()
      ..color = style.colors.muted.withValues(
        alpha: AppProgress.eatenBarOpacity,
      );
    final half = plot.dayWidth / 2;
    for (final week in period.eatenWeeks) {
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          plot.x(week.first) - half + AppProgress.thinStroke,
          plot.y(week.kcal),
          plot.x(week.last) + half - AppProgress.thinStroke,
          plot.area.bottom,
          topLeft: const Radius.circular(AppRadius.xs),
          topRight: const Radius.circular(AppRadius.xs),
        ),
        bar,
      );
    }
    final known = [
      for (var index = period.first; index <= period.last; index++)
        if (period.trends.days[index] case ProgressTrendDay(
          :final tdeeKcal?,
          :final tdeeHalfWidthKcal?,
        ))
          (plot.x(index), tdeeKcal, tdeeHalfWidthKcal),
    ];
    if (known.isEmpty) return;
    // One day makes no line, so it is a point on a bar for the area.
    if (known case [(final x, final kcal, final half)]) {
      const radius = AppProgress.singleDayRadius;
      canvas
        ..drawRect(
          Rect.fromLTRB(
            x - radius,
            plot.y(kcal + half),
            x + radius,
            plot.y(kcal - half),
          ),
          Paint()
            ..color = style.colors.accent.withValues(
              alpha: AppProgress.areaOpacity,
            ),
        )
        ..drawCircle(
          Offset(x, plot.y(kcal)),
          radius,
          Paint()..color = style.colors.ink,
        );
      return;
    }
    canvas
      ..drawPath(
        Path()..addPolygon([
          for (final (x, kcal, half) in known) Offset(x, plot.y(kcal + half)),
          for (final (x, kcal, half) in known.reversed)
            Offset(x, plot.y(kcal - half)),
        ], true),
        Paint()
          ..color = style.colors.accent.withValues(
            alpha: AppProgress.areaOpacity,
          ),
      )
      ..drawPath(
        Path()..addPolygon([
          for (final (x, kcal, _) in known) Offset(x, plot.y(kcal)),
        ], false),
        Paint()
          ..color = style.colors.ink
          ..strokeWidth = AppProgress.trendStroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
  }
}
