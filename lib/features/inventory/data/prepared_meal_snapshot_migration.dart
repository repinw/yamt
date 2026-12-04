import 'package:yamt/features/inventory/domain/inventory_item_stored_json.dart';

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Whether a stored
/// meal or template holds a component whose `source_item_snapshot` has no
/// `never_stocked`.
bool holdsOldSnapshots(Map<String, dynamic> stored) =>
    addNeverStockedToSnapshots(stored) != null;

/// Temporary migration, added in 3.11.1: removed in 3.14.0. The stored meal or
/// template [stored] with `never_stocked: false` in each component snapshot
/// that lacks it, and nothing else changed; null when none lacks it.
Map<String, dynamic>? addNeverStockedToSnapshots(Map<String, dynamic> stored) {
  final components = stored['components'];
  if (components is! List<dynamic>) return null;
  var changed = false;
  final next = [
    for (final component in components)
      if (component is Map<String, dynamic> &&
          component['source_item_snapshot'] is Map<String, dynamic> &&
          isUnmigratedStoredInventoryItem(
            component['source_item_snapshot'] as Map<String, dynamic>,
          ))
        {
          ...component,
          'source_item_snapshot': migrateStoredInventoryItem(
            component['source_item_snapshot'] as Map<String, dynamic>,
          ),
        }
      else
        component,
  ];
  for (final (index, component) in components.indexed) {
    if (!identical(component, next[index])) changed = true;
  }
  return changed ? {...stored, 'components': next} : null;
}

/// Temporary migration, added in 3.11.1: removed in 3.14.0. A repository of
/// meals or templates that can repair the snapshots of one stored document.
abstract interface class OldSnapshotMigratable {
  /// The ids of the documents that held an old snapshot at the last full
  /// read.
  Set<String> get oldSnapshotIds;

  /// Adds `never_stocked: false` to the old snapshots of the document [id] in
  /// a transaction on what the server holds now, and writes nothing else.
  /// False when nothing was written: the document is gone, has the field
  /// everywhere, or the transaction failed (offline).
  Future<bool> migrateOldSnapshots(String id);
}

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Remembers which
/// documents of the last full read held an old snapshot.
mixin OldSnapshotTracking implements OldSnapshotMigratable {
  Set<String> _oldSnapshotIds = const <String>{};

  @override
  Set<String> get oldSnapshotIds => _oldSnapshotIds;

  /// Notes the [documents] of a full read, as (id, data) pairs.
  void noteOldSnapshots(Iterable<(String, Map<String, dynamic>)> documents) {
    _oldSnapshotIds = {
      for (final (id, data) in documents)
        if (holdsOldSnapshots(data)) id,
    };
  }
}
