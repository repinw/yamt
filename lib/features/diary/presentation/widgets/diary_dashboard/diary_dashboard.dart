import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_packing.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_hint_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_add_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_add_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_catalog.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_edit_button.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_edit_hint.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_gestures.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_grid_block.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_menu.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_selection.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_slot.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_grips.dart';

/// The diary day as a grid of tiles the user arranges: a long press enters
/// edit mode, where tiles move, resize, switch views, stack and hide.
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
  late final _selection = DiaryDashboardSelection(
    rectOf: _rectOf,
    onChanged: () => setState(() {}),
  );
  final _menuOverlay = OverlayPortalController()..show();
  late final _gestures = DiaryDashboardGestures(
    context: context,
    ref: ref,
    rectOf: _rectOf,
    onChanged: () => setState(() {}),
    onLifted: (id) => setState(() => _selection.lift(id)),
    onMoved: () => setState(_selection.closeMenu),
  );
  List<DiaryTilePlacement>? _packedTiles;
  List<DiaryDashboardBlock> _blocks = const [];

  GlobalKey _keyOf(String id) => _slotKeys.putIfAbsent(id, GlobalKey.new);

  LayerLink _linkOf(String id) => _links.putIfAbsent(id, LayerLink.new);

  Rect? _rectOf(String id) {
    final box = _keyOf(id).currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _gestures.scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    _selection.measure.scrollable = _gestures.scrollable;
  }

  @override
  void dispose() {
    _selection.dispose();
    _gestures.dispose();
    super.dispose();
  }

  /// The resize corners of the selected tile, when it has several sizes.
  Widget? _grips(
    DiaryDashboardLayout layout,
    DiaryDashboardMetrics metrics, {
    required bool editing,
  }) {
    final placement = layout.tiles
        .where((t) => t.id == _selection.id)
        .firstOrNull;
    if (!editing ||
        placement == null ||
        placement.size.isWide ||
        placement.stackSizes.length < 2 ||
        _gestures.liftedId != null) {
      return null;
    }
    final id = placement.id;
    return DiaryDashboardTileGrips(
      tileId: id,
      link: _linkOf(id),
      size: Size(
        metrics.width(placement.size.columns),
        metrics.heightOf(placement.size),
      ),
      onResizeStart: (corner) => _gestures.resizeStart(id, corner),
      onResizeUpdate: (global) => _gestures.resizeUpdate(placement, global),
      onResizeEnd: () => _gestures.resizeEnd(id),
    );
  }

  /// The blocks of [tiles], packed again only when the tiles changed.
  List<DiaryDashboardBlock> _blocksOf(List<DiaryTilePlacement> tiles) {
    if (!const ListEquality<DiaryTilePlacement>().equals(tiles, _packedTiles)) {
      _packedTiles = tiles;
      _blocks = packDiaryDashboard(tiles);
    }
    return _blocks;
  }

  /// The slot of [placement]. Outside edit mode [content], the ids of the
  /// tiles that have something to show, leaves out the pages that have not.
  Widget _slot(
    DiaryTilePlacement placement, {
    required bool editing,
    required bool menuShown,
    required Set<String>? content,
  }) {
    final id = placement.id;
    return DiaryDashboardSlot(
      key: _keyOf(id),
      tile: widget.tiles.byId(id)!,
      placement: placement,
      day: widget.day,
      editing: editing,
      lifted: _gestures.liftedId == id,
      liftedHeight: _gestures.liftedSize.height,
      onDragStart: (global) =>
          _gestures.dragStart(widget.tiles.byId(id)!, placement, global),
      onDragUpdate: (global) => _gestures.dragUpdate(id, global),
      onDragEnd: () => _gestures.dragEnd(id),
      selected: editing && _selection.id == id,
      dimmed: menuShown && _selection.id != id,
      link: _linkOf(id),
      pages: [
        for (final page in placement.tileIds)
          if (content?.contains(page) ?? true) ?widget.tiles.byId(page),
      ],
      front: _selection.frontOf(placement),
      onFront: (front) => setState(() => _selection.setFront(id, front)),
      onSelect: () => setState(() {
        if (_selection.tap(id)) {
          ref.read(diaryDashboardHintControllerProvider.notifier).markSeen();
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final layout = ref.watch(diaryDashboardLayoutControllerProvider);
    final editing = ref.watch(diaryDashboardEditControllerProvider);
    final hintSeen = ref.watch(diaryDashboardHintControllerProvider);
    _gestures.day = widget.day;
    // Outside edit mode a tile with nothing to show leaves no gap.
    final content = editing
        ? null
        : widget.tiles.withContent(layout, ref, widget.day);
    final blocks = _blocksOf([
      for (final placement in layout.tiles)
        if (content == null || placement.tileIds.any(content.contains))
          placement,
    ]);
    // A recognizer that goes away with edit mode or with its tile reports
    // no end, so the drag or resize ends here.
    ref.listen(diaryDashboardEditControllerProvider, (_, stillEditing) {
      if (!stillEditing) {
        _selection.clear();
        _gestures.endGesture(save: true);
      }
    });
    ref.listen(diaryDashboardLayoutControllerProvider, (_, next) {
      final id = _gestures.activeId;
      if (id != null && next.tiles.every((t) => t.id != id)) {
        _gestures.endGesture(save: false);
      }
      // A tile that left the dashboard (hidden) takes its frame and menu
      // with it, so it does not come back selected when it is added again.
      if (next.tiles.every((t) => t.id != _selection.id)) _selection.clear();
    });

    return LayoutBuilder(
      key: DiaryDashboardKeys.dashboard,
      builder: (context, constraints) {
        final metrics = DiaryDashboardMetrics.of(
          constraints.maxWidth,
          MediaQuery.textScalerOf(context),
        );
        _gestures.metrics = metrics;
        final selected = layout.tiles
            .where((t) => t.id == _selection.id)
            .firstOrNull;
        final menuTile = _selection.menuTile(
          editing: editing,
          layout: layout,
          liftedId: _gestures.liftedId,
        );
        final menuShown = menuTile != null;
        _selection.measure.follow(menuTile);
        return Stack(
          key: _selection.measure.boardKey,
          clipBehavior: Clip.none,
          children: [
            // A tap beside the menu closes it; the tile stays selected.
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _selection.menuOpen
                  ? () => setState(_selection.closeMenu)
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDashboard.gap,
                children: [
                  if (!editing && layout.tiles.isEmpty)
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
                        slotBuilder: (p) => _slot(
                          p,
                          editing: editing,
                          menuShown: menuShown,
                          content: content,
                        ),
                      ),
                      DiaryWideBlock(:final placement) => _slot(
                        placement,
                        editing: editing,
                        menuShown: menuShown,
                        content: content,
                      ),
                    },
                  ],
                  if (editing)
                    DiaryDashboardAddTile(
                      tiles: widget.tiles,
                      dimmed: menuShown,
                    ),
                  if (editing)
                    const SizedBox(height: AppDashboard.actionBarRoom),
                ],
              ),
            ),
            if (editing && !hintSeen)
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: DiaryDashboardEditHint(),
              ),
            ?_grips(layout, metrics, editing: editing),
            DiaryDashboardMenu(
              controller: _menuOverlay,
              tiles: widget.tiles,
              placement: menuShown ? selected : null,
              front: selected == null ? null : _selection.frontOf(selected),
              linkOf: _linkOf,
              place: _selection.measure.place,
              menuKey: _selection.measure.menuKey,
              day: widget.day,
              metrics: metrics,
              onStack: () => _selection.forgetFront(_selection.id),
              onHide: (next) {
                _selection.forgetFront(_selection.id);
                // The tile that takes the place of a hidden bottom tile
                // stays selected.
                if (next != null) _selection.id = next;
              },
            ),
          ],
        );
      },
    );
  }
}
