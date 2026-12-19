import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';

/// Paints the dashed frame in the plan colour around a plan: its row, or its
/// image in the image row.
class DiaryDashedFramePainter extends CustomPainter {
  /// Creates the painter of a frame with corners of [radius].
  const new({required this.color, required this.radius});

  /// Colour of the dashes.
  final Color color;

  /// Corner radius of the frame.
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppGraphit.dashedFrameWidth;
    final frame = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(AppGraphit.dashedFrameWidth / 2),
          Radius.circular(radius),
        ),
      );
    for (final metric in frame.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += AppFoodLabel.dash * 2) {
        canvas.drawPath(metric.extractPath(d, d + AppFoodLabel.dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DiaryDashedFramePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
