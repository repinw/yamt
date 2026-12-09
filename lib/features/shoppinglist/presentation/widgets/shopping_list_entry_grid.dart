import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_sections.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_tile.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tile_actions.dart';

/// Lays the entry tiles out as a sliver of rows of equal height, built as
/// they scroll into view. The number of tiles in a row follows the width and
/// the text size.
class ShoppingListEntryGrid extends StatelessWidget {
  /// Creates the grid.
  const new({required this.tiles, required this.actions, super.key});

  /// The entries with their shelf and picture, in list order.
  final List<ShoppingListTile> tiles;

  /// What the tiles do.
  final ShoppingTileActions actions;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = _columns(constraints.crossAxisExtent, scale);
        return SliverList.builder(
          itemCount: (tiles.length + columns - 1) ~/ columns,
          itemBuilder: (context, row) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _row(context, row * columns, columns),
              ),
            ),
          ),
        );
      },
    );
  }

  int _columns(double width, double scale) {
    const gaps = AppSpacing.xs * (AppShopping.tileColumns - 1);
    final tileWidth = (width - gaps) / AppShopping.tileColumns;
    return tileWidth < AppShopping.tileMinWidth * scale
        ? AppShopping.tileColumnsLargeText
        : AppShopping.tileColumns;
  }

  List<Widget> _row(BuildContext context, int start, int columns) => [
    for (var column = 0; column < columns; column++) ...[
      if (column > 0) const SizedBox(width: AppSpacing.xs),
      Expanded(
        child: start + column < tiles.length
            ? _tile(context, tiles[start + column])
            : const SizedBox.shrink(),
      ),
    ],
  ];

  Widget _tile(BuildContext context, ShoppingListTile tile) {
    final onDetails = actions.onDetails;
    final onPushBack = actions.onPushBack;
    return ShoppingListEntryTile(
      key: ShoppingListPageKeys.tile(tile.item.name),
      item: tile.item,
      placement: tile.placement,
      imageUrl: actions.imageOf?.call(tile.item),
      onTap: () => actions.onTap(tile.item),
      onLongPress: () => actions.onLongPress(tile.item),
      markPrivate: actions.markPrivate,
      reason: actions.reasonOf?.call(context, tile.item),
      onPushBack: onPushBack == null ? null : () => onPushBack(tile.item),
      flyTo: actions.flyTo,
      onDetails: onDetails == null ? null : () => onDetails(tile.item),
      favoritesTab: actions.favoritesTab,
    );
  }
}
