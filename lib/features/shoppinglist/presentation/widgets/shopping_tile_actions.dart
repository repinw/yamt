import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// What the tiles of a grid do and show beyond the entry itself.
class ShoppingTileActions {
  /// Creates the actions of a grid.
  const new({
    required this.onTap,
    required this.onLongPress,
    this.markPrivate = false,
    this.imageOf,
    this.reasonOf,
    this.onPushBack,
    this.flyTo,
    this.onDetails,
    this.favoritesTab,
  });

  /// Called with the tapped entry.
  final ValueChanged<ShoppingListItem> onTap;

  /// Called with the long-pressed entry.
  final ValueChanged<ShoppingListItem> onLongPress;

  /// Whether private entries show a lock.
  final bool markPrivate;

  /// The address of the image that stands in place of the shelf icon of an
  /// entry, or null for none; null where the tiles show no images.
  final String? Function(ShoppingListItem item)? imageOf;

  /// Why a suggested entry is on offer; null for entries on the list.
  final String Function(BuildContext context, ShoppingListItem item)? reasonOf;

  /// Pushes a suggestion behind the others; null where there is no cross.
  final ValueChanged<ShoppingListItem>? onPushBack;

  /// The tab a tapped tile flies into, or null.
  final GlobalKey? flyTo;

  /// Opens the details of a long-pressed entry and says whether it was saved
  /// as a favorite there; used in place of [onLongPress] with [favoritesTab].
  final Future<bool> Function(ShoppingListItem item)? onDetails;

  /// The tab "Favoriten", into which a tile flies that became a favorite.
  final GlobalKey? favoritesTab;
}
