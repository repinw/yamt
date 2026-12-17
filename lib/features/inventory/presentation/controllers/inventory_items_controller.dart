import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/inventory_item_changes.dart';
import 'package:yamt/features/inventory/application/inventory_item_discard_service.dart';
import 'package:yamt/features/inventory/application/inventory_item_edit_service.dart';
import 'package:yamt/features/inventory/application/inventory_item_mutation_service.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_discard_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_shopping.dart';
import 'package:yamt/features/shoppinglist/application/'
    'shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_revert.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';

part 'inventory_items_controller.g.dart';

/// The screens' door to Vorrat item changes: it keeps [InventoryItemChanges]
/// alive, forwards to it, and keeps the undo state of a delete. The list
/// itself is [InventoryItems].
@riverpod
class InventoryItemsController extends _$InventoryItemsController {
  late InventoryItemChanges _changes;
  ({DeletedInventoryItem deleted, int generation})? _pendingDeletedItem;

  @override
  void build() {
    // Kept so the list outlives a single write and the undo state below
    // stays in step with it; the list's changes need no rebuild here.
    ref.listen(inventoryItemsProvider, (_, _) {});
    // Watched, so the changes and their write queue live as long as this
    // controller; a call after it is disposed fails inside the queue.
    _changes = ref.watch(inventoryItemChangesProvider.notifier);
  }

  InventoryItems get _list => ref.read(inventoryItemsProvider.notifier);

  /// Delete item.
  Future<bool> deleteItem(String itemId) async {
    final deleted = await _changes.delete(itemId);
    if (deleted != null) {
      _pendingDeletedItem = (deleted: deleted, generation: _list.generation());
    }
    return deleted != null;
  }

  /// Undo last deleted item.
  Future<bool> undoLastDeletedItem() async {
    final pending = _pendingDeletedItem;
    // A household switch or refresh since the delete starts a new list.
    if (pending == null || pending.generation != _list.generation()) {
      return false;
    }
    final restored = await _changes.restoreDeleted(pending.deleted);
    if (restored && identical(_pendingDeletedItem, pending)) {
      _pendingDeletedItem = null;
    }
    return restored;
  }

  /// Eat item and return the actual reduced amount.
  Future<InventoryItemReductionResult?> eatItemDetailed(
    String itemId,
    int amount, {
    DateTime? consumedAt,
  }) {
    return _changes.eat(itemId, amount, consumedAt: consumedAt);
  }

  /// Throw away item and return the actual discarded amount.
  Future<InventoryItemDiscardResult?> throwAwayItemDetailed(
    String itemId,
    int amount,
    InventoryDiscardReason reason,
  ) {
    return _changes.throwAway(itemId, amount, reason);
  }

  /// Returns several amounts to their items in one write. Nothing changes
  /// when an item is missing or an amount is below 1.
  Future<bool> restoreConsumedItems(Map<String, int> amountsByItemId) {
    return _changes.restore(amountsByItemId);
  }

  /// Restore stock for a thrown-away item and delete its discard event.
  Future<bool> undoThrowAwayItem({
    required String itemId,
    required int amount,
    required String discardEventId,
  }) {
    return _changes.undoThrowAway(
      itemId: itemId,
      amount: amount,
      discardEventId: discardEventId,
    );
  }

  /// Buy again item.
  Future<ShoppingListRevert?> buyAgainItem(InventoryItem item) {
    return addSourceItemToShoppingList(
      item: (
        name: item.name,
        brand: item.brand,
        initialQuantity: item.initialQuantity,
        unitPrice: item.unitPrice,
      ),
      addItem: ref
          .read(shoppingListControllerProvider.notifier)
          .addItemWithRevert,
      stock: shoppingStockLinkOf(item),
    );
  }

  /// Undoes [buyAgainItem].
  Future<bool> undoBuyAgainItem(ShoppingListRevert revert) =>
      ref.read(shoppingListControllerProvider.notifier).revert(revert);

  /// Update item.
  Future<bool> updateItem(InventoryItem item) => _changes.update(item);

  /// Saves [change] of the AI food [itemId], which keeps its stock (#763).
  Future<bool> changeAiFood(String itemId, AiFoodChange change) =>
      _changes.changeAiFood(itemId, change);

  /// Points [pendingItem] at the catalog product [globalFoodItemId], see
  /// [InventoryItemEditService.linkToCatalog].
  Future<bool> linkToCatalog(
    InventoryItem pendingItem,
    String globalFoodItemId,
  ) => _changes.linkToCatalog(pendingItem, globalFoodItemId);

  /// Replaces the product reference on an existing full inventory item.
  Future<bool> swapItemCandidate({
    required String itemId,
    required GlobalFoodItem resolvedProduct,
    required FoodSharing sharing,
    String? weight,
    bool aiEstimated = false,
    SavedFoodEstimate? aiEstimate,
  }) {
    return _changes.swap(
      itemId: itemId,
      resolvedProduct: resolvedProduct,
      sharing: sharing,
      weight: weight,
      aiEstimated: aiEstimated,
      aiEstimate: aiEstimate,
    );
  }

  /// Adds a newly created item and shows it once it is written, so follow-up
  /// flows can reference it before the item stream catches up.
  Future<bool> addItem(InventoryItem item) => _changes.add(item);
}
