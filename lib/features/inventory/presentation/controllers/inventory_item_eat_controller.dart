import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/ref_while_alive.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_combined_eat_service.dart';
import 'package:yamt/features/inventory/application/inventory_eat_service.dart';
import 'package:yamt/features/inventory/application/inventory_entry_delete_service.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/inventory_low_stock_shopping_service.dart';
import 'package:yamt/features/inventory/application/inventory_plan_service.dart';
import 'package:yamt/features/inventory/application/inventory_same_food_service.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stock_changes.dart';
import 'package:yamt/features/inventory/domain/inventory_replenishment.dart';

part 'inventory_item_eat_controller.g.dart';

/// Eats Vorrat items for the eat flows: eats, logs a combined entry, asks
/// about a low stock, and undoes an eat or a plan.
@riverpod
class InventoryItemEatController extends _$InventoryItemEatController {
  @override
  FutureOr<void> build() {}

  /// The item [itemId] as the Vorrat list shows it now, whose stock caps an
  /// eat from the list. Reads the Vorrat while the list has not loaded.
  /// Null when the list lacks it, or when the read fails.
  Future<InventoryItem?> shownStock(String itemId) async {
    final shown = ref.read(inventoryItemsProvider).asData?.value;
    try {
      final List<InventoryItem> items;
      if (shown == null) {
        items = await ref.whileAlive(
          inventoryItemRepositoryProvider,
          (repository) => repository.readAllForChange(),
        );
      } else {
        items = shown;
      }
      return findInventoryItem(items, itemId);
    } on Object catch (error, stackTrace) {
      developer.log(
        'Could not read the stock of item $itemId.',
        name: 'InventoryItemEatController',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Eats [request] of [item], its stock capped at [stock]
  /// ([InventoryEatService.eat]).
  ///
  /// When the calorie editor has to finish the eat, this controller and the
  /// service stay alive until `confirm` or `cancel` of the returned outcome
  /// has run, so the eat finishes after the eat page closed.
  Future<InventoryEatOutcome> eat({
    required InventoryItem item,
    required InventoryItemEatRequest request,
    InventoryItem? stock,
  }) async {
    final link = ref.keepAlive();
    final service = ref.listen(inventoryEatServiceProvider, (_, _) {});
    var released = false;
    void release() {
      if (released) {
        return;
      }
      released = true;
      service.close();
      link.close();
    }

    try {
      final outcome = await service.read().eat(
        item: item,
        request: request,
        stock: stock,
      );
      if (outcome is! InventoryEatNeedsEditor) {
        release();
        return outcome;
      }
      return InventoryEatNeedsEditor(
        profile: outcome.profile,
        inventoryContext: outcome.inventoryContext,
        confirm: (edited) async {
          try {
            return await outcome.confirm(edited);
          } finally {
            release();
          }
        },
        cancel: () async {
          try {
            await outcome.cancel();
          } finally {
            release();
          }
        },
      );
    } on Object {
      release();
      rethrow;
    }
  }

  /// Logs [foods] as one combined diary entry
  /// ([InventoryCombinedEatService.save]). Returns null when nothing was
  /// saved.
  Future<InventoryCombinedEaten?> logCombined({
    required List<(InventoryItem, InventoryItemEatRequest, InventoryItem)>
    foods,
    required DateTime loggedAt,
    required MealType mealType,
  }) => ref.whileAlive(
    inventoryCombinedEatServiceProvider,
    (service) =>
        service.save(foods: foods, loggedAt: loggedAt, mealType: mealType),
  );

  /// How little is left of the food of [item], from which an eat has just
  /// taken [amount], when to ask about putting it on the shopping list, else
  /// null
  /// ([InventoryLowStockShoppingService]).
  Future<InventoryShortage?> shortageToAsk(
    InventoryItem item,
    int amount, {
    List<(InventoryItem, int)> alsoEaten = const [],
  }) => ref.whileAlive(
    inventoryLowStockShoppingServiceProvider,
    (service) => service.shortageToAsk(item, amount, alsoEaten: alsoEaten),
  );

  /// Puts the food of [item] on the shopping list.
  Future<void> addToShoppingList(InventoryItem item) => ref.whileAlive(
    inventoryLowStockShoppingServiceProvider,
    (service) => service.addToList(item),
  );

  /// Undoes an eat: deletes [entry] and returns its amount to the stock.
  Future<bool> undo(CalorieEntry entry) =>
      ref.whileAlive(inventoryEntryDeleteServiceProvider, (service) async {
        final result = await service.delete(entry, restoreToInventory: true);
        return result.isSuccess;
      });

  /// The Vorrat packs with stock left that hold the product with
  /// [barcode], in eating order.
  Future<List<InventoryItem>> loadPacksWithBarcode(String? barcode) =>
      ref.whileAlive(
        inventorySameFoodServiceProvider,
        (service) => service.loadPacksWithBarcode(barcode),
      );

  /// Whether [request] becomes a plan: the user plans it, or its day lies
  /// after today.
  bool isPlan(InventoryItemEatRequest request) =>
      ref.read(inventoryPlanServiceProvider).isPlan(request);

  /// Plans [request] for [item], a food that is not in the Vorrat, such as
  /// a search result.
  Future<InventoryEatOutcome> planNew({
    required InventoryItem item,
    required InventoryItemEatRequest request,
  }) => ref.whileAlive(
    inventoryPlanServiceProvider,
    (planner) => planner.plan(item: item, request: request, inVorrat: false),
  );

  /// Undoes a plan: deletes [plans]. Returns false when it failed.
  Future<bool> unplan(List<CalorieEntry> plans) => ref.whileAlive(
    inventoryPlanServiceProvider,
    (planner) async =>
        !(await AsyncValue.guard(() => planner.unplan(plans))).hasError,
  );
}
