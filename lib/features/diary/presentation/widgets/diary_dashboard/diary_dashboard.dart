import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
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
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_menu_placement.dart';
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
  late final _menuMeasure = DiaryMenuMeasure(
    rectOf: _rectOf,
    onChanged: () => setState(() {}),
  );
  final _menuOverlay = OverlayPortalController()..show();

  /// The tile that carries the frame, or the bottom tile of the stack that
  /// does.
  String? _selected;

  /// Whether the selected tile shows its menu; a tap beside it closes the
  /// menu and keeps the tile selected.
  bool _menuOpen = false;

  /// The page in front of each stack, by the id of its bottom tile.
  final _stackPage = <String, int>{};
  late final _gestures = DiaryDashboardGestures(
    context: context,
    ref: ref,
    rectOf: _rectOf,
    onChanged: () => setState(() {}),
    onLifted: (id) => setState(() {
      _selected = id;
      _menuOpen = true;
      _menuMeasure.reset();
    }),
    onMoved: () => setState(() => _menuOpen = false),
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
    _menuMeasure.scrollable = _gestures.scrollable;
  }

  @override
  void dispose() {
    _menuMeasure.dispose();
    _gestures.dispose();
    super.dispose();
  }

  /// The resize corners of the selected tile, when it has several sizes.
  Widget? _grips(
    DiaryDashboardLayout layout,
    DiaryDashboardMetrics metrics, {
    required bool editing,
  }) {
    final placement = layout.tiles.where((t) => t.id == _selected).firstOrNull;
    final tile = placement == null ? null : widget.tiles.byId(placement.id);
    if (!editing ||
        placement == null ||
        tile == null ||
        placement.size.isWide ||
        tile.sizes.length < 2 ||
        _gestures.liftedId != null) {
      return null;
    }
    return DiaryDashboardTileGrips(
      tileId: tile.id,
      link: _linkOf(tile.id),
      size: Size(
        metrics.width(placement.size.columns),
        metrics.heightOf(placement.size),
      ),
      onResizeStart: (corner) => _gestures.resizeStart(tile.id, corner),
      onResizeUpdate: (global) =>
          _gestures.resizeUpdate(tile, placement, global),
      onResizeEnd: () => _gestures.resizeEnd(tile.id),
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

  Widget _slot(
    DiaryTilePlacement placement, {
    required bool editing,
    required bool menuShown,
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
      selected: editing && _selected == id,
      dimmed: menuShown && _selected != id,
      link: _linkOf(id),
      stack: [for (final id in placement.stack) ?widget.tiles.byId(id)],
      stackPage: _stackPage[id] ?? 0,
      onStackPage: (page) => setState(() => _stackPage[id] = page),
      onSelect: () => setState(() {
        if (_selected != id) {
          ref.read(diaryDashboardHintControllerProvider.notifier).markSeen();
        }
        // A tap on another tile moves the menu there; one on the selected
        // tile closes or opens its menu.
        _menuOpen = _selected != id || !_menuOpen;
        if (_selected != id) _menuMeasure.reset();
        _selected = id;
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
        _gestures.endGesture(save: true);
      }
    });
    ref.listen(diaryDashboardLayoutControllerProvider, (_, next) {
      final id = _gestures.activeId;
      if (id != null && next.tiles.every((t) => t.id != id)) {
        _gestures.endGesture(save: false);
      }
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
            .where((t) => t.id == _selected)
            .firstOrNull;
        final menuShown =
            editing &&
            _menuOpen &&
            selected != null &&
            _gestures.liftedId == null;
        _menuMeasure.follow(menuShown ? _selected : null);
        return Stack(
          key: _menuMeasure.boardKey,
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
                        slotBuilder: (p) =>
                            _slot(p, editing: editing, menuShown: menuShown),
                      ),
                      DiaryWideBlock(:final placement) => _slot(
                        placement,
                        editing: editing,
                        menuShown: menuShown,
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
              page: (_stackPage[_selected] ?? 0).clamp(
                0,
                selected?.stack.length ?? 0,
              ),
              linkOf: _linkOf,
              place: _menuMeasure.place,
              day: widget.day,
              metrics: metrics,
              onStack: () => _stackPage.remove(_selected),
              onHide: (next) {
                _stackPage.remove(_selected);
                // The tile that takes the place of a hidden bottom tile
                // stays selected.
                if (next != null) _selected = next;
              },
            ),
          ],
        );
      },
    );
  }
}
