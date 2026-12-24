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

/// The rows of "Zuletzt", with what the Vorrat holds of each. The food
/// [withoutItemId] is neither one of them nor part of their stock (K70).
@riverpod
AsyncValue<List<ProductSearchRow>> productSearchHubRecentRows(
  Ref ref, {
  String? withoutItemId,
}) {
  final vorrat =
      ref.watch(inventoryItemsProvider).value ?? const <InventoryItem>[];
  final others = [
    for (final item in vorrat)
      if (item.id != withoutItemId) item,
  ];
  return ref
      .watch(productSearchHubRecentItemsProvider(withoutItemId: withoutItemId))
      .whenData((recent) => productSearchRecentRows(recent, others));
}
