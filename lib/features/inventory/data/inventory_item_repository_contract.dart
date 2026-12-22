import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// Persists user-specific inventory items.
abstract interface class InventoryItemRepository {
  /// Watch all.
  Stream<List<InventoryItem>> watchAll();

  /// Read all.
  Future<List<InventoryItem>> readAll();

  /// Reads the items a change starts from: from the local cache while a
  /// [watchAll] of this repository runs and has delivered a list, otherwise
  /// from the server. The cache holds the app's own writes at once and
  /// works offline; its first list after a cold start may come from the
  /// persisted cache before the server answers.
  Future<List<InventoryItem>> readAllForChange();

  /// Writes [item] alone; the other items of the household stay untouched.
  Future<bool> save(InventoryItem item);

  /// Deletes the item [itemId] alone.
  Future<bool> delete(String itemId);

  /// Append all.
  Future<bool> appendAll(List<InventoryItem> items);

  /// Stores the drawn [icons] (by item id) on the items (#967), in one
  /// transaction. Only the icon is written, onto the item as the server holds
  /// it; one that is gone, renamed or has a named icon by then is left as it
  /// is. The user's saves do not wait for it. Returns the ids written. Throws
  /// when the transaction fails, as it does offline, and while signed out or
  /// when the store cannot update items; nothing is queued then.
  Future<Set<String>> updateIcons(Map<String, ItemIconToStore> icons);
}

/// Writes a list change one item at a time.
extension InventoryItemListChanges on InventoryItemRepository {
  /// Saves the items of [next] that differ from [previous] and deletes the
  /// ones that [next] leaves out. Items in neither list stay untouched.
  Future<bool> saveChanges({
    required List<InventoryItem> previous,
    required List<InventoryItem> next,
  }) async {
    final before = {for (final item in previous) item.id: item};
    final nextIds = {for (final item in next) item.id};
    var saved = true;
    for (final item in next) {
      if (before[item.id] != item) {
        saved = await save(item) && saved;
      }
    }
    for (final id in before.keys) {
      if (!nextIds.contains(id)) {
        saved = await delete(id) && saved;
      }
    }
    return saved;
  }
}

/// Reads limited recent manual inventory items.
abstract interface class InventoryItemRecentManualReader {
  /// Whether recent manual reads are handled without loading all items.
  bool get supportsLimitedRecentManualReads;

  /// Reads recent manual items, newest first.
  Future<List<InventoryItem>> readRecentManualItems({required int limit});
}

/// Changes the stored content of the item [id]: gets the content as it is
/// stored now and returns the content to write, or null to write nothing.
typedef InventoryItemStoredChange = Map<String, dynamic>? Function(
  String id,
  Map<String, dynamic> stored,
);

/// Changes stored items one by one, in a transaction.
///
/// Temporary migration, added in 3.11.1: removed in 3.14.0.
abstract interface class InventoryItemStoredUpdater {
  /// The ids of the items that the last full read held without
  /// `never_stocked`.
  Set<String> get unmigratedIds;

  /// Runs [change] on the content of the item [id] as the server holds it
  /// right now, and writes the result in the same transaction. False when
  /// nothing was written: the item is gone or [change] gave null. Throws when
  /// the transaction fails, as it does offline.
  Future<bool> updateStored(String id, InventoryItemStoredChange change);
}
