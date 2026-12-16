import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/widgets/app_haptic_feedback.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_packing.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/diary_dashboard_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_grid_block.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_lift.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';

/// The drag and the resize of one tile at a time in the dashboard: the copy
/// that follows the finger, the tiles that make room, and the save when the
/// gesture ended with a changed layout. The dashboard owns it and gives it
/// the metrics and the scrollable it has at the moment.
class DiaryDashboardGestures {
  /// Creates the gestures of the dashboard whose state has [context].
  ///
  /// [rectOf] finds the rectangle of a tile's slot on the screen, [onChanged]
  /// asks the dashboard to build again, [onLifted] reports the tile that was
  /// lifted, and [onMoved] that it moved on.
  new({
    required this.context,
    required this.ref,
    required this.rectOf,
    required this.onChanged,
    required this.onLifted,
    required this.onMoved,
  });

  /// The context of the dashboard.
  final BuildContext context;

  /// The reference of the dashboard.
  final WidgetRef ref;

  /// Where the slot of a tile is on the screen; null when it has none.
  final Rect? Function(String id) rectOf;

  /// The dashboard builds again.
  final VoidCallback onChanged;

  /// A tile was lifted by the finger.
  final ValueChanged<String> onLifted;

  /// The lifted tile moved far enough to leave its place.
  final VoidCallback onMoved;

  /// The cell sizes of the dashboard now.
  DiaryDashboardMetrics? metrics;

  /// The scrollable that holds the dashboard, which the lift scrolls.
  ScrollableState? scrollable;

  /// Normalized diary day the lifted copy shows.
  DateTime? day;

  final _lift = DiaryDashboardLift();
  Offset? _dragStart;
  String? _dragTarget;
  bool _settling = false;
  Timer? _settleTimer;
  ({String id, Rect origin, Alignment corner})? _resize;
  DiaryDashboardLayout? _before;

  /// Id of the lifted tile, or null without a drag.
  String? get liftedId => _lift.tileId;

  /// Size of the lifted tile when the drag started.
  Size get liftedSize => _lift.size;

  /// Whether a drag or a resize runs; one at a time.
  bool get busy => _lift.tileId != null || _resize != null;

  /// Id of the tile that is dragged or resized, or null.
  String? get activeId => _lift.tileId ?? _resize?.id;

  /// Stops the timer and drops the copy.
  void dispose() {
    _settleTimer?.cancel();
    _lift.remove();
  }

  void _save(Future<bool> Function(DiaryDashboardLayoutController) change) =>
      unawaited(changeDiaryDashboardFlow(context, ref, change));

  /// Saves the layout when the drag or resize that just ended changed it.
  void _saveChange() {
    final before = _before;
    _before = null;
    if (before == null ||
        before == ref.read(diaryDashboardLayoutControllerProvider)) {
      return;
    }
    _save((layout) => layout.save());
  }

  /// Ends the drag or resize whose recognizer went away without reporting
  /// an end; [save] keeps what it changed.
  void endGesture({required bool save}) {
    if (!save) _before = null;
    final dragged = _lift.tileId;
    if (dragged != null) dragEnd(dragged);
    final resized = _resize?.id;
    if (resized != null) resizeEnd(resized);
  }

  /// Lifts [tile] at [placement] held at [global]; the first lift also
  /// starts edit mode.
  void dragStart(
    DiaryDashboardTile tile,
    DiaryTilePlacement placement,
    Offset global,
  ) {
    final rect = rectOf(placement.id);
    final day = this.day;
    if (busy) return;
    if (!ref.read(diaryDashboardEditControllerProvider)) {
      ref.read(diaryDashboardEditControllerProvider.notifier).start();
    }
    if (rect == null || day == null) return;
    AppHapticFeedback.mediumImpact();
    onLifted(placement.id);
    _dragStart = global;
    _dragTarget = null;
    _before = ref.read(diaryDashboardLayoutControllerProvider);
    _lift.show(
      context: context,
      tile: tile,
      placement: placement,
      day: day,
      rect: rect,
      pointer: global,
      scrollable: scrollable,
      // The home bar floats over the page's bottom.
      bottomInset: homeShellPageBottomPadding(context),
      // The page moved under the resting finger.
      onScrolled: () => _reorderAt(_lift.pointer),
    );
    onChanged();
  }

