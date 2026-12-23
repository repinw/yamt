import 'package:collection/collection.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_order.dart';

/// A favorite, and the entry of its name that is on the list, if one is.
typedef ShoppingFavorite = ({ShoppingListItem item, ShoppingListItem? listed});

/// Every favorite of the [items] of the view shown, from A to Z. It is on the
/// list when it is open itself, or an entry of its name on the same list
/// (household or private) is.
List<ShoppingFavorite> shoppingFavorites(List<ShoppingListItem> items) {
  (bool, String) keyOf(ShoppingListItem item) =>
      (item.isPrivate, shoppingProductOf(item.name, null).name);
  // The first open entry of each name on each list.
  final open = <(bool, String), ShoppingListItem>{};
  for (final item in items) {
    if (item.isOpen) open.putIfAbsent(keyOf(item), () => item);
  }
  // By name alone: they all count as of the same time.
  final favorites = sortedShoppingEntries(
    items.where((item) => item.isFavorite),
    time: (_) => shoppingTimeBeforeUpdate,
  );
  return [
    for (final favorite in favorites)
      (
        item: favorite,
        listed: favorite.isOpen ? favorite : open[keyOf(favorite)],
      ),
  ];
}

/// Whether taking [entry] off the list loses something the user put in, so
/// that it must ask first: more than one piece, a note, a planned meal or a
/// recipe.
bool shoppingRemovalLosesSomething(ShoppingListItem entry) =>
    entry.quantity > 1 ||
    entry.note != null ||
    entry.plannedFor != null ||
    entry.recipes.isNotEmpty;

/// [items] with [product] saved as a favorite: the entry of its name on its
/// list (household or private) becomes one, the same brand first; with none, a
/// new entry with [newId] that is saved but not on the list.
List<ShoppingListItem> shoppingItemsWithFavorite(
  List<ShoppingListItem> items,
  ShoppingListItem product, {
  required String newId,
}) {
  final known = shoppingEntryOfProduct(items, product);
  if (known != null) {
    return [
      for (final item in items)
        if (item.id == known.id) item.copyWith(isFavorite: true) else item,
    ];
  }
  return [
    ...items,
    product.copyWith(
      id: newId,
      quantity: 0,
      isFavorite: true,
      isArchived: true,
      isDone: false,
    ),
  ];
}

/// The stored entry of [items] that stands for [product]: the same name on the
/// same list (household or private), the same brand first; null for none.
ShoppingListItem? shoppingEntryOfProduct(
  List<ShoppingListItem> items,
  ShoppingListItem product,
) {
  final sameName = items.where(
    (item) =>
        item.isPrivate == product.isPrivate &&
        shoppingEntryMatches(
          shoppingProductOf(item.name, null),
          shoppingProductOf(product.name, null),
        ),
  );
  return sameName.firstWhereOrNull(
        (item) => item.normalizedBrand == product.normalizedBrand,
      ) ??
      sameName.firstOrNull;
}
