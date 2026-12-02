import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_replenishment.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';

part 'inventory_low_stock_shopping_service.g.dart';

/// The question after an eat from the Vorrat that leaves the food running
/// low: should it go on the shopping list?
@riverpod
InventoryLowStockShoppingService inventoryLowStockShoppingService(Ref ref) =>
    InventoryLowStockShoppingService(
      items: ref.watch(inventoryItemRepositoryProvider),
      shopping: ref.watch(shoppingListNamesServiceProvider),
      now: ref.watch(clockProvider),
    );

/// Decides whether to ask, and puts the food on the shopping list.
class InventoryLowStockShoppingService {
  /// Creates the service.
  const new({
    required this._items,
    required this._shopping,
    required this._now,
  });

  final InventoryItemRepository _items;
  final ShoppingListNamesService _shopping;
  final DateTime Function() _now;

  /// Whether to ask about the food of [eaten], from which an eat has just
  /// taken [amount]: when that eat took it from above the mark of "Fast leer"
  /// to at or below it, so that the question comes once until the food is
  /// restocked, and when the food is not on the shopping list already.
  /// [eaten] is the item the eat was started on.
  Future<bool> shouldAsk(InventoryItem eaten, int amount) async {
    final after = await _items.readAll();
    final stored = after.where((item) => item.id == eaten.id).firstOrNull;
    final before = [
      for (final item in after)
        if (item.id != eaten.id) item,
      if (stored == null) eaten else stored.restoredBy(amount) ?? stored,
    ];
    if ((stored ?? eaten).neverStocked) return false;
    final now = _now();
    if (isInventoryFoodLow(before, eaten, now) ||
        !isInventoryFoodLow(after, eaten, now)) {
      return false;
    }
    return !await _shopping.isListed(eaten.name, eaten.brand);
  }

  /// Puts one of the food of [item] on the shopping list, by the name of the
  /// Vorrat item.
  Future<void> addToList(InventoryItem item) =>
      _shopping.add(item.name, brand: item.brand);
}
