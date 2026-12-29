import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';

/// The paint of a line in [color] with round ends and corners.
Paint progressLinePaint(Color color, double width) => Paint()
  ..color = color
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..style = PaintingStyle.stroke;

/// Paints a dashed line on [canvas].
void paintProgressDashedLine(
  Canvas canvas,
  Offset from,
  Offset to,
  Paint paint,
) {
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
