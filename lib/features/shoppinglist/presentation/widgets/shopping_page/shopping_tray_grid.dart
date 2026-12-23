import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tile.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tile_rows.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The scroll area of the tray: the tiles, or what it says without any, and
/// under them the retry after a failed load. Pulled down from its first row,
/// it takes the tray along.
class ShoppingTrayGrid extends StatelessWidget {
  /// Creates the area.
  const new({
    required this.tiles,
    required this.emptyText,
    required this.onPull,
    required this.onPullEnd,
    this.onRetry,
    super.key,
  });

  /// The tiles.
  final List<ShoppingTileData> tiles;

  /// What shows without tiles; null shows nothing.
  final String? emptyText;

  /// Called with how far the finger pulled down past the first row.
  final ValueChanged<double> onPull;

  /// Called with the speed at the end of a pull, less than zero for up.
  final ValueChanged<double> onPullEnd;

  /// Loads again what failed; null when nothing failed.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) {
      const side = AppSpacing.xxl;
      final (:columns, :tileWidth) = shoppingTileColumns(
        context,
        room.maxWidth - side * 2,
      );
      final rows = (tiles.length + columns - 1) ~/ columns;
      final footer = _footer(context);
      return NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification
              case OverscrollNotification(
                :final dragDetails?,
                :final overscroll,
              )
              when overscroll < 0) {
            onPull(dragDetails.delta.dy);
          } else if (notification case ScrollEndNotification(
            :final dragDetails,
          )) {
            onPullEnd(dragDetails?.primaryVelocity ?? 0);
          }
          return false;
        },
        child: ListView.builder(
          key: ShoppingListPageKeys.trayTiles,
          // Only clamping reports a pull past the first row as an
          // overscroll; iOS bounces by default.
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            side,
            AppSpacing.tight,
            side,
            AppSpacing.md + MediaQuery.paddingOf(context).bottom,
          ),
          itemCount: rows + (footer == null ? 0 : 1),
          itemBuilder: (_, row) => row < rows
              ? ShoppingTileRow(
                  tiles: tiles,
                  start: row * columns,
                  columns: columns,
                  tileWidth: tileWidth,
                )
              : footer!,
        ),
      );
    },
  );

  Widget? _footer(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    if (onRetry case final retry?) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          key: ShoppingListPageKeys.trayRetry,
          onPressed: retry,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(l10n.shoppingListRetryAction),
        ),
      );
    }
    final text = emptyText;
    if (tiles.isNotEmpty || text == null) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
