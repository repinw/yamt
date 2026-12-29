import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';

/// Paints a dashed frame with round corners around its child.
class AppDashedFramePainter extends CustomPainter {
  /// Creates the painter of a frame with corners of [radius].
  const new({
    required this.color,
    required this.radius,
    this.dash = AppFoodLabel.dash,
    this.width = AppGraphit.dashedFrameWidth,
  });

  /// Colour of the dashes.
  final Color color;

  /// Corner radius of the frame.
  final double radius;

  /// Length of one dash and of the gap after it.
  final double dash;

  /// Width of the line.
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final frame = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(width / 2),
          Radius.circular(radius),
        ),
      );
    for (final metric in frame.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash * 2) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(AppDashedFramePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.dash != dash ||
      oldDelegate.width != width;
}
