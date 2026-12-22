import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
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
///
/// While the Vorrat of the same household is read again, a meal it had stays
/// the data, so its page keeps its content until the new list says whether the
/// meal is still there. A meal of the household shown before is never kept: it
/// would look gone in the new list.
@riverpod
class LivePreparedMeal extends _$LivePreparedMeal {
  /// The household of the last list that was read to its end.
  String? _listHouseholdId;

  @override
  AsyncValue<PreparedMeal?> build(String mealId) {
    final meals = ref.watch(preparedMealsProvider);
    // The value, so the household stays named while the profile loads again.
    final householdId = ref.watch(
      userProfileProvider.select((profile) => profile.value?.householdId),
    );
    if (!meals.isLoading) {
      _listHouseholdId = householdId;
    }
    PreparedMeal? find(List<PreparedMeal> list) =>
        list.firstWhereOrNull((meal) => meal.id == mealId);
    // Not through whenData, which drops the value of a loading list.
    final known = meals.hasError || householdId != _listHouseholdId
        ? null
        : find(meals.value ?? const []);
    return known == null ? meals.whenData(find) : AsyncData(known);
  }
}
