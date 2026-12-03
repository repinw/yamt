import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Whether a stored
/// inventory item is from before `never_stocked`.
bool isUnmigratedStoredInventoryItem(Map<String, dynamic> json) =>
    !json.containsKey('never_stocked');

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Reads a stored
/// inventory item from before `never_stocked` in the shape with it: not
/// marked. The pass over the stored documents marks the old rows that an eat
/// straight into the diary left, and stores the field on every old item. A
/// document that has the field is returned as it is.
Map<String, dynamic> migrateStoredInventoryItem(Map<String, dynamic> json) =>
    isUnmigratedStoredInventoryItem(json)
    ? {...json, 'never_stocked': false}
    : json;

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Reads the Vorrat
/// item that a prepared meal or template stored as the snapshot of a
/// component, which may be from before `never_stocked`.
InventoryItem readStoredSourceItemSnapshot(Object? json) =>
    InventoryItem.fromJson(
      migrateStoredInventoryItem(json! as Map<String, dynamic>),
    );
