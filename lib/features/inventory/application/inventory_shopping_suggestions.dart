import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/inventory_plan_demand_provider.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_shopping.dart';
import 'package:yamt/features/inventory/domain/inventory_replenishment.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/application/shopping_plan_needs.dart';
import 'package:yamt/features/shoppinglist/application/shopping_suggestions.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_plan_need.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

part 'inventory_shopping_suggestions.g.dart';

/// Adapts inventory facts to the shopping feature's public suggestion model.
@riverpod
AsyncValue<List<ShoppingSuggestion>> inventoryShoppingSuggestions(Ref ref) =>
    ref
        .watch(inventoryItemsProvider)
        .whenData(
          (items) => inventoryReplenishment(items, DateTime.now())
              .map(
                (item) => ShoppingSuggestion(
                  name: item.name,
                  brand: item.brand,
                  isLowStock: item.isLowStock,
                  isOutOfStock: item.isOutOfStock,
                  stock: shoppingStockLinkOf(item.stockedLast),
                ),
              )
              .toList(growable: false),
        );

/// The current image of each Vorrat item by its id, for the tiles of the
/// shopping list. Used-up items count. The last images stay while the stock
/// reloads or fails; the suggestions show that failure.
@riverpod
Map<String, String> inventoryShoppingImages(Ref ref) => {
  for (final item in [...?ref.watch(inventoryItemsProvider).value])
    item.id: ?shoppingStockLinkOf(item).imageUrl,
};

/// The stock suggestions with what the plans need in front
/// ([shoppingSuggestionsWithPlan]). It loads until both have loaded once, so
/// that nothing missing reads as nothing running out. A failure of the plans
/// fails the whole list, so one retry loads both again.
@riverpod
AsyncValue<List<ShoppingSuggestion>> inventoryShoppingSuggestionsWithPlan(
  Ref ref,
) {
  final stock = ref.watch(inventoryShoppingSuggestionsProvider);
  final plans = ref.watch(inventoryShoppingPlanNeedGroupsProvider);
  if (plans case AsyncError(:final error, :final stackTrace)
      when !plans.isLoading) {
    return AsyncError(error, stackTrace);
  }
  final needs = plans.value;
  if (needs == null) return const AsyncLoading();
  return stock.whenData(
    (suggestions) => shoppingSuggestionsWithPlan(needs, suggestions),
  );
}

/// What to buy for the open plans the Vorrat cannot cover, grouped by day
/// and meal, without the foods already on the shopping list.
// ponytail: plans of found foods are left out like in the demand; add them
// when the demand counts them. Short cooked meal plans need cooking, not
// shopping, so they stay out; recipe plans list their missing ingredients.
@riverpod
Future<List<ShoppingPlanNeedGroup>> inventoryShoppingPlanNeedGroups(
  Ref ref,
) async {
  final listed = ref.watch(activeShoppingListItemKeysProvider);
  final plans = await ref.watch(openPlansProvider.future);
  final demand = await ref.watch(openPlanDemandProvider.future);
  final items = await ref.watch(inventoryItemsProvider.future);
  return groupShoppingPlanNeeds(
    inventoryShoppingPlanNeeds(plans, demand, items),
    listed,
  );
}

/// The missing ingredients of the saved recipe [plan] that the shopping list
/// does not hold yet, to offer them after planning.
Future<List<ShoppingPlanNeed>> missingPlanIngredients(
  Ref ref,
  CalorieEntry plan,
) async {
  final demand = ref.listen(openPlanDemandProvider.future, (_, _) {});
  final items = ref.listen(inventoryItemsProvider.future, (_, _) {});
  try {
    return groupShoppingPlanNeeds(
      inventoryShoppingPlanNeeds(
        [plan],
        await demand.read(),
        await items.read(),
      ),
      await ref.read(shoppingListNamesServiceProvider).listedKeys(),
    ).expand((group) => group.needs).toList(growable: false);
  } finally {
    demand.close();
    items.close();
  }
}
