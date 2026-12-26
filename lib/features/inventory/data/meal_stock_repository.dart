import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/firestore_atomic_replace_service.dart';
import 'package:yamt/core/data/firestore_offline_writes.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/household/data/household_key_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_documents.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'meal_stock_repository.g.dart';

const _logName = 'MealStockRepository';

/// The repository that writes meals together with their stock.
@riverpod
MealStockRepository mealStockRepository(Ref ref) {
  return MealStockRepository(scope: ref.watch(householdDataScopeProvider));
}

/// The household collections that a change of the stock writes.
typedef StockCollections = ({
  SealedCollection items,
  SealedCollection meals,
  SealedCollection events,
});

/// The sealed Vorrat item, meal and history collections of [scope].
StockCollections stockCollectionsOf(HouseholdDataScope scope) {
  final household = scope.firestore
      .collection('households')
      .doc(scope.householdId);
  return (
    items: SealedCollection(
      household.collection('inventory_items'),
      cipher: scope.cipher,
      plaintextFields: inventoryItemPlaintextFields,
    ),
    meals: SealedCollection(
      household.collection('prepared_meals'),
      cipher: scope.cipher,
    ),
    events: SealedCollection(
      household.collection('inventory_activity_events'),
      cipher: scope.cipher,
      plaintextFields: inventoryActivityEventPlaintextFields,
    ),
  );
}

/// Writes meals, the stock they take or give back and its history in one
/// batch.
class MealStockRepository {
  /// Creates the repository for the household [_scope], or `null` while
  /// signed out.
  const new({required this._scope});

  final HouseholdDataScope? _scope;

  /// Writes [items] and [meals], deletes [deletedItemIds] and
  /// [deletedMealIds] and adds [events]. Either all of it is written or
  /// nothing. Firestore queues the batch offline; a server rejection is only
  /// logged. The batch goes around the internal write queues of the item and
  /// meal repositories.
  ///
  /// Throws a [StateError] while signed out, or when the batch would exceed
  /// Firestore's write limit; then nothing is written.
  Future<void> saveStockChange({
    required List<InventoryItem> items,
    required List<String> deletedItemIds,
    required List<PreparedMeal> meals,
    required List<String> deletedMealIds,
    required List<InventoryActivityEvent> events,
  }) async {
    final scope = _scope;
    if (scope == null) {
      throw StateError('No household to save the stock in.');
    }
    final writes =
        items.length +
        deletedItemIds.length +
        meals.length +
        deletedMealIds.length +
        events.length;
    if (writes == 0) {
      return;
    }
    if (writes > defaultMaxFirestoreBatchOperations) {
      throw StateError('The stock change needs $writes writes.');
    }
    final collections = stockCollectionsOf(scope);
    final sealedItems = await collections.items.sealAll({
      for (final item in items) item.id: normalizedInventoryItem(item).toJson(),
    });
    final sealedMeals = await collections.meals.sealAll({
      for (final meal in meals) meal.id: meal.toJson(),
    });
    final sealedEvents = await collections.events.sealAll({
      for (final event in events) event.id: event.toJson(),
    });
    final batch = scope.firestore.batch();
    for (final (collection, documents) in [
      (collections.items, sealedItems),
      (collections.meals, sealedMeals),
      (collections.events, sealedEvents),
    ]) {
      for (final MapEntry(key: id, value: data) in documents.entries) {
        batch.set(collection.reference.doc(id), data);
      }
    }
    for (final id in deletedItemIds) {
      batch.delete(collections.items.reference.doc(id));
    }
    for (final id in deletedMealIds) {
      batch.delete(collections.meals.reference.doc(id));
    }
    commitBatchInBackground(
      batch,
      failureMessage:
          'Server rejected a stock change of household ${scope.householdId}.',
      logName: _logName,
    );
  }
}
