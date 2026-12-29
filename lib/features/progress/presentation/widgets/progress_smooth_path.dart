import 'dart:math' as math;
import 'dart:ui';

/// A soft curve through all [points], which run from left to right.
///
/// Between two points it never rises above the higher or falls below the
/// lower one, so it shows no value that nobody measured.
Path progressSmoothPath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  if (points.length == 1) return path;
  final slopes = [
    for (var i = 1; i < points.length; i++)
      (points[i].dy - points[i - 1].dy) / (points[i].dx - points[i - 1].dx),
  ];
  // Flat at every high and low, else at most three times the flatter side.
  double tangent(int index) {
    if (index == 0) return slopes.first;
    if (index == slopes.length) return slopes.last;
    final (before, after) = (slopes[index - 1], slopes[index]);
    if (before * after <= 0) return 0;
    final limit = 3 * math.min(before.abs(), after.abs());
    return ((before + after) / 2).clamp(-limit, limit).toDouble();
  }

  for (var i = 1; i < points.length; i++) {
    final (from, to) = (points[i - 1], points[i]);
    final third = (to.dx - from.dx) / 3;
    path.cubicTo(
      from.dx + third,
      from.dy + tangent(i - 1) * third,
      to.dx - third,
      to.dy - tangent(i) * third,
      to.dx,
      to.dy,
    );
  }
  return path;
}
