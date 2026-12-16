import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/widgets/app_haptic_feedback.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_packing.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/diary_dashboard_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_add_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_catalog.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_edit_button.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_grid_block.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_lift.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_slot.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_style_view.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_actions.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_grips.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The diary day as a grid of tiles the user arranges: a long press enters
/// edit mode, where tiles move, resize, switch modes and hide.
class DiaryDashboard extends ConsumerStatefulWidget {
  /// Creates the dashboard of [day].
  const new({required this.day, this.tiles = diaryDashboardCatalog, super.key});

  /// Normalized diary day.
  final DateTime day;

  /// The tiles the dashboard offers, one for each spec of the layout.
  final List<DiaryDashboardTile> tiles;

  @override
  ConsumerState<DiaryDashboard> createState() => _DiaryDashboardState();
}

class _DiaryDashboardState extends ConsumerState<DiaryDashboard> {
  final _slotKeys = <String, GlobalKey>{};
  final _links = <String, LayerLink>{};
  String? _selected;

  /// Whether the selected tile shows its menu; a tap beside it closes the
  /// menu and keeps the tile selected.
  bool _menuOpen = false;

  final GlobalKey _addKey = GlobalKey();

  /// Where the finger lifted the tile it drags.
  Offset? _dragStart;

  /// The page in front of each stack, by the id of its bottom tile.
  final _stackPage = <String, int>{};
  final _lift = DiaryDashboardLift();
  DiaryDashboardMetrics? _metrics;
  ScrollableState? _scrollable;
  ({String id, Rect origin, Alignment corner})? _resize;
  DiaryDashboardLayout? _before;
  String? _dragTarget;
  bool _settling = false;
  bool _barDeferred = false;
  Timer? _settleTimer;
  List<DiaryTilePlacement>? _packedTiles;
  List<DiaryDashboardBlock> _blocks = const [];

  GlobalKey _keyOf(String id) => _slotKeys.putIfAbsent(id, GlobalKey.new);

  Rect? _rectOf(String id) {
    final box = _keyOf(id).currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
  }

