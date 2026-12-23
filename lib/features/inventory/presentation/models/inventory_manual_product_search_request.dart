import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// Request to pick a product in the product search hub for an inventory
/// item. Inventory passes it as the route's `extra`; the hub answers with an
/// `InventoryReceiptManualProductResult`.
class InventoryManualProductSearchRequest {
  /// Creates manual product-search request.
  const new({
    required this.item,
    this.includeStoreInSearch = true,
    this.includeWeightInSearch = true,
    this.startsWithAi = false,
    this.replacesPlainFood = false,
  });

  /// Base inventory item.
  final InventoryItem item;

  /// Whether store is included in search text.
  final bool includeStoreInSearch;

  /// Whether weight is included in search text.
  final bool includeWeightInSearch;

  /// Whether the hub opens the AI page right away, which starts from the
  /// item's own estimate when it has one (#763).
  final bool startsWithAi;

  /// Whether another product replaces a plain food (#967): the serving of
  /// [item] is that food's. A picked product does not take it, and a typed one
  /// only when it is counted in pieces.
  final bool replacesPlainFood;
}
