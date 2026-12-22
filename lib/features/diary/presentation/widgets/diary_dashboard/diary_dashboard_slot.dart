import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_background.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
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
    required this.pages,
    required this.front,
    required this.onFront,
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

  /// The tiles the slot shows, [tile] and the tiles stacked on it that have
  /// something to show; the user swipes between them.
  final List<DiaryDashboardTile> pages;

  /// The id of the tile of the stack in front.
  final String front;

  /// The user swiped the stack to the tile with this id.
  final ValueChanged<String> onFront;

  DiaryDashboardTile get _frontTile =>
      pages.firstWhere((p) => p.id == front, orElse: () => tile);

  String get _frontMode => _frontTile.id == tile.id
      ? placement.mode
      : placement.stackModes[_frontTile.id] ?? _frontTile.spec.defaultMode;

  /// The air the page leaves around the slot, outside its box.
  EdgeInsets get air => _frontTile.airAround(_frontMode);

  @override
  Widget build(BuildContext context) {
    Widget pageOf(DiaryDashboardTile shown) => IgnorePointer(
      ignoring: editing,
      child: DiaryDashboardTileBody(
        tile: shown,
        placement: shown.id == tile.id
            ? placement
            : DiaryTilePlacement(
                id: shown.id,
                size: placement.size,
                mode: placement.stackModes[shown.id] ?? shown.spec.defaultMode,
              ),
        day: day,
        stacked: pages.length > 1,
      ),
    );
    // Edit mode ignores what is inside a tile, but a stack still swipes.
    final body = pages.length < 2
        ? pageOf(pages.first)
        : DiaryDashboardStack(
            // The pages change with edit mode: the stack starts again.
            key: ValueKey(pages.map((p) => p.id).join(',')),
            initialPage: pages.indexWhere((p) => p.id == front),
            onPage: (index) => onFront(pages[index].id),
            pages: [for (final shown in pages) pageOf(shown)],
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
            tile: _frontTile,
            mode: _frontMode,
            selected: selected,
            dimmed: dimmed,
            resizable: placement.stackSizes.length > 1,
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
/// A tile whose content runs to its edge, the food list in "Liste" or a tile
/// without background, gets its outline and frame outside its box, left and
/// right far enough for a clear gap to the content (D34, D38). A tile that
/// draws a card of its own keeps them on its box.
class _EditChrome extends ConsumerWidget {
  const new({
    required this.wide,
    required this.tile,
    required this.mode,
    required this.selected,
    required this.dimmed,
    required this.resizable,
    required this.child,
  });

  final bool wide;

  /// The tile in front.
  final DiaryDashboardTile tile;

  /// The display mode of [tile].
  final String mode;
  final bool selected;
  final bool dimmed;
  final bool resizable;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = FoodLabelColors.of(context);
    final background = ref.watch(
      diaryDashboardLayoutControllerProvider.select(
        (layout) => layout.hasBackground(tile.id),
      ),
    );
    final edgeToEdge =
        !(tile.hasBackground && background) && !tile.drawsCard(mode);
    final reach = edgeToEdge ? AppDashboard.editOutlineReach : 0.0;
    final sideReach = edgeToEdge ? AppDashboard.editOutlineSideReach : 0.0;
    final frameSide = edgeToEdge
        ? AppDashboard.editFrameSideReach
        : AppDashboard.frameGap;
    return Stack(
      fit: wide ? StackFit.loose : StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          left: -sideReach,
          top: -reach,
          right: -sideReach,
          bottom: -reach,
          child: IgnorePointer(
            child: DecoratedBox(
              key: DiaryTileEditKeys.outline,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  AppDashboard.tileRadius + sideReach,
                ),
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
            left: -frameSide,
            top: -AppDashboard.frameGap,
            right: -frameSide,
            bottom: -AppDashboard.frameGap,
            child: IgnorePointer(
              child: DiaryDashboardFrame(color: colors.ink, corners: resizable),
            ),
          ),
      ],
    );
  }
}
