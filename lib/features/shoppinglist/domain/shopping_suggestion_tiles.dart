import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_sections.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion_queue.dart';

/// The suggestion as an entry that is not on the list, so that it shows as a
/// tile like the entries do. Its id is the key of the suggestion.
ShoppingListItem shoppingSuggestionAsItem(ShoppingSuggestion suggestion) =>
    ShoppingListItem(
      id: shoppingSuggestionKey(suggestion),
      name: suggestion.name,
      brand: suggestion.brand,
      plannedFor: suggestion.plannedFor,
      stock: suggestion.stock,
      normalizedName: suggestion.name.toLowerCase(),
      normalizedBrand: suggestion.brand?.toLowerCase() ?? '',
      quantity: 1,
      estimatedUnitPrice: 0,
      isArchived: true,
    );

/// The tiles of the tab "Vorschläge": what the plans need first, then the
/// rest, [byShelf] under shelf headings, or else sorted by name under
/// "more". [suggestions] come in the order of the queue.
List<ShoppingListTileGroup> groupShoppingSuggestions(
  List<ShoppingSuggestion> suggestions, {
  required bool byShelf,
  required ShoppingShelfChoices choices,
}) {
  ShoppingListTile tile(ShoppingSuggestion suggestion) => (
    item: shoppingSuggestionAsItem(suggestion),
    placement: placeShoppingItem(
      suggestion.name,
      choices,
      brand: suggestion.brand,
    ),
  );
  final planned = [
    for (final suggestion in suggestions)
      if (suggestion.plannedFor != null) tile(suggestion),
  ];
  final others = [
    for (final suggestion in suggestions)
      if (suggestion.plannedFor == null) tile(suggestion),
  ];
  return [
    if (planned.isNotEmpty)
      (shelf: null, label: ShoppingGroupLabel.plan, tiles: planned),
    ...groupShoppingTiles(
      others,
      byShelf: byShelf,
      label: planned.isEmpty ? null : ShoppingGroupLabel.more,
    ),
  ];
}
