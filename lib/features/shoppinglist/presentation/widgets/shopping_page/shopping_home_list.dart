import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tile.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tile_rows.dart';

/// The open entries on "Zuhause" as small tiles under [top]. When an entry
/// comes, it scrolls to the newest one, which stands last.
class ShoppingHomeList extends StatelessWidget {
  /// Creates the list.
  const new({
    required this.top,
    required this.tiles,
    required this.controller,
    super.key,
  });

  /// What scrolls away above the tiles.
  final Widget top;

  /// The open entries, the oldest first.
  final List<ShoppingTileData> tiles;

  /// Scrolls the list.
  final ScrollController controller;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: ShoppingListPageKeys.homeList,
    controller: controller,
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    slivers: [
      SliverToBoxAdapter(child: top),
      SliverPadding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxl,
          vertical: AppSpacing.xs,
        ),
        sliver: SliverLayoutBuilder(
          builder: (context, constraints) {
            final (:columns, :tileWidth) = shoppingTileColumns(
              context,
              constraints.crossAxisExtent,
            );
            return SliverList.builder(
              itemCount: (tiles.length + columns - 1) ~/ columns,
              itemBuilder: (_, row) => ShoppingTileRow(
                tiles: tiles,
                start: row * columns,
                columns: columns,
                tileWidth: tileWidth,
              ),
            );
          },
        ),
      ),
    ],
  );
}
