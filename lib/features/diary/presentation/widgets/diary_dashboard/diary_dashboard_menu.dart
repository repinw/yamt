import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/diary_dashboard_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_add_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_catalog.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_grid_block.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_style_view.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_actions.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The menu of the selected tile, wired to what its actions do. A stack
/// shows the menu of the tile in front.
class DiaryDashboardMenu extends ConsumerWidget {
  /// Creates the menu of [placement], at [column] of the grid.
  const new({
    required this.tiles,
    required this.placement,
    required this.page,
    required this.column,
    required this.day,
    required this.metrics,
    required this.link,
    required this.onStack,
    required this.onHide,
    super.key,
  });

  /// The tiles the dashboard offers.
  final List<DiaryDashboardTile> tiles;

  /// The selected tile, or the bottom tile of the selected stack.
  final DiaryTilePlacement placement;

  /// The tile of the stack in front; 0 is the bottom tile.
  final int page;

  /// Grid column the tile starts at.
  final int column;

  /// Normalized diary day.
  final DateTime day;

  /// Cell sizes of the dashboard.
  final DiaryDashboardMetrics metrics;

  /// Where the menu finds the tile.
  final LayerLink link;

  /// The list of tiles to lay on this one was opened.
  final VoidCallback onStack;

  /// The tile in front was hidden; the argument is the tile that takes the
  /// place of a hidden bottom tile and stays selected, or null.
  final ValueChanged<String?> onHide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final layout = ref.watch(diaryDashboardLayoutControllerProvider);
    final front = page == 0 ? placement.id : placement.stack[page - 1];
    final tile = tiles.byId(front);
    if (tile == null) return const SizedBox.shrink();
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
      tile: tile,
      link: link,
      tileLeft: column * (metrics.cellWidth + AppDashboard.gap),
      tileWidth: metrics.width(placement.size.columns),
      boardWidth: metrics.width(diaryDashboardColumns),
      // A tile on a stack takes its size from the stack: only the bottom
      // tile offers sizes.
      onStyle: tile.modes.length > 1 || (page == 0 && tile.sizes.length > 1)
          ? () => unawaited(
              showDiaryDashboardStyleView(context, tile, day, metrics),
            )
          : null,
      onSettings: tile.settings == null
          ? null
          : () => unawaited(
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
              unawaited(
                showDiaryDashboardAddSheet(context, tiles, stackOn: placement),
              );
            }
          : null,
      stackLabel: placement.stack.isEmpty
          ? l10n.diaryDashboardStackCreate
          : l10n.diaryDashboardStackAdd,
      // In front of a stack, hide takes only that tile off the stack.
      onHide: () {
        onHide(
          page == 0 && placement.stack.isNotEmpty
              ? placement.stack.first
              : null,
        );
        unawaited(
          changeDiaryDashboardFlow(
            context,
            ref,
            (layout) => page == 0
                ? layout.hide(placement.id)
                : layout.unstack(placement.id, tile.id),
          ),
        );
      },
    );
  }
}
