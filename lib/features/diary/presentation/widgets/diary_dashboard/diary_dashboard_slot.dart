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

/// What a slot reports while the user drags it or its resize handle, in
/// global coordinates.
typedef DiaryDashboardPointerCallback = void Function(Offset global);

/// One tile in the dashboard with its gestures: a long press enters edit
/// mode and drags; in edit mode a short hold drags and the corners hold the
/// buttons to hide the tile, swap its view, open its settings and resize.
class DiaryDashboardSlot extends StatelessWidget {
  /// Creates the slot of [tile].
  const new({
    required this.tile,
    required this.placement,
    required this.day,
    required this.editing,
    required this.lifted,
    required this.liftedHeight,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onResizeStart,
    required this.onResizeUpdate,
    required this.onResizeEnd,
    required this.onHide,
    required this.onStyle,
    required this.onSettings,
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

  /// The finger grabbed the resize handle.
  final VoidCallback onResizeStart;

  /// The finger moved on the resize handle.
  final DiaryDashboardPointerCallback onResizeUpdate;

  /// The finger left the resize handle, or the system cancelled it.
  final VoidCallback onResizeEnd;

  /// The tile should hide.
  final VoidCallback onHide;

  /// The menu that swaps the tile's view should open; null when the tile
  /// has one view at one size.
  final VoidCallback? onStyle;

  /// The tile's own settings should open; null when it has none.
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final body = IgnorePointer(
      ignoring: editing,
      child: DiaryDashboardTileBody(tile: tile, placement: placement, day: day),
    );

    // The detector stays while the tile is lifted: it carries the drag. It
    // takes the whole tile, also where the ignored body leaves gaps in edit
    // mode.
    return RawGestureDetector(
      key: DiaryDashboardKeys.tile(tile.id),
      behavior: HitTestBehavior.opaque,
      gestures: {
        LongPressGestureRecognizer: _dragGesture<LongPressGestureRecognizer>(
          LongPressGestureRecognizer.new,
        ),
        if (editing)
          _QuickHoldRecognizer: _dragGesture<_QuickHoldRecognizer>(
            _QuickHoldRecognizer.new,
          ),
      },
      child: switch ((lifted, editing)) {
        (true, _) => _Gap(height: placement.size.isWide ? liftedHeight : null),
        (false, false) => body,
        (false, true) => _EditChrome(
          tile: tile,
          wide: placement.size.isWide,
          onHide: onHide,
          onStyle: onStyle,
          onSettings: onSettings,
          onResizeStart: onResizeStart,
          onResizeUpdate: onResizeUpdate,
          onResizeEnd: onResizeEnd,
          child: body,
        ),
      },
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

/// The outline and the corner buttons of a tile in edit mode, over the
/// tile: hide, swap the view, settings and the resize handle.
class _EditChrome extends StatelessWidget {
  const new({
    required this.tile,
    required this.wide,
    required this.onHide,
    required this.onStyle,
    required this.onSettings,
    required this.onResizeStart,
    required this.onResizeUpdate,
    required this.onResizeEnd,
    required this.child,
  });

  final DiaryDashboardTile tile;
  final bool wide;
  final VoidCallback onHide;
  final VoidCallback? onStyle;
  final VoidCallback? onSettings;
  final VoidCallback onResizeStart;
  final DiaryDashboardPointerCallback onResizeUpdate;
  final VoidCallback onResizeEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                  color: colors.ink,
                  width: AppDashboard.editOutline,
                ),
              ),
            ),
          ),
        ),
        // Big, in one row at the bottom end; they shrink together on a
        // tile too small for them. The resize handle ends the row.
        Positioned.fill(
          child: Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.bottomEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionButton(
                    key: DiaryDashboardKeys.hideTile(tile.id),
                    icon: Icons.visibility_off_rounded,
                    tooltip: l10n.diaryDashboardHideTile,
                    onTap: onHide,
                  ),
                  if (onStyle != null)
                    _ActionButton(
                      key: DiaryDashboardKeys.menu(tile.id),
                      icon: Icons.swap_horiz_rounded,
                      tooltip: l10n.diaryDashboardModesLabel,
                      onTap: onStyle,
                    ),
                  if (onSettings != null)
                    _ActionButton(
                      key: DiaryDashboardKeys.settings(tile.id),
                      icon: Icons.tune_rounded,
                      tooltip: l10n.homeSettings,
                      onTap: onSettings,
                    ),
                  if (tile.sizes.length > 1)
                    RawGestureDetector(
                      gestures: {
                        _GrabRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                              _GrabRecognizer
                            >(
                              _GrabRecognizer.new,
                              (r) => r
                                ..onLongPressStart = ((_) => onResizeStart())
                                ..onLongPressMoveUpdate = ((d) =>
                                    onResizeUpdate(d.globalPosition))
                                ..onLongPressEnd = ((_) => onResizeEnd())
                                ..onLongPressCancel = onResizeEnd,
                            ),
                      },
                      child: _ActionButton(
                        key: DiaryDashboardKeys.resize(tile.id),
                        icon: Icons.open_in_full_rounded,
                        tooltip: l10n.diaryDashboardResizeTile,
                        onTap: null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A big round button in the row at the bottom end of a tile in edit mode.
class _ActionButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _EditButton(
    icon: icon,
    tooltip: tooltip,
    alignment: AlignmentDirectional.center,
    size: AppDashboard.actionButtonSize,
    iconSize: AppDashboard.actionButtonIcon,
    onTap: onTap,
  );
}

/// A round button on a tile in edit mode, by default in a corner.
class _EditButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    this.alignment = AlignmentDirectional.topEnd,
    this.size = AppDashboard.editButtonSize,
    this.iconSize = AppDashboard.editButtonIcon,
    this.onTap,
    super.key,
  });

  final double size;
  final double iconSize;

  final IconData icon;
  final String tooltip;
  final AlignmentDirectional alignment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: AppSizes.minTapTarget,
          child: Padding(
            padding: EdgeInsets.zero,
            child: Align(
              alignment: alignment,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.ink,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: size,
                  child: Icon(icon, size: iconSize, color: colors.paper),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
