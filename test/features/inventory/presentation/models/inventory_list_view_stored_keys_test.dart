import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_item_sort_mode.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_list_view_preferences.dart';

import '../../../../helpers/memory_app_preferences.dart';

// View and sort are enum names; hide consumed and group by receipt are the
// ints 1 and 0 (not removed), under their original names.
void main() {
  const store = InventoryListViewPreferencesStore();

  test('reads what an install stored raw', () {
    final preferences = MemoryAppPreferences(
      initialStrings: {
        'inventory_list_view_mode': 'tiles',
        'inventory_list_sort_mode': 'recentlyAddedAscending',
      },
      initialInts: {
        'inventory_list_hide_consumed': 0,
        'inventory_list_group_by_receipt': 1,
      },
    );

    final read = store.read(preferences);

    expect(read.viewMode, InventoryListViewMode.tiles);
    expect(read.sortMode, InventoryItemSortMode.recentlyAddedAscending);
    expect(read.hideConsumed, isFalse);
    expect(read.groupByReceipt, isTrue);
  });

  test('a stored 1 for hide consumed and 0 for group reads as is', () {
    final read = store.read(
      MemoryAppPreferences(
        initialInts: {
          'inventory_list_hide_consumed': 1,
          'inventory_list_group_by_receipt': 0,
        },
      ),
    );

    expect(read.hideConsumed, isTrue);
    expect(read.groupByReceipt, isFalse);
  });

  test('missing values keep the defaults: hide consumed on, group off', () {
    final read = store.read(MemoryAppPreferences());

    expect(read.viewMode, InventoryListViewMode.list);
    expect(read.sortMode, InventoryItemSortMode.recentlyEatenDescending);
    expect(read.hideConsumed, isTrue);
    expect(read.groupByReceipt, isFalse);
  });

  test('write stores enum names and the ints 1 and 0', () async {
    final preferences = MemoryAppPreferences();

    await store.save(
      preferences,
      const InventoryListViewPreferences(
        viewMode: InventoryListViewMode.tiles,
        sortMode: InventoryItemSortMode.recentlyAddedAscending,
        hideConsumed: false,
        groupByReceipt: true,
      ),
    );

    expect(preferences.getStringSync('inventory_list_view_mode'), 'tiles');
    expect(
      preferences.getStringSync('inventory_list_sort_mode'),
      'recentlyAddedAscending',
    );
    expect(preferences.getIntSync('inventory_list_hide_consumed'), 0);
    expect(preferences.getIntSync('inventory_list_group_by_receipt'), 1);
    expect(await preferences.keys(), {
      'inventory_list_view_mode',
      'inventory_list_sort_mode',
      'inventory_list_hide_consumed',
      'inventory_list_group_by_receipt',
    });
  });

  test('write keeps off flags as 0 and 1, never removes them', () async {
    final preferences = MemoryAppPreferences();

    await store.save(preferences, const InventoryListViewPreferences());

    expect(preferences.getIntSync('inventory_list_hide_consumed'), 1);
    expect(preferences.getIntSync('inventory_list_group_by_receipt'), 0);
  });
}
