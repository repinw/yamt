import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_body.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What a slot reports while the user drags it or its resize corner, in
/// global coordinates.
typedef DiaryDashboardPointerCallback = void Function(Offset global);

/// One tile in the dashboard with its gestures: a long press enters edit
/// mode, selects the tile and drags; in edit mode a short hold drags, a tap
/// selects, and the selected tile's highlighted corner resizes.
class DiaryDashboardSlot extends StatelessWidget {
  /// Creates the slot of [tile].
  const new({
    required this.tile,
    required this.placement,
    required this.day,
    required this.editing,
    required this.selected,
    required this.link,
    required this.lifted,
    required this.liftedHeight,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onResizeStart,
    required this.onResizeUpdate,
    required this.onResizeEnd,
    required this.onSelect,
    super.key,
  });

  /// The tile.
  final DiaryDashboardTile tile;

  /// Its size and mode.
  final DiaryTilePlacement placement;

  /// Normalized diary day.
  final DateTime day;

  /// Whether the dashboard is in edit mode.
  final bool editing;

  /// Whether this is the one tile the action bar belongs to.
  final bool selected;

  /// Where the action bar finds the tile.
  final LayerLink link;

  /// Whether the tile follows the finger, so its cell shows a gap.
  final bool lifted;

  /// Height of the gap a lifted wide tile leaves.
  final double liftedHeight;

  /// A drag of the tile started.
  final DiaryDashboardPointerCallback onDragStart;

  /// The finger moved during a drag of the tile.
  final DiaryDashboardPointerCallback onDragUpdate;

  /// The drag of the tile ended or was cancelled.
  final VoidCallback onDragEnd;

  /// The finger grabbed the resize corner.
  final VoidCallback onResizeStart;

  /// The finger moved on the resize corner.
  final DiaryDashboardPointerCallback onResizeUpdate;

  /// The finger left the resize corner, or the system cancelled it.
  final VoidCallback onResizeEnd;

  /// The tile was tapped in edit mode.
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final body = IgnorePointer(
      ignoring: editing,
      child: DiaryDashboardTileBody(tile: tile, placement: placement, day: day),
    );

    // The detector stays while the tile is lifted: it carries the drag. It
    // takes the whole tile, also where the ignored body leaves gaps in edit
    // mode.
    return CompositedTransformTarget(
      link: link,
      child: RawGestureDetector(
        key: DiaryDashboardKeys.tile(tile.id),
        behavior: HitTestBehavior.opaque,
        gestures: {
          LongPressGestureRecognizer: _dragGesture<LongPressGestureRecognizer>(
            LongPressGestureRecognizer.new,
          ),
          if (editing) ...{
            _QuickHoldRecognizer: _dragGesture<_QuickHoldRecognizer>(
              _QuickHoldRecognizer.new,
            ),
            TapGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                  TapGestureRecognizer.new,
                  (r) => r.onTap = onSelect,
                ),
          },
        },
        child: switch ((lifted, editing)) {
          (true, _) => _Gap(
            height: placement.size.isWide ? liftedHeight : null,
          ),
          (false, false) => body,
          (false, true) => _EditChrome(
            tile: tile,
            wide: placement.size.isWide,
            selected: selected,
            onResizeStart: onResizeStart,
            onResizeUpdate: onResizeUpdate,
            onResizeEnd: onResizeEnd,
            child: body,
          ),
        },
      ),
    );
  }

  GestureRecognizerFactoryWithHandlers<T>
  _dragGesture<T extends LongPressGestureRecognizer>(T Function() create) =>
      GestureRecognizerFactoryWithHandlers<T>(
        create,
        (r) => r
          ..onLongPressStart = ((d) => onDragStart(d.globalPosition))
          ..onLongPressMoveUpdate = ((d) => onDragUpdate(d.globalPosition))
          ..onLongPressEnd = ((_) => onDragEnd())
          // Also when the system cancels the drag; a cancel before the hold
          // is over finds no drag.
          ..onLongPressCancel = onDragEnd,
      );
}

/// The short hold that drags a tile in edit mode.
class _QuickHoldRecognizer extends LongPressGestureRecognizer {
  new() : super(duration: AppDashboard.editDragDelay);
}

/// Grabs the resize handle as soon as the finger lands, before the page
/// can claim the drag as a scroll.
class _GrabRecognizer extends LongPressGestureRecognizer {
  new() : super(duration: AppDashboard.resizeDelay);
}

/// The cell a lifted tile leaves, at [height] for a wide tile.
class _Gap extends StatelessWidget {
  const new({required this.height});

  final double? height;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FoodLabelColors.of(context).track,
        borderRadius: BorderRadius.circular(AppDashboard.tileRadius),
      ),
      child: height == null
          ? const SizedBox.expand()
          : SizedBox(width: double.infinity, height: height),
    );
  }
}

/// The outline of a tile in edit mode, thin until the tile is selected,
/// and the selected tile's highlighted corner that resizes it.
class _EditChrome extends StatelessWidget {
  const new({
    required this.tile,
    required this.wide,
    required this.selected,
    required this.onResizeStart,
    required this.onResizeUpdate,
    required this.onResizeEnd,
    required this.child,
  });

  final DiaryDashboardTile tile;
  final bool wide;
  final bool selected;
  final VoidCallback onResizeStart;
  final DiaryDashboardPointerCallback onResizeUpdate;
  final VoidCallback onResizeEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Stack(
      fit: wide ? StackFit.loose : StackFit.expand,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDashboard.tileRadius),
                border: Border.all(
                  color: selected ? colors.ink : colors.rule,
                  width: selected
                      ? AppDashboard.selectedOutline
                      : AppDashboard.editOutline,
                ),
              ),
            ),
          ),
        ),
        if (selected && tile.sizes.length > 1)
          PositionedDirectional(
            bottom: 0,
            end: 0,
            child: Semantics(
              button: true,
              label: AppLocalizations.of(context)!.diaryDashboardResizeTile,
              child: RawGestureDetector(
                key: DiaryDashboardKeys.resize(tile.id),
                behavior: HitTestBehavior.opaque,
                gestures: {
                  _GrabRecognizer:
                      GestureRecognizerFactoryWithHandlers<_GrabRecognizer>(
                        _GrabRecognizer.new,
                        (r) => r
                          ..onLongPressStart = ((_) => onResizeStart())
                          ..onLongPressMoveUpdate = ((d) =>
                              onResizeUpdate(d.globalPosition))
                          ..onLongPressEnd = ((_) => onResizeEnd())
                          ..onLongPressCancel = onResizeEnd,
                      ),
                },
                child: CustomPaint(
                  size: const Size.square(AppSizes.minTapTarget),
                  painter: _GripPainter(
                    color: colors.accent,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The highlighted bottom end corner of the selected tile: a thick stroke
/// along the outline, so it reads as the place to pull.
class _GripPainter extends CustomPainter {
  const new({required this.color, required this.rtl});

  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = AppDashboard.tileRadius;
    const arm = AppDashboard.gripArm;
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final path = Path()
      ..moveTo(size.width, size.height - radius - arm)
      ..lineTo(size.width, size.height - radius)
      ..arcToPoint(
        Offset(size.width - radius, size.height),
        radius: const Radius.circular(radius),
      )
      ..lineTo(size.width - radius - arm, size.height);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = AppDashboard.gripStroke,
    );
  }

  @override
  bool shouldRepaint(_GripPainter old) => old.color != color || old.rtl != rtl;
}
