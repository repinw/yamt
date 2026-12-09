import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// The image that the tile of [item] shows: the current image of the Vorrat
/// item it is tied to in [stockImages] (by item id), else the image it kept.
/// Null when the entry has none.
String? shoppingItemImage(
  ShoppingListItem item,
  Map<String, String> stockImages,
) {
  final stock = item.stock;
  if (stock == null) return null;
  return stockImages[stock.itemId] ?? stock.imageUrl;
}

/// [items] with the kept image of every entry that is tied to a Vorrat item
/// in [stockImages] set to that item's current image; null when none changes.
/// Entries that stay as they are are the same instances.
List<ShoppingListItem>? shoppingItemsWithStockImages(
  List<ShoppingListItem> items,
  Map<String, String> stockImages,
) {
  ShoppingListItem refreshed(ShoppingListItem item) {
    final stock = item.stock;
    final image = stock == null ? null : stockImages[stock.itemId];
    if (stock == null || image == null || image == stock.imageUrl) return item;
    return item.copyWith(stock: (itemId: stock.itemId, imageUrl: image));
  }

  final next = items.map(refreshed).toList(growable: false);
  final changed = next.indexed.any(
    (entry) => !identical(entry.$2, items[entry.$1]),
  );
  return changed ? next : null;
}
