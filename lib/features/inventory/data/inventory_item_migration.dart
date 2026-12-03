import 'package:yamt/core/data/firestore_json_normalizer.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository_contract.dart';
import 'package:yamt/features/inventory/data/inventory_item_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_write_queue.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stored_json.dart';

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Reads the stored
/// item [data] of the document [id], migrated by [migrateStoredInventoryItem].
InventoryItem readStoredInventoryItem(String id, Map<String, dynamic> data) =>
    InventoryItem.fromJson(
      withDocumentId(id, migrateStoredInventoryItem(data)),
    );

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Remembers which
/// documents the last full read held without `never_stocked`, and changes one
/// stored item in a transaction.
mixin InventoryItemUnmigratedTracking on InventoryItemWriteQueue
    implements InventoryItemStoredUpdater {
  Set<String> _unmigratedIds = const <String>{};

  @override
  Set<String> get unmigratedIds => _unmigratedIds;

  /// Notes the documents of a full read and returns them.
  List<InventoryItemDocument> noteUnmigrated(
    List<InventoryItemDocument> documents,
  ) {
    _unmigratedIds = {
      for (final document in documents)
        if (isUnmigratedStoredInventoryItem(document.data)) document.id,
    };
    return documents;
  }

  /// Changes the stored item [id] through [store] in a transaction, after
  /// the writes queued before it; false when [store] cannot, or nothing was
  /// written (see [InventoryItemStoredUpdater.updateStored]).
  Future<bool> updateStoredItem(
    InventoryItemStore store,
    String householdId,
    String id,
    InventoryItemStoredChange change,
  ) {
    if (store is! InventoryItemStoredUpdateStore) {
      return Future<bool>.value(false);
    }
    final updater = store as InventoryItemStoredUpdateStore;
    return runExclusiveWrite(
      () => updater.updateStored(
        householdId: householdId,
        id: id,
        change: (stored) => change(id, stored),
      ),
    );
  }
}
