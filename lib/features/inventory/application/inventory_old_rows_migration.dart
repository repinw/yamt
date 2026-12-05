import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamt/features/inventory/application/inventory_migration_pass.dart';
import 'package:yamt/features/inventory/data/inventory_item_migration.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stored_json.dart';
import 'package:yamt/features/inventory/domain/inventory_old_direct_eat.dart';

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Brings the Vorrat
/// items from before `neverStocked` into the shape with it, once the update
/// status says that this app is not below the minimum version (an older app
/// must not rewrite what a newer one migrated).
///
/// Only the documents that are stored without `never_stocked` are touched.
/// For each one a transaction reads the document from the server again, and
/// writes that field alone onto what is stored there: true for a row that an
/// eat straight into the diary left behind ([isOldDirectEatRow]), false for
/// the others. A document that is gone, already has the field, or cannot be
/// written now (offline) is left, and the next start picks it up again.
/// Nothing else of an item is written, and nothing is deleted.
///
/// [loaded] is the first list of the Vorrat; without work in it nothing else
/// is asked. A repository that cannot run transactions (the in-memory ones)
/// gets the matching rows saved marked instead. A failure is logged and the
/// items stay as they are. At most one pass runs per repository.
Future<void> migrateOldInventoryRows(
  Ref ref,
  Future<List<InventoryItem>> loaded,
) {
  final repository = ref.read(inventoryItemRepositoryProvider);
  return runInventoryMigrationPass(
    ref,
    repository,
    name: 'InventoryOldRowsMigration',
    hasWork: () async => _hasWork(repository, await loaded),
    migrate: () async {
      if (repository is InventoryItemStoredUpdater) {
        await _migrateStored(repository as InventoryItemStoredUpdater);
      } else {
        await _markSaved(repository, await repository.readAllForChange());
      }
    },
  );
}

bool _hasWork(InventoryItemRepository repository, List<InventoryItem> items) =>
    repository is InventoryItemStoredUpdater
    ? (repository as InventoryItemStoredUpdater).unmigratedIds.isNotEmpty
    : items.any(_isUnmarkedDirectEat);

bool _isUnmarkedDirectEat(InventoryItem item) =>
    isOldDirectEatRow(item) && !item.neverStocked;

Future<void> _migrateStored(InventoryItemStoredUpdater updater) async {
  for (final id in updater.unmigratedIds.toList()) {
    try {
      await updater.updateStored(id, _fieldOntoStored);
    } on Object catch (error, stackTrace) {
      // The item stays unmigrated; the next start tries it again.
      log(
        'Old stored item $id stays unmigrated.',
        name: 'InventoryOldRowsMigration',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

/// The stored content of the item [id] with `never_stocked`, or null when it
/// has the field already.
Map<String, dynamic>? _fieldOntoStored(
  String id,
  Map<String, dynamic> stored,
) => isUnmigratedStoredInventoryItem(stored)
    ? {
        ...stored,
        'never_stocked': isOldDirectEatRow(readStoredInventoryItem(id, stored)),
      }
    : null;

Future<void> _markSaved(
  InventoryItemRepository repository,
  List<InventoryItem> items,
) => repository.saveChanges(
  previous: items,
  next: [
    for (final item in items)
      if (_isUnmarkedDirectEat(item))
        item.copyWith(neverStocked: true)
      else
        item,
  ],
);
