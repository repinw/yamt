import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

/// The frame around the selected tile, as a phone's home screen frames a
/// widget: a thin line, and four thick corners when the tile resizes. It
/// fills the box it is put in, which reaches a little past the tile.
class DiaryDashboardFrame extends StatelessWidget {
  /// Creates the frame in [color]; [corners] tells whether the tile resizes.
  const new({required this.color, required this.corners, super.key});

  /// Colour of the line and the corners.
  final Color color;

  /// Whether the tile resizes; then the corners are thick.
  final bool corners;

  @override
  Widget build(BuildContext context) {
    const radius = AppDashboard.tileRadius + AppDashboard.frameGap;
    return Stack(
      key: DiaryTileEditKeys.frame,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: color.withValues(alpha: AppDashboard.frameLineOpacity),
                width: AppDashboard.editOutline,
              ),
            ),
          ),
        ),
        if (corners)
          for (final (index, corner) in _corners.indexed)
            Positioned(
              left: corner.x < 0 ? 0 : null,
              right: corner.x > 0 ? 0 : null,
              top: corner.y < 0 ? 0 : null,
              bottom: corner.y > 0 ? 0 : null,
              child: CustomPaint(
                key: DiaryTileEditKeys.frameCorner(index),
                size: const Size.square(radius + AppDashboard.gripArm),
                painter: _CornerPainter(color: color, corner: corner),
              ),
            ),
      ],
    );
  }

  static const List<Alignment> _corners = [
    Alignment.topLeft,
    Alignment.topRight,
    Alignment.bottomLeft,
    Alignment.bottomRight,
  ];
}

/// One thick corner: the bend of the frame and a short arm on each side.
class _CornerPainter extends CustomPainter {
  const new({required this.color, required this.corner});

  final Color color;

  /// Which corner of the frame it is; the bottom right one is drawn and
  /// mirrored into the others.
  final Alignment corner;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = AppDashboard.tileRadius + AppDashboard.frameGap;
    const arm = AppDashboard.gripArm;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(corner.x, corner.y);
    final right = size.width / 2;
    final bottom = size.height / 2;
    canvas.drawPath(
      Path()
        ..moveTo(right, bottom - radius - arm)
        ..lineTo(right, bottom - radius)
        ..arcToPoint(
          Offset(right - radius, bottom),
          radius: const Radius.circular(radius),
        )
        ..lineTo(right - radius - arm, bottom),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = AppDashboard.gripStroke,
    );
  }

  @override
  bool shouldRepaint(_CornerPainter old) =>
      old.color != color || old.corner != corner;
}
