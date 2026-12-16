import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_dim.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_frame.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_stack.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_body.dart';

/// What a slot reports while the user drags it or its resize corner, in
/// global coordinates.
typedef DiaryDashboardPointerCallback = void Function(Offset global);

/// One tile in the dashboard with its gestures: a long press enters edit
/// mode, selects the tile and drags; in edit mode a short hold drags, a tap
/// selects. The dashboard draws the selected tile's resize corners.
class DiaryDashboardSlot extends StatelessWidget {
  /// Creates the slot of [tile].
  const new({
    required this.tile,
    required this.placement,
    required this.day,
    required this.editing,
    required this.selected,
    required this.dimmed,
    required this.link,
    required this.lifted,
    required this.liftedHeight,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onSelect,
    this.stack = const [],
    this.stackPage = 0,
    this.onStackPage,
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

  /// Whether a dim layer lies over the tile, because a menu of another tile
  /// is open.
  final bool dimmed;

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

  /// The tile was tapped in edit mode.
  final VoidCallback onSelect;

  /// The tiles stacked on this one; the user swipes between them.
  final List<DiaryDashboardTile> stack;

  /// The tile of the stack in front; 0 is [tile].
  final int stackPage;

  /// The user swiped the stack to the tile at this index; 0 is [tile].
  final ValueChanged<int>? onStackPage;

  @override
  Widget build(BuildContext context) {
    Widget page(DiaryDashboardTile tile, DiaryTilePlacement placement) =>
        IgnorePointer(
          ignoring: editing,
          child: DiaryDashboardTileBody(
            tile: tile,
            placement: placement,
            day: day,
            stacked: stack.isNotEmpty,
          ),
        );
    // Edit mode ignores what is inside a tile, but a stack still swipes.
    final body = stack.isEmpty
        ? page(tile, placement)
        : DiaryDashboardStack(
            key: ValueKey(stack.length),
            initialPage: stackPage,
            onPage: (index) => onStackPage?.call(index),
            pages: [
              page(tile, placement),
              for (final stacked in stack)
                page(
                  stacked,
                  DiaryTilePlacement(
                    id: stacked.id,
                    size: placement.size,
                    mode:
                        placement.stackModes[stacked.id] ??
                        stacked.spec.defaultMode,
                  ),
                ),
            ],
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
            wide: placement.size.isWide,
            selected: selected,
            dimmed: dimmed,
            resizable: tile.sizes.length > 1,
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

/// The outline of a tile in edit mode, and the frame of the selected one.
class _EditChrome extends StatelessWidget {
  const new({
    required this.wide,
    required this.selected,
    required this.dimmed,
    required this.resizable,
    required this.child,
  });

  final bool wide;
  final bool selected;
  final bool dimmed;
  final bool resizable;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Stack(
      fit: wide ? StackFit.loose : StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              key: DiaryTileEditKeys.outline,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDashboard.tileRadius),
                border: Border.all(
                  color: colors.rule,
                  width: AppDashboard.editOutline,
                ),
              ),
            ),
          ),
        ),
        if (dimmed) const Positioned.fill(child: DiaryDashboardDim()),
        if (selected)
          Positioned(
            left: -AppDashboard.frameGap,
            top: -AppDashboard.frameGap,
            right: -AppDashboard.frameGap,
            bottom: -AppDashboard.frameGap,
            child: IgnorePointer(
              child: DiaryDashboardFrame(color: colors.ink, corners: resizable),
            ),
          ),
      ],
    );
  }
}
