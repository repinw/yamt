import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'inventory_quick_eat_data_providers.g.dart';

/// Inventory data exposed to application-level quick-eat adapters.
@immutable
class InventoryQuickEatInventoryData {
  /// Creates quick-eat inventory data.
  const new({required this.items, required this.meals});

  /// All inventory items available to the caller.
  final List<InventoryItem> items;

  /// All prepared meals available to the caller.
  final List<PreparedMeal> meals;
}

/// Loads live inventory data for quick-eat pickers.
@riverpod
Future<InventoryQuickEatInventoryData> inventoryQuickEatInventory(
  Ref ref,
) async {
  final items = await ref.watch(inventoryItemsProvider.future);
  final meals = await ref.watch(preparedMealsProvider.future);
  return InventoryQuickEatInventoryData(items: items, meals: meals);
}

/// The Vorrat meal [mealId] as it is stored now, or `null` while the Vorrat
/// has no meal with that id. Every meal page reads its meal here.
@riverpod
AsyncValue<PreparedMeal?> livePreparedMeal(Ref ref, String mealId) {
  return ref
      .watch(preparedMealsProvider)
      .whenData((meals) => meals.firstWhereOrNull((meal) => meal.id == mealId));
}
