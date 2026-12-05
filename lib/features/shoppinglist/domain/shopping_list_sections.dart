import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';

/// An entry shown as a tile, with its shelf and picture.
typedef ShoppingListTile = ({
  ShoppingListItem item,
  ShoppingShelfPlacement placement,
});

/// A heading that is no shelf.
enum ShoppingGroupLabel {
  /// What the meal plans need, first among the suggestions.
  plan,

  /// The rest of the suggestions, when sorted by name.
  more,
}

/// The tiles under one heading: the one of the shelf, or the label. Both are
/// null when the tiles are sorted by name under no heading.
typedef ShoppingListTileGroup = ({
  ShoppingShelf? shelf,
  ShoppingGroupLabel? label,
  List<ShoppingListTile> tiles,
});

/// Puts [tiles] in groups: under the headings of their shelves in the order
/// of the way through the shop when [byShelf], else sorted by name in one
/// group.
List<ShoppingListTileGroup> groupShoppingTiles(
  List<ShoppingListTile> tiles, {
  required bool byShelf,
  ShoppingGroupLabel? label,
}) {
  if (tiles.isEmpty) return const [];
  if (!byShelf) {
    final sorted = [...tiles]
      ..sort((a, b) => a.item.normalizedName.compareTo(b.item.normalizedName));
    return [(shelf: null, label: label, tiles: List.unmodifiable(sorted))];
  }
  return [
    for (final group in groupByShoppingShelf(
      tiles,
      (tile) => tile.placement.shelf,
    ))
      (shelf: group.shelf, label: null, tiles: List.unmodifiable(group.items)),
  ];
}

/// Presentation-ready partitions of the persisted shopping records.
/// Immutable: the lists cannot be changed.
class ShoppingListSections {
  /// Computes the sections once. Entries in [justTicked] are in the cart
  /// already but still show among the tiles, so the grid does not move
  /// under the finger. [pendingDone] holds, by entry id, the done state of
  /// changes that are not saved yet; it wins over the stored state. The
  /// tiles stand [byShelf] in the order of the way through the shop, placed
  /// with the household's [choices], or else sorted by name.
  factory(
    List<ShoppingListItem> items, {
    Set<String> justTicked = const {},
    Map<String, bool> pendingDone = const {},
    bool byShelf = true,
    ShoppingShelfChoices choices = const {},
  }) {
    final tiles = <ShoppingListTile>[];
    final favorites = <ShoppingListTile>[];
    final cart = <ShoppingListItem>[];
    var entryCount = 0;
    var doneCount = 0;
    for (final stored in items) {
      final done = pendingDone[stored.id];
      final item = done == null || done == stored.isDone
          ? stored
          : stored.copyWith(isDone: done);
      if (isInShoppingFavorites(item)) {
        // What it was for last time is no reason to buy it now.
        favorites.add((
          item: item.copyWith(clearNote: true, clearPlannedFor: true),
          placement: placeShoppingItem(item.name, choices, brand: item.brand),
        ));
      }
      if (item.isArchived) continue;
      entryCount++;
      if (item.isDone) doneCount++;
      if (item.isOpen || justTicked.contains(item.id)) {
        tiles.add((
          item: item,
          placement: placeShoppingItem(item.name, choices, brand: item.brand),
        ));
      } else {
        cart.add(item);
      }
    }
    return ShoppingListSections._(
      tileGroups: List.unmodifiable(
        groupShoppingTiles(tiles, byShelf: byShelf),
      ),
      favoriteGroups: List.unmodifiable(
        groupShoppingTiles(favorites, byShelf: byShelf),
      ),
      favoriteCount: favorites.length,
      cart: List.unmodifiable(cart),
      entryCount: entryCount,
      doneCount: doneCount,
    );
  }

  const new _({
    required this.tileGroups,
    required this.favoriteGroups,
    required this.favoriteCount,
    required this.cart,
    required this.entryCount,
    required this.doneCount,
  });

  /// Entries shown as tiles, still to buy or ticked a moment ago, in their
  /// groups.
  final List<ShoppingListTileGroup> tileGroups;

  /// Entries shown in the cart.
  final List<ShoppingListItem> cart;

  /// The favorites that are not on the list, in their groups: the tiles of
  /// the tab "Favoriten".
  final List<ShoppingListTileGroup> favoriteGroups;

  /// How many favorites are not on the list.
  final int favoriteCount;

  /// Entries on the list, to buy or in the cart.
  final int entryCount;

  /// Entries in the cart, the ones ticked a moment ago included.
  final int doneCount;

  /// Entries still to buy, as the tab "Liste" counts them.
  int get openCount => entryCount - doneCount;
}

/// Whether [item] stands in the tab "Favoriten": a favorite that is not on
/// the list. The one place that decides it.
bool isInShoppingFavorites(ShoppingListItem item) =>
    item.isFavorite && item.isArchived;
