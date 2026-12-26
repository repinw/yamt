import 'package:material_ui/material_ui.dart';

/// Runs a hub action on top of the hub and returns whether it changed the
/// item. A changed item closes the hub, except after a shopping list add.
typedef InventoryItemHubActionRunner = Future<bool> Function(
  BuildContext hubContext,
  InventoryItemHubAction,
);

/// Actions of the item hub: the lines of its item card, and its trash
/// button.
enum InventoryItemHubAction {
  /// Put the item on the shopping list.
  addToShoppingList,

  /// Edit the stock item.
  edit,

  /// Swap the item's catalog product.
  replace,

  /// Estimate an AI food again from its photos and description (#763).
  reanalyze,

  /// Discard, consume elsewhere, or delete the item. The trash button runs
  /// it; the item card has no line for it.
  remove,
}
