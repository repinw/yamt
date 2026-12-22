import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/item_icon_sweep.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/household/application/household_scoped_list_feed.dart';
import 'package:yamt/features/inventory/application/inventory_old_rows_migration.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_pending_consumption_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';

part 'inventory_items.g.dart';

/// The one live list of the Vorrat items of the household. Every reader of
/// the list, in the Vorrat and in other features, reads this provider; one
/// retry is one `ref.invalidate(inventoryItemsProvider)`.
///
/// It watches the active household and starts the old
/// rows migration with the first list, and shows the stock that a finalized
/// eat left before the stream catches up. `InventoryItemsController` writes;
/// it lays what it wrote over the list with [publish].
@riverpod
class InventoryItems extends _$InventoryItems {
  late final _feed = HouseholdScopedListFeed<InventoryItem>(
    ref: () => ref,
    watch: () => ref.read(inventoryItemRepositoryProvider).watchAll(),
    setState: (next) => state = next,
  );

  @override
  FutureOr<List<InventoryItem>> build() async {
    listenSelf(reportItemIcons(ref, 'inventory', inventoryKnownIcons));
    final finalizations = ref
        .watch(inventoryPendingConsumptionStoreProvider)
        .finalizations
        .listen((event) {
          final items = _feed.items;
          final next = items == null ? null : event.applyTo(items);
          if (next != null) {
            _feed.publish(next);
          }
        });
    ref
      ..watch(householdDataOwnerUserIdProvider)
      ..watch(inventoryItemRepositoryProvider)
      ..onDispose(() {
        unawaited(_feed.close());
        unawaited(finalizations.cancel());
      });
    await waitForHouseholdDataOwnerProfile(ref);
    if (!ref.mounted) return const <InventoryItem>[];
    final loaded = _feed.start();
    unawaited(migrateOldInventoryRows(ref, loaded));
    return await loaded;
  }

  /// Starts watching the household again and shows loading meanwhile.
  Future<void> refresh() => _feed.refresh();

  /// Counts the starts of the watch. A write that began in an earlier one
  /// must not publish, and a delete of an earlier one is not undone.
  int generation() => _feed.generation;

  /// The newest list, streamed or published, or null before the first one.
  List<InventoryItem>? latest() => _feed.items;

  /// Shows [items], which a write left, as the newest list.
  void publish(List<InventoryItem> items) => _feed.publish(items);
}
