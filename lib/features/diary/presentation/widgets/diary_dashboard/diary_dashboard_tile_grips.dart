import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The frame around the selected tile, as a phone's home screen frames a
/// widget: a thin line, and four thick corners when the tile resizes. Each
/// corner grabs the resize; its grab area reaches past the frame, so a
/// finger beside the corner still hits it.
class DiaryDashboardTileGrips extends StatelessWidget {
  /// Creates the corners of tile [tileId], [size] big, following [link].
  const new({
    required this.tileId,
    required this.link,
    required this.size,
    required this.resizable,
    required this.onResizeStart,
    required this.onResizeUpdate,
    required this.onResizeEnd,
    super.key,
  });

  /// The selected tile.
  final String tileId;

  /// Where the tile is.
  final LayerLink link;

  /// Size of the tile.
  final Size size;

  /// Whether the tile has several sizes; then the corners resize it.
  final bool resizable;

  /// The finger grabbed the corner at this alignment.
  final ValueChanged<Alignment> onResizeStart;

  /// The finger moved, in global coordinates.
  final ValueChanged<Offset> onResizeUpdate;

  /// The finger let go, or the system cancelled the resize.
  final VoidCallback onResizeEnd;

  static const List<Alignment> _corners = [
    Alignment.topLeft,
    Alignment.topRight,
    Alignment.bottomLeft,
    Alignment.bottomRight,
  ];

  @override
  Widget build(BuildContext context) {
    const outside = AppDashboard.gripOutside;
    final inside = math.min(
      AppDashboard.gripInside,
      size.shortestSide * AppDashboard.gripInsideShare,
    );
    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: link,
        showWhenUnlinked: false,
        offset: const Offset(-outside, -outside),
        child: SizedBox(
          width: size.width + 2 * outside,
          height: size.height + 2 * outside,
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _CornersPainter(
                      color: FoodLabelColors.of(context).ink,
                      corners: resizable,
                    ),
                  ),
                ),
              ),
              if (resizable)
                for (final corner in _corners)
                  Align(
                    key: ValueKey(corner),
                    alignment: corner,
                    child: Semantics(
                      button: true,
                      label: AppLocalizations.of(context)!
                          .diaryDashboardResizeTile,
                      child: RawGestureDetector(
                        key: corner == Alignment.bottomRight
                            ? DiaryDashboardKeys.resize(tileId)
                            : null,
                        behavior: HitTestBehavior.opaque,
                        gestures: {
                          _GrabRecognizer:
                              GestureRecognizerFactoryWithHandlers<
                                _GrabRecognizer
                              >(
                                _GrabRecognizer.new,
                                (r) => r
                                  ..onLongPressStart = ((_) =>
                                      onResizeStart(corner))
                                  ..onLongPressMoveUpdate = ((d) =>
                                      onResizeUpdate(d.globalPosition))
                                  ..onLongPressEnd = ((_) => onResizeEnd())
                                  ..onLongPressCancel = onResizeEnd,
                              ),
                        },
                        child: SizedBox.square(dimension: outside + inside),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grabs a resize corner as soon as the finger lands, before the page can
/// claim the drag as a scroll.
class _GrabRecognizer extends LongPressGestureRecognizer {
  new() : super(duration: AppDashboard.resizeDelay);
}

/// The frame's thin line, and a thick stroke around each of its corners.
class _CornersPainter extends CustomPainter {
  const new({required this.color, required this.corners});

  final Color color;
  final bool corners;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = AppDashboard.tileRadius + AppDashboard.frameGap;
    const arm = AppDashboard.gripArm;
    final tile = (Offset.zero & size).deflate(
      AppDashboard.gripOutside - AppDashboard.frameGap,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(tile, const Radius.circular(radius)),
      Paint()
        ..color = color.withValues(alpha: AppDashboard.frameLineOpacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppDashboard.editOutline,
    );
    if (!corners) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = AppDashboard.gripStroke;
    // The bottom right corner, mirrored into the other three.
    for (final (flipX, flipY) in [
      (1.0, 1.0),
      (-1.0, 1.0),
      (1.0, -1.0),
      (-1.0, -1.0),
    ]) {
      canvas
        ..save()
        ..translate(tile.center.dx, tile.center.dy)
        ..scale(flipX, flipY);
      final right = tile.width / 2;
      final bottom = tile.height / 2;
      canvas
        ..drawPath(
          Path()
            ..moveTo(right, bottom - radius - arm)
            ..lineTo(right, bottom - radius)
            ..arcToPoint(
              Offset(right - radius, bottom),
              radius: const Radius.circular(radius),
            )
            ..lineTo(right - radius - arm, bottom),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_CornersPainter old) =>
      old.color != color || old.corners != corners;
}
