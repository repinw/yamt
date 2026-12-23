import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_hub_recent_items.dart';

part 'product_search_hub_rows.g.dart';

/// The rows of "Zuletzt", with what the Vorrat holds of each.
@riverpod
AsyncValue<List<ProductSearchRow>> productSearchHubRecentRows(Ref ref) {
  final vorrat =
      ref.watch(inventoryItemsProvider).value ?? const <InventoryItem>[];
  return ref
      .watch(productSearchHubRecentItemsProvider)
      .whenData((recent) => productSearchRecentRows(recent, vorrat));
}
