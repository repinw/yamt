import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_order.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

/// A tile under "Zuletzt verwendet".
sealed class ShoppingRecentTile {
  const new();
}

/// An entry that was ticked off.
final class ShoppingTickedTile extends ShoppingRecentTile {
  /// The tile of [item].
  const new(this.item);

  /// The ticked entry.
  final ShoppingListItem item;
}

/// A product of the stock that is used up or nearly empty.
final class ShoppingStockTile extends ShoppingRecentTile {
  /// The tile of [suggestion].
  const new(this.suggestion);

  /// The product, without a planned meal.
  final ShoppingSuggestion suggestion;
}

/// The tiles of "Zuletzt verwendet" from the [items] of the view shown and
/// the [suggestions] of the stock: the ticked entries, the last ticked first,
/// then what is used up, then what is nearly empty. Each name stands once,
/// whatever its brand, and not at all while it is on the list.
List<ShoppingRecentTile> shoppingRecentlyUsed(
  List<ShoppingListItem> items,
  List<ShoppingSuggestion> suggestions,
) {
  String nameOf(String name) => shoppingProductOf(name, null).name;
  final ticked = sortedShoppingEntries(
    items.where((item) => item.isInCart),
    time: (item) => item.doneAt ?? shoppingTimeBeforeUpdate,
    newestFirst: true,
  );
  // The names that have their place already.
  final taken = {
    for (final item in items)
      if (item.isOpen) nameOf(item.name),
  };
  return [
    for (final item in ticked)
      if (taken.add(nameOf(item.name))) ShoppingTickedTile(item),
    for (final suggestion in [
      ...suggestions.where((suggestion) => suggestion.isOutOfStock),
      ...suggestions.where((suggestion) => suggestion.isLowStock),
    ])
      if (taken.add(nameOf(suggestion.name)))
        ShoppingStockTile(suggestion.withoutPlan()),
  ];
}
