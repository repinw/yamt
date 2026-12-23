import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tile.dart';

/// How many small tiles stand in a row of [width], and how wide each is.
({int columns, double tileWidth}) shoppingTileColumns(
  BuildContext context,
  double width,
) {
  final scale = MediaQuery.textScalerOf(context).scale(1);
  double tileWidth(int columns) =>
      (width - AppSpacing.xs * (columns - 1)) / columns;
  var columns = AppShopping.smallTileColumns;
  while (columns > AppShopping.smallTileColumnsLeast &&
      tileWidth(columns) < AppShopping.smallTileMinWidth * scale) {
    columns--;
  }
  return (columns: columns, tileWidth: tileWidth(columns));
}

/// One row of small tiles, from [start] on.
class ShoppingTileRow extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.tiles,
    required this.start,
    required this.columns,
    required this.tileWidth,
    super.key,
  });

  /// All tiles of the grid.
  final List<ShoppingTileData> tiles;

  /// Index of the first tile of the row.
  final int start;

  /// Tiles in a row.
  final int columns;

  /// Width of a tile.
  final double tileWidth;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        for (final tile in tiles.skip(start).take(columns))
          SizedBox(
            key: ValueKey(tile.id),
            width: tileWidth,
            child: ShoppingTile(data: tile, width: tileWidth),
          ),
      ],
    ),
  );
}
