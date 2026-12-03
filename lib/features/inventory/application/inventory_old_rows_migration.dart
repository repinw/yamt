import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/features/inventory/data/inventory_item_migration.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stored_json.dart';
import 'package:yamt/features/inventory/domain/inventory_old_direct_eat.dart';

/// The pass that runs per repository, so that a rebuild of the Vorrat does not
/// start a second one.
final _passes = Expando<Future<void>>('InventoryOldRowsMigration');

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
  return _passes[repository] ??= _pass(
    ref,
    repository,
    loaded,
  ).whenComplete(() => _passes[repository] = null);
}

Future<void> _pass(
  Ref ref,
  InventoryItemRepository repository,
  Future<List<InventoryItem>> loaded,
) async {
  try {
    final items = await loaded;
    if (!ref.mounted || !_hasWork(repository, items)) return;
    final status = await _updateStatus(ref);
    if (status == null || status is AppUpdateRequired) return;
    if (repository is InventoryItemStoredUpdater) {
      await _migrateStored(repository as InventoryItemStoredUpdater);
    } else {
      await _markSaved(repository, await repository.readAllForChange());
    }
  } on Object catch (error, stackTrace) {
    log(
      'Old Vorrat items stay unmigrated.',
      name: 'InventoryOldRowsMigration',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

bool _hasWork(InventoryItemRepository repository, List<InventoryItem> items) =>
    repository is InventoryItemStoredUpdater
    ? (repository as InventoryItemStoredUpdater).unmigratedIds.isNotEmpty
    : items.any(_isUnmarkedDirectEat);

bool _isUnmarkedDirectEat(InventoryItem item) =>
    isOldDirectEatRow(item) && !item.neverStocked;

Future<void> _migrateStored(InventoryItemStoredUpdater updater) async {
  for (final id in updater.unmigratedIds.toList()) {
    await updater.updateStored(id, _fieldOntoStored);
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

/// The update status, once it has a value; its error when it fails; null when
/// [ref] is disposed first. The provider lives until then.
Future<AppUpdateStatus?> _updateStatus(Ref ref) {
  final done = Completer<AppUpdateStatus?>();
  ref.onDispose(() {
    if (!done.isCompleted) done.complete();
  });
  final subscription = ref.listen(appUpdateStatusProvider, (_, next) {
    if (done.isCompleted) return;
    switch (next) {
      case AsyncData(:final value):
        done.complete(value);
      case AsyncError(:final error, :final stackTrace):
        done.completeError(error, stackTrace);
      case AsyncLoading():
    }
  }, fireImmediately: true);
  return done.future.whenComplete(subscription.close);
}
