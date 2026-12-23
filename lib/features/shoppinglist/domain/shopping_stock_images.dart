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

/// The entries of [items] that are tied to a Vorrat item whose current image in
/// [stockImages] (by item id) is not the one they keep: that image with their
/// item, by entry id.
Map<String, ShoppingStockLink> shoppingStockImagesToStore(
  List<ShoppingListItem> items,
  Map<String, String> stockImages,
) => {
  for (final item in items)
    if (item.stock case final stock?)
      if (stockImages[stock.itemId] case final image?
          when image != stock.imageUrl)
        item.id: (itemId: stock.itemId, imageUrl: image),
};