  @override
  void dispose() {
    _settleTimer?.cancel();
    _lift.remove();
    super.dispose();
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

  /// Whether a drag or a resize runs; one at a time.
  bool get _busy => _lift.tileId != null || _resize != null;

  /// Ends the drag or resize whose recognizer went away without reporting
  /// an end; [save] keeps what it changed.
  void _endGesture({required bool save}) {
    if (!save) _before = null;
    final dragged = _lift.tileId;
    if (dragged != null) _onDragEnd(dragged);
    final resized = _resize?.id;
    if (resized != null) _onResizeEnd(resized);
  }

  void _onDragStart(DiaryTilePlacement placement, Offset global) {
    if (_busy) return;
    final rect = _rectOf(placement.id);
    final tile = widget.tiles.byId(placement.id);
    if (!ref.read(diaryDashboardEditControllerProvider)) {
      // The bar would push the tiles down under the finger; it shows when
      // the finger lets go.
      _barDeferred = rect != null && tile != null;
      ref.read(diaryDashboardEditControllerProvider.notifier).start();
    }
    if (rect == null || tile == null) return;
    AppHapticFeedback.mediumImpact();
    _selected = placement.id;
    _menuOpen = true;
    _dragStart = global;
    _dragTarget = null;
    _before = ref.read(diaryDashboardLayoutControllerProvider);
    _lift.show(
      context: context,
      tile: tile,
      placement: placement,
      day: widget.day,
      rect: rect,
      pointer: global,
      scrollable: _scrollable,
      // The home bar floats over the page's bottom.
      bottomInset: homeShellPageBottomPadding(context),
      // The page moved under the resting finger.
      onScrolled: () => _reorderAt(_lift.pointer),
    );
    setState(() {});
  }

  void _onDragUpdate(String id, Offset global) {
    if (_lift.tileId != id) return;
    // The menu goes once the tile moves, so it does not cover where the
    // tile lands.
    final start = _dragStart;
    if (_menuOpen &&
        start != null &&
        (global - start).distance > AppDashboard.menuDragSlop) {
      setState(() => _menuOpen = false);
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
          (t) => t.id != dragId && (_rectOf(t.id)?.contains(global) ?? false),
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

  /// Puts the lifted tile at the grid column under the finger.
  void _pinAt(String dragId, List<DiaryTilePlacement> tiles, Offset global) {
    final dragged = tiles.where((t) => t.id == dragId).firstOrNull;
    final metrics = _metrics;
    final box = context.findRenderObject();
    if (dragged == null ||
        dragged.size.isWide ||
        metrics == null ||
        box is! RenderBox) {
      return;
    }
    final left =
        box.globalToLocal(global).dx - metrics.width(dragged.size.columns) / 2;
    final column = (left / (metrics.cellWidth + AppDashboard.gap))
        .round()
        .clamp(0, diaryDashboardColumns - dragged.size.columns);
    ref
        .read(diaryDashboardLayoutControllerProvider.notifier)
        .pin(dragId, column);
  }

  void _onDragEnd(String id) {
    if (_lift.tileId != id) return;
    _lift.remove();
    setState(() => _barDeferred = false);
    _saveChange();
  }

  void _onResizeStart(String id, Alignment corner) {
    final origin = _rectOf(id);
    if (_busy || origin == null) return;
    _resize = (id: id, origin: origin, corner: corner);
    _before = ref.read(diaryDashboardLayoutControllerProvider);
  }

  /// Snaps tile [placement] to the size closest to the span from where the
  /// tile started to [global]; the start stays put while the tile moves.
  void _onResizeUpdate(DiaryTilePlacement placement, Offset global) {
    final origin = _resize?.origin;
    final metrics = _metrics;
    final tile = widget.tiles.byId(placement.id);
    if (_resize?.id != placement.id ||
        origin == null ||
        metrics == null ||
        tile == null) {
      return;
    }
    // From the corner across the one the finger holds.
    final across = _resize!.corner * -1;
    final fixed = across.alongSize(origin.size) + origin.topLeft;
    final span = Offset(
      (global.dx - fixed.dx).abs(),
      (global.dy - fixed.dy).abs(),
    );
    final cells = metrics.cellsOf(span);
    final size = snapDiaryTileSize(tile.sizes, cells.columns, cells.rows);
    if (size == placement.size) return;
    AppHapticFeedback.selectionClick();
    ref
        .read(diaryDashboardLayoutControllerProvider.notifier)
        .resize(placement.id, size);
  }

  void _onResizeEnd(String id) {
    if (_resize?.id != id) return;
    _resize = null;
    _saveChange();
  }

  /// The resize corners of the selected tile, when it has several sizes.
  Widget? _grips(DiaryDashboardLayout layout, DiaryDashboardMetrics metrics) {
    final placement = layout.tiles.where((t) => t.id == _selected).firstOrNull;
    final tile = placement == null ? null : widget.tiles.byId(placement.id);
    final rows = placement?.size.rows;
    if (!ref.read(diaryDashboardEditControllerProvider) ||
        placement == null ||
        tile == null ||
        rows == null ||
        tile.sizes.length < 2 ||
        _lift.tileId != null) {
      return null;
    }
    return DiaryDashboardTileGrips(
      tileId: tile.id,
      link: _links.putIfAbsent(tile.id, LayerLink.new),
      size: Size(metrics.width(placement.size.columns), metrics.height(rows)),
      onResizeStart: (corner) => _onResizeStart(tile.id, corner),
      onResizeUpdate: (global) => _onResizeUpdate(placement, global),
      onResizeEnd: () => _onResizeEnd(tile.id),
    );
  }

  /// The menu of the selected tile, while no tile is lifted.
  Widget? _actions(DiaryDashboardLayout layout, DiaryDashboardMetrics metrics) {
    final placement = layout.tiles.where((t) => t.id == _selected).firstOrNull;
    // The tile in front: the selected one, or one of its stack.
    final page = placement == null
        ? 0
        : (_stackPage[placement.id] ?? 0).clamp(0, placement.stack.length);
    final tile = placement == null
        ? null
        : widget.tiles.byId(
            page == 0 ? placement.id : placement.stack[page - 1],
          );
    if (placement == null ||
        tile == null ||
        !_menuOpen ||
        _lift.tileId != null) {
      return null;
    }
    final packed = _blocks
        .whereType<DiaryGridBlock>()
        .expand((block) => block.tiles)
        .where((t) => t.placement.id == placement.id)
        .firstOrNull;
    return DiaryDashboardTileActions(
      tile: tile,
      link: _links.putIfAbsent(placement.id, LayerLink.new),
      tileLeft: packed == null
          ? 0
          : packed.column * (metrics.cellWidth + AppDashboard.gap),
      tileWidth: metrics.width(placement.size.columns),
      boardWidth: metrics.width(diaryDashboardColumns),
      below: true,
      onStyle: tile.modes.length > 1 || (page == 0 && tile.sizes.length > 1)
          ? () => unawaited(
              showDiaryDashboardStyleView(context, tile, widget.day, metrics),
            )
          : null,
      onSettings: tile.settings == null
          ? null
          : () => unawaited(
              showDiaryDashboardTileSheet(
                context,
                tile,
                widget.day,
                DiaryTileSheetPart.settings,
              ),
            ),
      // A wide tile sets its own height, so it carries no stack.
      // Nothing to stack: no other tile comes in this size.
      onStack:
          placement.size.isWide ||
              !layout
                  .stackable(placement.id)
                  .any(
                    (id) =>
                        widget.tiles.byId(id)?.sizes.contains(placement.size) ??
                        false,
                  )
          ? null
          : () {
              _stackPage.remove(placement.id);
              unawaited(
                showDiaryDashboardAddSheet(
                  context,
                  widget.tiles,
                  stackOn: placement,
                ),
              );
            },
      stackLabel: placement.stack.isEmpty
          ? AppLocalizations.of(context)!.diaryDashboardStackCreate
          : AppLocalizations.of(context)!.diaryDashboardStackAdd,
      // In front of a stack, hide takes only that tile off the stack.
      onHide: () {
        _stackPage.remove(placement.id);
        // The tile that takes the place of a hidden bottom tile stays
        // selected.
        if (page == 0 && placement.stack.isNotEmpty) {
          _selected = placement.stack.first;
        }
        _save(
          (layout) => page == 0
              ? layout.hide(placement.id)
              : layout.unstack(placement.id, tile.id),
        );
      },
    );
  }

  /// Whether [block] holds the tile [id].
  bool _holds(DiaryDashboardBlock block, String? id) => switch (block) {
    DiaryGridBlock(:final tiles) => tiles.any((t) => t.placement.id == id),
    DiaryWideBlock(:final placement) => placement.id == id,
  };

  /// Opens the list of hidden tiles, then scrolls the "+" tile back into
  /// view: the new tile pushed it down.
  Future<void> _addTile() async {
    await showDiaryDashboardAddSheet(context, widget.tiles);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _addKey.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: AppDashboard.addTileScrollAlignment,
        duration: AppDashboard.reflow,
      );
    });
  }

