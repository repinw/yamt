import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// The name of the drawn icon that [item] shows, or null for the letter: the
/// user's own choice for its name, else the stored one, else that of the
/// Vorrat item it comes from, else that of a same-named item of the
/// household, else the server's answer. The one place that decides it.
String? shoppingItemIcon(ShoppingListItem item, KnownItemIcons known) {
  final stock = item.stock;
  return known.choiceFor(item.name, isPrivate: item.isPrivate) ??
      item.icon?.name ??
      (stock == null ? null : known.ofItem(stock.itemId)?.name) ??
      known.ofName(item.name)?.name;
}

/// The named icons that [items] store, for the icons of the household.
List<KnownItemIcon> shoppingKnownIcons(List<ShoppingListItem> items) => [
  for (final item in items)
    if (item.icon case final icon? when icon.name != null)
      (itemId: item.id, name: item.name, icon: icon),
];

/// [items] where every entry without a named icon takes the one of the Vorrat
/// item it comes from, as [iconOfItem] knows it by item id. Entries that stay
/// as they are are the same instances.
List<ShoppingListItem> shoppingItemsTakingStockIcons(
  List<ShoppingListItem> items,
  ItemIcon? Function(String itemId) iconOfItem,
) => [
  for (final item in items)
    if (item.stock case final stock? when item.icon?.name == null)
      switch (iconOfItem(stock.itemId)) {
        final icon? => item.copyWith(icon: icon),
        null => item,
      }
    else
      item,
];