  /// The finger of the lifted tile [id] moved to [global].
  void dragUpdate(String id, Offset global) {
    if (_lift.tileId != id) return;
    // The menu goes once the tile moves, so it does not cover where the
    // tile lands.
    final start = _dragStart;
    if (start != null &&
        (global - start).distance > AppDashboard.menuDragSlop) {
      _dragStart = null;
      onMoved();
    }
    _lift.follow(global);
    _reorderAt(global);
  }

  /// Moves the lifted tile to the place of the tile under [global].
  void _reorderAt(Offset global) {
    final dragId = _lift.tileId;
    if (dragId == null || _settling) return;
    final tiles = ref.read(diaryDashboardLayoutControllerProvider).tiles;
    _pinAt(dragId, tiles, global);
    final target = tiles
        .where(
          (t) => t.id != dragId && (rectOf(t.id)?.contains(global) ?? false),
        )
        .firstOrNull;
    if (target == null || target.id == _dragTarget) {
      _dragTarget = target?.id;
      return;
    }
    _dragTarget = target.id;
    ref
        .read(diaryDashboardLayoutControllerProvider.notifier)
        .move(dragId, tiles.indexOf(target));
    AppHapticFeedback.selectionClick();
    // Lets the tiles slide before the next swap, so two tiles of different
    // size do not trade places back and forth under the finger.
    _settling = true;
    _settleTimer?.cancel();
    _settleTimer = Timer(AppDashboard.reflow, () => _settling = false);
  }

  /// Puts the lifted tile in the grid column under the finger: a tile of
  /// two columns takes the left half when the finger is in it, the right
  /// half otherwise.
  void _pinAt(String dragId, List<DiaryTilePlacement> tiles, Offset global) {
    final dragged = tiles.where((t) => t.id == dragId).firstOrNull;
    final metrics = this.metrics;
    final box = context.findRenderObject();
    if (dragged == null ||
        dragged.size.isWide ||
        metrics == null ||
        box is! RenderBox) {
      return;
    }
    final under =
        (box.globalToLocal(global).dx / (metrics.cellWidth + AppDashboard.gap))
            .floor()
            .clamp(0, diaryDashboardColumns - 1);
    final columns = dragged.size.columns;
    ref
        .read(diaryDashboardLayoutControllerProvider.notifier)
        .pin(dragId, under ~/ columns * columns);
  }

  /// The lifted tile [id] was let go.
  void dragEnd(String id) {
    if (_lift.tileId != id) return;
    _lift.remove();
    onChanged();
    _saveChange();
  }

  /// The finger grabbed the resize corner of tile [id] at [corner].
  void resizeStart(String id, Alignment corner) {
    final origin = rectOf(id);
    if (busy || origin == null) return;
    _resize = (id: id, origin: origin, corner: corner);
    _before = ref.read(diaryDashboardLayoutControllerProvider);
  }

  /// Snaps tile [placement] to the size closest to the span from where the
  /// tile started to [global]; the start stays put while the tile moves. A
  /// tile that carries a stack takes only a size that every tile on it
  /// offers.
  void resizeUpdate(DiaryTilePlacement placement, Offset global) {
    final resize = _resize;
    final metrics = this.metrics;
    if (resize == null || resize.id != placement.id || metrics == null) return;
    // From the corner across the one the finger holds.
    final across = resize.corner * -1;
    final fixed = across.alongSize(resize.origin.size) + resize.origin.topLeft;
    final span = Offset(
      (global.dx - fixed.dx).abs(),
      (global.dy - fixed.dy).abs(),
    );
    final cells = metrics.cellsOf(span);
    final size = snapDiaryTileSize(
      placement.stackSizes,
      cells.columns,
      cells.rows,
    );
    if (size == placement.size) return;
    AppHapticFeedback.selectionClick();
    ref
        .read(diaryDashboardLayoutControllerProvider.notifier)
        .resize(placement.id, size);
  }

  /// The finger let go of the resize corner of tile [id].
  void resizeEnd(String id) {
    if (_resize?.id != id) return;
    _resize = null;
    _saveChange();
  }
}
