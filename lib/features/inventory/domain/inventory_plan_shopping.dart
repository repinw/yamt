import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_demand.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_plan_need.dart';

/// The link of [item] for the shopping list: its id and its image, null when
/// the image is blank.
ShoppingStockLink shoppingStockLinkOf(InventoryItem item) {
  final image = item.imageUrl?.trim();
  return (
    itemId: item.id,
    imageUrl: image == null || image.isEmpty ? null : image,
  );
}

/// What to buy for [plans]: one need for each plan the [demand] finds short,
/// with the part of its amount that no stock covers, in plan order. A recipe
/// plan needs each missing ingredient instead, also those without a Vorrat
/// item. A short plan of a cooked meal
/// needs cooking, not shopping, so it is left out.
// shortcut: an ingredient counted in whole packs, or in pieces without a
// serving size, has no grams and is left out; show packs when users miss it.
List<ShoppingPlanNeed> inventoryShoppingPlanNeeds(
  List<CalorieEntry> plans,
  InventoryPlanDemand demand,
  List<InventoryItem> items,
) {
  final itemsById = {for (final item in items) item.id: item};
  return [
    for (final plan in plans)
      if (plan.bundleSourceTemplateId != null) ...[
        ..._ingredientNeeds(
          plan,
          demand.missingIngredientsByPlanId[plan.id] ?? const {},
          itemsById,
        ),
        for (final ingredient
            in demand.unstockedIngredientsByPlanId[plan.id] ??
                const <PlanUnstockedIngredient>[])
          ShoppingPlanNeed(
            name: ingredient.name,
            day: plan.loggedAt,
            mealType: plan.mealOrNone,
            amount: ingredient.amount,
            inMilliliters: ingredient.inMilliliters,
            isPartial: false,
            recipe: plan.name,
          ),
      ] else if (plan.bundleSourcePreparedMealId == null)
        if (demand.missingShareByPlanId[plan.id] case final share?)
          ShoppingPlanNeed(
            name: plan.name,
            brand: plan.brand,
            stock: _stockOf(plan, itemsById),
            day: plan.loggedAt,
            mealType: plan.mealOrNone,
            amount: plan.consumedAmount * share,
            inMilliliters: plan.consumedUnit == ConsumedUnit.milliliters,
            isPartial: share < 1,
          ),
  ];
}

/// The missing ingredients of the recipe [plan], [missingByItemId] in each
/// item's stored unit.
Iterable<ShoppingPlanNeed> _ingredientNeeds(
  CalorieEntry plan,
  Map<String, int> missingByItemId,
  Map<String, InventoryItem> itemsById,
) sync* {
  for (final MapEntry(key: itemId, value: missing) in missingByItemId.entries) {
    final item = itemsById[itemId];
    final stock = item == null
        ? null
        : inventoryStockInConsumedUnit(item, missing);
    if (stock != null) {
      yield ShoppingPlanNeed(
        name: item!.name,
        brand: item.brand,
        stock: shoppingStockLinkOf(item),
        day: plan.loggedAt,
        mealType: plan.mealOrNone,
        amount: stock.amount,
        inMilliliters: stock.unit == ConsumedUnit.milliliters,
        isPartial: true,
        recipe: plan.name,
      );
    }
  }
}

/// The link of the Vorrat item that the plan [plan] was made from, if that
/// item is still in the Vorrat.
ShoppingStockLink? _stockOf(
  CalorieEntry plan,
  Map<String, InventoryItem> itemsById,
) {
  final item = itemsById[plan.sourceInventoryItemId];
  return item == null ? null : shoppingStockLinkOf(item);
}
