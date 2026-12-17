import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/serialized_mutation_queue.dart';
import 'package:yamt/features/inventory/application/inventory_item_discard_service.dart';
import 'package:yamt/features/inventory/application/inventory_item_edit_service.dart';
import 'package:yamt/features/inventory/application/inventory_item_mutation_service.dart';
import 'package:yamt/features/inventory/application/inventory_item_writer.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/'
    'global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_discard_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_discard_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stock_changes.dart';

part 'inventory_item_changes.g.dart';

const _logName = 'InventoryItemsController';

/// The item changes of `InventoryItemsController`. Each change runs on a
/// queue, so it starts from the list the one before wrote, and lays what it
/// wrote over [InventoryItems]. Meals, the cooking mode and receipts still
/// write items beside this queue.
///
/// It holds the queue, so its owner keeps it alive with a listener. It reads
/// its dependencies per change instead of watching them: a rebuild would
/// make a new notifier with an empty queue.
@riverpod
class InventoryItemChanges extends _$InventoryItemChanges {
  final _queue = SerializedMutationQueue();

  @override
  void build() {
    // Kept so the list outlives a single write; its changes need no rebuild
    // here.
    ref.listen(inventoryItemsProvider, (_, _) {});
  }

  InventoryItemMutationService get _mutations => InventoryItemMutationService(
    writer: ref.read(inventoryItemWriterProvider),
    clock: ref.read(clockProvider),
  );

  InventoryItemDiscardService get _discards => InventoryItemDiscardService(
    writer: ref.read(inventoryItemWriterProvider),
    discardEvents: ref.read(inventoryDiscardEventRepositoryProvider),
    clock: ref.read(clockProvider),
  );

  InventoryItemEditService get _edits => InventoryItemEditService(
    writer: ref.read(inventoryItemWriterProvider),
    globalFoods: ref.read(globalFoodItemRepositoryProvider),
    barcodeCandidates: ref.read(globalBarcodeCandidateRepositoryProvider),
    clock: ref.read(clockProvider),
  );

  /// Runs [change] on the queue with the cached list (#309) and lays the
  /// written list over the shown one unless the household or refresh moved on.
  Future<T> _mutate<T>(
    T fallback,
    Future<InventoryItemChange<T>> Function(List<InventoryItem> items) change,
  ) {
    return _queue.run<T>(
      onError: (error, stackTrace) => log(
        'Unexpected inventory mutation error.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      ),
      operation: () async {
        final list = ref.read(inventoryItemsProvider.notifier);
        final generation = list.generation();
        final repository = ref.read(inventoryItemRepositoryProvider);
        final items = await repository.readAllForChange();
        if (!ref.mounted) {
          return fallback;
        }
        final (:result, :written) = await change(items);
        final current = list.latest();
        if (written != null &&
            current != null &&
            generation == list.generation()) {
          list.publish(
            applyInventoryItemChanges(
              current: current,
              previous: items,
              next: written,
            ),
          );
        }
        return result;
      },
      fallbackValue: fallback,
    );
  }

  /// Eats [amount] of the item and returns the amount it removed.
  Future<InventoryItemReductionResult?> eat(
    String itemId,
    int amount, {
    DateTime? consumedAt,
  }) {
    if (amount < 1) return Future<InventoryItemReductionResult?>.value();
    return _mutate(
      null,
      (items) => _mutations.eat(items, itemId, amount, consumedAt: consumedAt),
    );
  }

  /// Throws away [amount] of the item and returns the amount it discarded.
  Future<InventoryItemDiscardResult?> throwAway(
    String itemId,
    int amount,
    InventoryDiscardReason reason,
  ) {
    if (amount < 1) return Future<InventoryItemDiscardResult?>.value();
    return _mutate(
      null,
      (items) => _discards.throwAway(items, itemId, amount, reason),
    );
  }

  /// Restores stock for a thrown-away item and deletes its discard event.
  Future<bool> undoThrowAway({
    required String itemId,
    required int amount,
    required String discardEventId,
  }) {
    if (amount < 1 || discardEventId.trim().isEmpty) {
      return Future<bool>.value(false);
    }
    return _mutate(
      false,
      (items) => _discards.undoThrowAway(
        items,
        itemId: itemId,
        amount: amount,
        discardEventId: discardEventId,
      ),
    );
  }

  /// Returns several amounts to their items in one write. Nothing changes
  /// when an item is missing or an amount is below 1.
  Future<bool> restore(Map<String, int> amountsByItemId) {
    if (amountsByItemId.isEmpty || amountsByItemId.values.any((a) => a < 1)) {
      return Future<bool>.value(false);
    }
    return _mutate(
      false,
      (items) => _mutations.restore(items, amountsByItemId),
    );
  }

  /// Adds a newly created item and shows it once it is written, so follow-up
  /// flows can reference it before the item stream catches up.
  Future<bool> add(InventoryItem item) =>
      _mutate(false, (items) => _mutations.add(items, item));

  /// Deletes the item; returns it with its place for [restoreDeleted], or
  /// null when nothing was deleted.
  Future<DeletedInventoryItem?> delete(String itemId) =>
      _mutate(null, (items) => _mutations.delete(items, itemId));

  /// Puts a [deleted] item back at its place.
  Future<bool> restoreDeleted(DeletedInventoryItem deleted) =>
      _mutate(false, (items) => _mutations.restoreDeleted(items, deleted));

  /// Saves an edit of a full item.
  Future<bool> update(InventoryItem item) =>
      _mutate(false, (items) => _edits.update(items, item));

  /// Saves [change] of the AI food [itemId], which keeps its stock (#763).
  Future<bool> changeAiFood(String itemId, AiFoodChange change) =>
      _mutate(false, (items) => _edits.changeAiFood(items, itemId, change));

  /// Points [pendingItem] at the catalog product [globalFoodItemId], see
  /// [InventoryItemEditService.linkToCatalog].
  Future<bool> linkToCatalog(
    InventoryItem pendingItem,
    String globalFoodItemId,
  ) => _mutate(
    false,
    (items) => _edits.linkToCatalog(items, pendingItem, globalFoodItemId),
  );

  /// Replaces the product reference on an existing full inventory item.
  Future<bool> swap({
    required String itemId,
    required GlobalFoodItem resolvedProduct,
    required FoodSharing sharing,
    String? weight,
    bool aiEstimated = false,
    SavedFoodEstimate? aiEstimate,
  }) {
    return _mutate(
      false,
      (items) => _edits.swap(
        items,
        itemId: itemId,
        resolvedProduct: resolvedProduct,
        sharing: sharing,
        weight: weight,
        aiEstimated: aiEstimated,
        aiEstimate: aiEstimate,
      ),
    );
  }
}
