import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The grab areas on the four corners of the selected tile's frame. Each
/// corner grabs the resize; its grab area reaches past the frame, so a
/// finger beside the corner still hits it.
class DiaryDashboardTileGrips extends StatelessWidget {
  /// Creates the corners of tile [tileId], [size] big, following [link].
  const new({
    required this.tileId,
    required this.link,
    required this.size,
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
                                ..onGrab = (() => onResizeStart(corner))
                                ..onMove = onResizeUpdate
                                ..onRelease = onResizeEnd,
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

/// Grabs a resize corner the moment the finger lands: it wins the gesture
/// at once, so the page cannot claim the drag as a scroll first.
class _GrabRecognizer extends OneSequenceGestureRecognizer {
  new();

  /// The finger landed on the corner.
  VoidCallback? onGrab;

  /// The finger moved, in global coordinates.
  ValueChanged<Offset>? onMove;

  /// The finger let go, or the system cancelled the gesture.
  VoidCallback? onRelease;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    startTrackingPointer(event.pointer, event.transform);
    resolve(GestureDisposition.accepted);
    onGrab?.call();
  }

  @override
  void handleEvent(PointerEvent event) {
    switch (event) {
      case PointerMoveEvent():
        onMove?.call(event.position);
      case PointerUpEvent() || PointerCancelEvent():
        stopTrackingPointer(event.pointer);
        onRelease?.call();
      default:
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'grab';
}