  /// The blocks of [tiles], packed again only when the tiles changed.
  List<DiaryDashboardBlock> _blocksOf(List<DiaryTilePlacement> tiles) {
    if (!const ListEquality<DiaryTilePlacement>().equals(tiles, _packedTiles)) {
      _packedTiles = tiles;
      _blocks = packDiaryDashboard(tiles);
    }
    return _blocks;
  }

  Widget _slot(DiaryTilePlacement placement, {required bool editing}) {
    final tile = widget.tiles.byId(placement.id)!;
    return DiaryDashboardSlot(
      key: _keyOf(placement.id),
      tile: tile,
      placement: placement,
      day: widget.day,
      editing: editing,
      lifted: _lift.tileId == placement.id,
      liftedHeight: _lift.size.height,
      onDragStart: (global) => _onDragStart(placement, global),
      onDragUpdate: (global) => _onDragUpdate(placement.id, global),
      onDragEnd: () => _onDragEnd(placement.id),
      selected: editing && _selected == placement.id,
      link: _links.putIfAbsent(placement.id, LayerLink.new),
      stack: [for (final id in placement.stack) ?widget.tiles.byId(id)],
      stackPage: _stackPage[placement.id] ?? 0,
      onStackPage: (page) => setState(() => _stackPage[placement.id] = page),
      onSelect: () => setState(() {
        if (_selected != placement.id) DiaryDashboardEditHint.seen = true;
        // A tap on another tile moves the menu there; one on the selected
        // tile closes or opens its menu.
        _menuOpen = _selected != placement.id || !_menuOpen;
        _selected = placement.id;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final layout = ref.watch(diaryDashboardLayoutControllerProvider);
    final editing = ref.watch(diaryDashboardEditControllerProvider);
    // Outside edit mode a tile with nothing to show leaves no gap.
    final blocks = _blocksOf(
      editing
          ? layout.tiles
          : widget.tiles.withContent(layout, ref, widget.day),
    );
    // A recognizer that goes away with edit mode or with its tile reports
    // no end, so the drag or resize ends here.
    ref.listen(diaryDashboardEditControllerProvider, (_, stillEditing) {
      if (!stillEditing) {
        _selected = null;
        _endGesture(save: true);
      }
    });
    ref.listen(diaryDashboardLayoutControllerProvider, (_, next) {
      final id = _lift.tileId ?? _resize?.id;
      if (id != null && next.tiles.every((t) => t.id != id)) {
        _endGesture(save: false);
      }
    });

    return LayoutBuilder(
      key: DiaryDashboardKeys.dashboard,
      builder: (context, constraints) {
        final metrics = DiaryDashboardMetrics.of(
          constraints.maxWidth,
          MediaQuery.textScalerOf(context),
        );
        _metrics = metrics;
        final actions = editing ? _actions(layout, metrics) : null;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // A tap beside the menu closes it; the tile stays selected.
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _menuOpen ? () => setState(() => _menuOpen = false) : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDashboard.gap,
                children: [
                  if (editing) ...[
                    if (!_barDeferred && !DiaryDashboardEditHint.seen)
                      const DiaryDashboardEditHint(),
                  ] else if (layout.tiles.isEmpty)
                    DiaryDashboardEditButton(
                      onPressed: () {
                        ref
                            .read(diaryDashboardEditControllerProvider.notifier)
                            .start();
                        unawaited(
                          showDiaryDashboardAddSheet(context, widget.tiles),
                        );
                      },
                    ),
                  for (final block in blocks) ...[
                    switch (block) {
                      DiaryGridBlock() => DiaryDashboardGridBlock(
                        block: block,
                        metrics: metrics,
                        slotBuilder: (p) => _slot(p, editing: editing),
                      ),
                      DiaryWideBlock(:final placement) => _slot(
                        placement,
                        editing: editing,
                      ),
                    },
                    // Room for the open menu, so it covers no tile below.
                    if (actions != null && _holds(block, _selected))
                      const SizedBox(height: AppDashboard.menuRoom),
                  ],
                  if (editing)
                    DiaryDashboardAddTile(
                      key: _addKey,
                      onTap: () => unawaited(_addTile()),
                    ),
                  if (editing)
                    const SizedBox(height: AppDashboard.actionBarRoom),
                ],
              ),
            ),
            ?_grips(layout, metrics),
            ?actions,
          ],
        );
      },
    );
  }
}
