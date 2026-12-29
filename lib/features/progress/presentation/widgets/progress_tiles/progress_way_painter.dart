import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_smooth_path.dart';

/// Paints the trend up to today, the dashed way on with its wedge, and the
/// goal as its end or as a line.
class ProgressWayPainter extends CustomPainter {
  /// Creates the painter.
  const new({
    required this.past,
    required this.todayShare,
    required this.aheadKg,
    required this.spreadKg,
    required this.goalLineKg,
    required this.reachesGoal,
    required this.startLabel,
    required this.todayLabel,
    required this.goalLabel,
    required this.lineColor,
    required this.inkColor,
    required this.aheadColor,
    required this.wedgeColor,
    required this.surface,
    required this.startStyle,
    required this.labelStyle,
    required this.textScaler,
    required this.textDirection,
  });

  /// Trend weights with their place between the start, 0, and today, 1.
  final List<(double, double)> past;

  /// Share of the width that the days up to today take.
  final double todayShare;

  /// Weight at the end of the dashed way, or `null` without one.
  final double? aheadKg;

  /// How far the wedge opens at the end of the way, up and down.
  final double spreadKg;

  /// The goal weight drawn as a line across, or `null`.
  final double? goalLineKg;

  /// Whether the way ends at the goal.
  final bool reachesGoal;

  /// Weight at the start.
  final String startLabel;

  /// Word at the last point, or `null` without one.
  final String? todayLabel;

  /// The goal weight as text.
  final String? goalLabel;

  /// Color of the trend.
  final Color lineColor;

  /// Color of the points and the goal.
  final Color inkColor;

  /// Color of the dashed way.
  final Color aheadColor;

  /// Color of the wedge.
  final Color wedgeColor;

  /// Color of the tile, for the rings around the points.
  final Color surface;

  /// Style of [startLabel].
  final TextStyle? startStyle;

  /// Style of the other labels.
  final TextStyle? labelStyle;

  /// Scale of the labels.
  final TextScaler textScaler;

  /// Direction of the labels.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final labelHeight = _label(startLabel, labelStyle).height;
    final ahead = aheadKg;
    final goalLine = goalLineKg;
    final values = [
      for (final (_, kg) in past) kg,
      if (ahead != null) ...[ahead - spreadKg, ahead + spreadKg],
      ?goalLine,
    ];
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final range = math.max(high - low, AppProgress.minRangeKg);
    final middle = (low + high) / 2;
    const inset = AppProgress.wayPointRadius + AppProgress.trendStroke;
    final top = labelHeight + inset;
    // Only a rising way needs room for the word below the last point.
    final rises = (ahead ?? past.last.$2) > past.last.$2;
    final height = size.height - top - inset - (rises ? labelHeight : 0);
    double y(double kg) => top + (0.5 - (kg - middle) / range) * height;
    final width = size.width - 2 * inset;
    double x(double share) => inset + share * width;

    final points = _thin([
      for (final (share, kg) in past) Offset(x(share * todayShare), y(kg)),
    ]);
    final today = points.last;

    if (goalLine != null) {
      final lineY = y(goalLine);
      _dashed(
        canvas,
        Offset(0, lineY),
        Offset(size.width, lineY),
        _stroke(inkColor, AppProgress.baseStroke),
      );
      if (goalLabel case final text?) {
        final label = _label(text, labelStyle);
        final above = lineY - label.height - AppSpacing.tight;
        // The label leaves the side to which the trend runs.
        label.paint(
          canvas,
          Offset(
            size.width - label.width,
            goalLine <= middle ? above : lineY + AppSpacing.tight,
          ),
        );
      }
    }

