import 'package:meta/meta.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_item_sort_mode.dart';

/// Layout of the Vorrat list.
enum InventoryListViewMode {
  /// One row per entry.
  list,

  /// A grid of small tiles for a quick overview.
  tiles,
}

/// View settings of the Vorrat list that survive a restart.
@immutable
class InventoryListViewPreferences {
  /// Creates the settings.
  const new({
    this.viewMode = InventoryListViewMode.list,
    this.sortMode = InventoryItemSortMode.recentlyEatenDescending,
    this.hideConsumed = true,
    this.groupByReceipt = false,
  });

  /// List or tiles.
  final InventoryListViewMode viewMode;

  /// Order of the entries.
  final InventoryItemSortMode sortMode;

  /// Whether used-up foods and meals are hidden.
  final bool hideConsumed;

  /// Whether foods are grouped by the receipt they came from.
  final bool groupByReceipt;

  /// Copy with.
  InventoryListViewPreferences copyWith({
    InventoryListViewMode? viewMode,
    InventoryItemSortMode? sortMode,
    bool? hideConsumed,
    bool? groupByReceipt,
  }) {
    return InventoryListViewPreferences(
      viewMode: viewMode ?? this.viewMode,
      sortMode: sortMode ?? this.sortMode,
      hideConsumed: hideConsumed ?? this.hideConsumed,
      groupByReceipt: groupByReceipt ?? this.groupByReceipt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is InventoryListViewPreferences &&
      other.viewMode == viewMode &&
      other.sortMode == sortMode &&
      other.hideConsumed == hideConsumed &&
      other.groupByReceipt == groupByReceipt;

  @override
  int get hashCode =>
      Object.hash(viewMode, sortMode, hideConsumed, groupByReceipt);
}

/// Reads and writes [InventoryListViewPreferences] in the app preferences.
class InventoryListViewPreferencesStore {
  /// Creates the store.
  const new();

  static const _defaults = InventoryListViewPreferences();
  static const _viewMode = StringPreference('inventory_list_view_mode');
  static const _sortMode = StringPreference('inventory_list_sort_mode');
  static final _hideConsumed = FlagPreference.intSwitch(
    'inventory_list_hide_consumed',
    whenMissing: _defaults.hideConsumed,
  );
  static final _groupByReceipt = FlagPreference.intSwitch(
    'inventory_list_group_by_receipt',
    whenMissing: _defaults.groupByReceipt,
  );

  /// Reads the stored settings; a missing value keeps its default.
  InventoryListViewPreferences read(AppPreferences preferences) {
    return InventoryListViewPreferences(
      viewMode: _readEnum(
        InventoryListViewMode.values,
        _viewMode.readSync(preferences),
        _defaults.viewMode,
      ),
      sortMode: _readEnum(
        InventoryItemSortMode.values,
        _sortMode.readSync(preferences),
        _defaults.sortMode,
      ),
      hideConsumed: _hideConsumed.isOnSync(preferences),
      groupByReceipt: _groupByReceipt.isOnSync(preferences),
    );
  }

  /// Stores [value].
  Future<void> save(
    AppPreferences preferences,
    InventoryListViewPreferences value,
  ) async {
    await _viewMode.write(preferences, value.viewMode.name);
    await _sortMode.write(preferences, value.sortMode.name);
    await _hideConsumed.set(preferences, on: value.hideConsumed);
    await _groupByReceipt.set(preferences, on: value.groupByReceipt);
  }

  T _readEnum<T extends Enum>(List<T> values, String? stored, T fallback) =>
      stored == null ? fallback : values.byName(stored);
}
