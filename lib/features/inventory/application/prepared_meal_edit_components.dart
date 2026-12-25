import 'package:yamt/features/inventory/application/'
    'prepared_meal_inventory_math.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stock_changes.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rows.dart';

/// The foods of an edited meal, one per input, and the stock they take in
/// [nextItems].
///
/// An input continues the food of [currentMeal] that
/// [PreparedMealRows.componentIndexesFor] pairs it with (its
/// [PreparedMealItemInput.componentIndex] first), and so keeps that food's
/// row; an input with no food left to continue, or marked
/// [PreparedMealItemInput.isNewFood], is a new food.
///
/// A food that [currentMeal] holds and that was made only for a cooking
/// (`InventoryItem.neverStocked`) takes nothing from [nextItems], whatever its
/// new amount, and needs no item there.
List<PreparedMealComponent> buildEditedComponents({
  required List<InventoryItem> nextItems,
  required PreparedMeal currentMeal,
  required List<PreparedMealItemInput> inputs,
  required int totalPortions,
  required num remainingPortions,
}) {
  final existingIndexes = currentMeal.componentIndexesFor(
    [for (final input in inputs) input.itemId],
    pinned: [for (final input in inputs) input.componentIndex],
    added: [for (final input in inputs) input.isNewFood],
  );
  return [
    for (final (position, input) in inputs.indexed)
      _buildEditedComponent(
        nextItems: nextItems,
        existingComponent: switch (existingIndexes[position]) {
          final index? => currentMeal.components[index],
          null => null,
        },
        input: input,
        totalPortions: totalPortions,
        remainingPortions: remainingPortions,
      ),
  ];
}

PreparedMealComponent _buildEditedComponent({
  required List<InventoryItem> nextItems,
  required PreparedMealComponent? existingComponent,
  required PreparedMealItemInput input,
  required int totalPortions,
  required num remainingPortions,
}) {
  if (input.usedAmount < 1) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.invalidInput,
    );
  }

  // All that is known of a food made only for a cooking is its snapshot.
  final madeUp = switch (existingComponent?.sourceItemSnapshot) {
    final snapshot? when snapshot.neverStocked => snapshot,
    _ => null,
  };
  final inventoryItem = madeUp ?? findInventoryItem(nextItems, input.itemId);
  if (madeUp == null) {
    reserveInventoryAmount(
      nextItems: nextItems,
      item: inventoryItem,
      itemId: input.itemId,
      amount: remainingPreparedMealShareAmount(
        usedAmount: input.usedAmount,
        totalPortions: totalPortions,
        remainingPortions: remainingPortions,
      ),
    );
  }

  if (existingComponent != null && input.manualNutrition == null) {
    return _scaleExistingComponent(existingComponent, input.usedAmount);
  }
  if (inventoryItem == null) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.itemUnavailable,
    );
  }
  return _buildNewComponent(sourceItem: inventoryItem, input: input).copyWith(
    pendingRecipeIngredient: existingComponent?.pendingRecipeIngredient,
    addedForMeal: existingComponent != null
        ? existingComponent.addedForMeal
        : (input.addedForMeal ? true : null),
  );
}

PreparedMealComponent _buildNewComponent({
  required InventoryItem sourceItem,
  required PreparedMealItemInput input,
}) {
  final resolvedNutrition = input.manualNutrition ?? sourceItem.nutrition;
  if (!hasCompleteNutrition(resolvedNutrition)) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.missingNutrition,
    );
  }

  final sourceItemSnapshot = input.manualNutrition == null
      ? sourceItem
      : sourceItem.copyWith(nutrition: input.manualNutrition);
  return buildPreparedMealComponent(
    item: sourceItemSnapshot,
    usedAmount: input.usedAmount,
    usedUnit: resolveUsedUnit(sourceItemSnapshot),
    nutrition: resolvedNutrition!,
  );
}

/// Takes [amount] of [item] out of [nextItems].
void reserveInventoryAmount({
  required List<InventoryItem> nextItems,
  required InventoryItem? item,
  required String itemId,
  required int amount,
}) {
  if (amount < 1) {
    return;
  }
  if (item == null || amount > item.availableAmount) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.insufficientAmount,
    );
  }

  final itemIndex = nextItems.indexWhere((entry) => entry.id == itemId);
  final nextItem = item.reducedBy(amount);
  if (itemIndex < 0 || nextItem == null) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.insufficientAmount,
    );
  }
  nextItems[itemIndex] = nextItem;
}

PreparedMealComponent _scaleExistingComponent(
  PreparedMealComponent component,
  int usedAmount,
) {
  if (component.usedAmount < 1) {
    return component.copyWith(usedAmount: usedAmount);
  }
  final multiplier = usedAmount / component.usedAmount;
  return component.copyWith(
    usedAmount: usedAmount,
    totalKcal: component.totalKcal * multiplier,
    totalProtein: component.totalProtein * multiplier,
    totalCarbs: component.totalCarbs * multiplier,
    totalFat: component.totalFat * multiplier,
  );
}
