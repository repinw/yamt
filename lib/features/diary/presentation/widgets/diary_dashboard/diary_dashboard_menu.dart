import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/diary_dashboard_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_add_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_catalog.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_grid_block.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_menu_placement.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_style_view.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_actions.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The menu of the selected tile, wired to what its actions do. A stack
/// shows the menu of the tile in front.
class DiaryDashboardMenu extends StatelessWidget {
  /// Creates the menu of [placement], standing at [place] next to its tile.
  /// It lives in the overlay of [controller], over every tile, and shows
  /// nothing while [placement] or [place] is null.
  const new({
    required this.controller,
    required this.tiles,
    required this.placement,
    required this.front,
    required this.linkOf,
    required this.place,
    required this.menuKey,
    required this.day,
    required this.metrics,
    required this.covered,
    required this.onCover,
    required this.onClose,
    required this.onStack,
    required this.onHide,
    super.key,
  });

  /// Shows the overlay that holds the menu.
  final OverlayPortalController controller;

  /// The tiles the dashboard offers.
  final List<DiaryDashboardTile> tiles;

  /// The selected tile, or the bottom tile of the selected stack; null while
  /// no menu is open.
  final DiaryTilePlacement? placement;

  /// The id of the tile of the stack in front, or null for the bottom tile.
  final String? front;

  /// The anchor of the tile with an id.
  final LayerLink Function(String id) linkOf;

  /// Where the menu stands next to the tile; null until it is measured.
  final DiaryMenuPlace? place;

  /// The key of the menu, which tells the measure how high it stands.
  final GlobalKey menuKey;

  /// Normalized diary day.
  final DateTime day;

  /// Cell sizes of the dashboard.
  final DiaryDashboardMetrics metrics;

  /// Whether a view, sheet or dialog that an action opened lies over the
  /// dashboard: the menu is not shown then, so it never stands over them or
  /// their darkening (D32).
  final bool covered;

  /// A view, sheet or dialog was opened by an action; it ends with the
  /// future.
  final ValueChanged<Future<void>> onCover;

  /// The "x" was tapped: the menu closes and the tile stays selected.
  final VoidCallback onClose;

  /// The list of tiles to lay on this one was opened.
  final VoidCallback onStack;

  /// The tile in front was hidden; the argument is the tile that takes the
  /// place of a hidden bottom tile and stays selected, or null when none
  /// does.
  final ValueChanged<String?> onHide;

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: controller,
    // The overlay builds apart from this widget, so it watches the layout
    // itself.
    overlayChildBuilder: (_) =>
        Consumer(builder: (context, ref, _) => _menu(context, ref)),
  );

  Widget _menu(BuildContext context, WidgetRef ref) {
    final placement = this.placement;
    final place = this.place;
    if (placement == null || place == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final layout = ref.watch(diaryDashboardLayoutControllerProvider);
    final frontId = front ?? placement.id;
    final onBottom = frontId == placement.id;
    final tile = tiles.byId(frontId);
    if (tile == null) return const SizedBox.shrink();
    final sizes = placement.stackSizes;
    // A wide tile sets its own height, so it carries no stack; and with no
    // other tile in this size there is nothing to stack.
    final canStack =
        !placement.size.isWide &&
        layout
            .stackable(placement.id)
            .any(
              (id) => tiles.byId(id)?.sizes.contains(placement.size) ?? false,
            );
    return DiaryDashboardTileActions(
      key: menuKey,
      tile: tile,
      link: linkOf(placement.id),
      place: place,
      // A tile on a stack takes its size from the stack: only the bottom
      // tile offers sizes.
      onStyle: tile.modes.length > 1 || (onBottom && sizes.length > 1)
          ? () => onCover(
              showDiaryDashboardStyleView(context, tile, day, metrics),
            )
          : null,
      onSettings: !tile.hasBackground && tile.settings == null
          ? null
          : () => onCover(
              showDiaryDashboardTileSheet(
                context,
                tile,
                day,
                DiaryTileSheetPart.settings,
              ),
            ),
      onStack: canStack
          ? () {
              onStack();
              onCover(
                showDiaryDashboardAddSheet(context, tiles, stackOn: placement),
              );
            }
          : null,
      onClose: onClose,
      covered: covered,
      stackLabel: placement.stack.isEmpty
          ? l10n.diaryDashboardStackCreate
          : l10n.diaryDashboardStackAdd,
      // In front of a stack, hide takes only that tile off the stack.
      onHide: () {
        onHide(onBottom ? placement.stack.firstOrNull : null);
        unawaited(
          changeDiaryDashboardFlow(
            context,
            ref,
            (layout) => onBottom
                ? layout.hide(placement.id)
                : layout.unstack(placement.id, tile.id),
          ),
        );
      },
    );
  }
}