    if (ahead != null) {
      final end = Offset(x(1), y(ahead));
      if (spreadKg > 0) {
        canvas.drawPath(
          Path()
            ..moveTo(today.dx, today.dy)
            ..lineTo(end.dx, y(ahead + spreadKg))
            ..lineTo(end.dx, y(ahead - spreadKg))
            ..close(),
          Paint()..color = wedgeColor,
        );
      }
      _dashed(canvas, today, end, _stroke(aheadColor, AppProgress.baseStroke));
      if (reachesGoal) {
        canvas
          ..drawCircle(
            end,
            AppProgress.wayPointRadius,
            Paint()..color = surface,
          )
          ..drawCircle(
            end,
            AppProgress.wayPointRadius,
            _stroke(inkColor, AppProgress.trendStroke),
          );
        if (goalLabel case final text?) {
          final label = _label(text, labelStyle);
          label.paint(
            canvas,
            Offset(
              size.width - label.width,
              // Clear of the way where the label begins.
              math.min(
                    y(ahead + spreadKg),
                    Offset.lerp(
                      today,
                      Offset(end.dx, y(ahead + spreadKg)),
                      ((size.width - label.width - today.dx) /
                              (end.dx - today.dx))
                          .clamp(0, 1),
                    )!.dy,
                  ) -
                  label.height -
                  AppSpacing.tight,
            ),
          );
        }
      }
    }

    canvas
      ..drawPath(
        progressSmoothPath(points),
        _stroke(lineColor, AppProgress.wayStroke),
      )
      ..drawCircle(
        today,
        AppProgress.wayPointRadius + AppProgress.trendStroke,
        Paint()..color = surface,
      )
      ..drawCircle(
        today,
        AppProgress.wayPointRadius,
        Paint()..color = inkColor,
      );

    final next = ahead ?? past.last.$2;
    if (todayLabel case final text?) {
      final label = _label(text, labelStyle);
      final before = points.length > 1 ? points[points.length - 2] : today;
      // The word stands on the side that the line leaves free.
      final isBelow = y(next) < today.dy || before.dy < today.dy - 1;
      final below = today.dy + inset + AppSpacing.xxs;
      final above = today.dy - inset - label.height - AppSpacing.xxs;
      final useBelow = ahead == null
          ? isBelow && below + label.height <= size.height
          : y(next) < today.dy;
      label.paint(
        canvas,
        Offset(
          // A falling line leaves the upper right of the point free.
          (today.dx -
                  (before.dy < today.dy && !useBelow
                      ? AppSpacing.xs
                      : label.width / 2))
              .clamp(0, size.width - label.width),
          useBelow ? below : above,
        ),
      );
    }
    final start = _label(startLabel, startStyle);
    final falls = points.last.dy >= points.first.dy;
    if (points.length > 1) {
      start.paint(
        canvas,
        Offset(
          0,
          falls
              ? points.first.dy + inset + AppSpacing.xs
              : points.first.dy - inset - start.height - AppSpacing.xs,
        ),
      );
    }
  }

  /// Keeps a calm line: no more points than the width can show.
  List<Offset> _thin(List<Offset> points) {
    final step = (points.length / AppProgress.wayPoints).ceil();
    return [
      for (final (index, point) in points.indexed)
        if ((points.length - 1 - index) % step == 0 || index == 0) point,
    ];
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;

  void _dashed(Canvas canvas, Offset from, Offset to, Paint paint) {
    final length = (to - from).distance;
    if (length == 0) return;
    final unit = (to - from) / length;
    for (
      var at = 0.0;
      at < length;
      at += AppProgress.dash + AppProgress.dashGap
    ) {
      canvas.drawLine(
        from + unit * at,
        from + unit * math.min(at + AppProgress.dash, length),
        paint,
      );
    }
  }

  TextPainter _label(String text, TextStyle? style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textScaler: textScaler,
    textDirection: textDirection,
  )..layout();

  @override
  bool shouldRepaint(ProgressWayPainter oldDelegate) =>
      !listEquals(oldDelegate.past, past) ||
      oldDelegate.todayShare != todayShare ||
      oldDelegate.aheadKg != aheadKg ||
      oldDelegate.spreadKg != spreadKg ||
      oldDelegate.goalLineKg != goalLineKg ||
      oldDelegate.reachesGoal != reachesGoal ||
      oldDelegate.startLabel != startLabel ||
      oldDelegate.todayLabel != todayLabel ||
      oldDelegate.goalLabel != goalLabel ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.inkColor != inkColor ||
      oldDelegate.aheadColor != aheadColor ||
      oldDelegate.surface != surface ||
      oldDelegate.startStyle != startStyle ||
      oldDelegate.labelStyle != labelStyle ||
      oldDelegate.textScaler != textScaler;
}
