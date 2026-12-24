import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_tile.dart';

/// A food row of the search page, as the way in of [args] shows it: what
/// stands at its right end (K50), and its plus where foods are collected.
class ProductSearchPageRow extends ConsumerWidget {
  /// Creates the row of [row].
  const new({
    required this.row,
    required this.args,
    required this.listed,
    required this.collection,
    required this.onSelected,
    required this.onPlus,
    super.key,
  });

  /// The food.
  final ProductSearchRow row;

  /// Route args.
  final ProductSearchHubRouteArgs args;

  /// The rows of the page.
  final List<ProductSearchRow> listed;

  /// The collected foods.
  final ProductSearchCollection collection;

  /// Opens the food of a row.
  final ValueChanged<ProductSearchRow> onSelected;

  /// Called for the plus of a row.
  final ValueChanged<ProductSearchRow> onPlus;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ProductSearchRowTile(
    row: row,
    end: productSearchRowEnd(
      row,
      isDiary: args.isDiary,
      offersPlus: args.offersPlus,
      vorrat: ref.watch(inventoryItemsProvider).value ?? const [],
    ),
    listed: listed,
    isCollected: collection.keyOf(row) != null,
    onTap: () => onSelected(row),
    // No plus where the cook looks for one food (K28).
    onPlus: args.offersPlus ? () => onPlus(row) : null,
  );
}
