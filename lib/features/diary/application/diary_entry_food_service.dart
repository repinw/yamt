import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

part 'diary_entry_food_service.g.dart';

/// What the page of a diary entry or plan knows of its food beyond the entry:
/// the Vorrat item it came from, and the portions the user named for it.
typedef DiaryEntryFood = ({
  InventoryItem? item,
  List<ServingSizeSuggestion> ownPortions,
});

/// The diary entry food service.
@riverpod
DiaryEntryFoodService diaryEntryFoodService(Ref ref) {
  return DiaryEntryFoodService(
    items: ref.watch(inventoryItemRepositoryProvider),
    servings: ref.watch(inventoryServingSuggestionServiceProvider),
    now: ref.watch(clockProvider),
  );
}

/// Reads and names portions of the food of a diary entry or plan. A food is
/// told by its Vorrat item, else by the name and brand of the entry.
class DiaryEntryFoodService {
  /// Creates the service.
  const new({
    required this._items,
    required this._servings,
    required this._now,
  });

  final InventoryItemRepository _items;
  final InventoryServingSuggestionService _servings;
  final DateTime Function() _now;

  /// The Vorrat item [entry] came from, or null when it came from none or
  /// the item is gone. A failed read reaches the caller.
  Future<InventoryItem?> readItem(CalorieEntry entry) async {
    final itemId = entry.sourceInventoryItemId?.trim();
    if (itemId == null || itemId.isEmpty) {
      return null;
    }
    return (await _items.readAllForChange())
        .where((item) => item.id == itemId)
        .firstOrNull;
  }

  /// The portions the user named for the food of [entry], whose Vorrat item
  /// is [item]. A failed read reaches the caller.
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required CalorieEntry entry,
    required InventoryItem? item,
  }) {
    return _servings.readOwnPortions(
      foodFingerprint: _fingerprint(entry, item),
    );
  }

  /// Saves the portion [label] of [amount] for the food of [entry], whose
  /// Vorrat item is [item]. A failure reaches the caller.
  Future<void> savePortion({
    required CalorieEntry entry,
    required InventoryItem? item,
    required String label,
    required double amount,
  }) {
    return _servings.saveOwnPortion(
      foodFingerprint: _fingerprint(entry, item),
      globalFoodItemId: item?.globalFoodItemId,
      amount: amount,
      unit: entry.consumedUnit,
      label: label,
      savedAt: _now(),
    );
  }

  /// Deletes the portion [label] of the food of [entry], whose Vorrat item
  /// is [item]. A failure reaches the caller.
  Future<void> deletePortion({
    required CalorieEntry entry,
    required InventoryItem? item,
    required String label,
  }) {
    return _servings.deleteOwnPortion(
      foodFingerprint: _fingerprint(entry, item),
      label: label,
    );
  }

  String _fingerprint(CalorieEntry entry, InventoryItem? item) =>
      item?.resolvedFoodFingerprint ??
      computeFoodFingerprint(name: entry.name, brand: entry.brand);
}
