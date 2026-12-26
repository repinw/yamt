import 'package:collection/collection.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_edit_components.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_inventory_math.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stock_changes.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rows.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

/// Builds edited prepared meal and reconciled inventory state.
///
/// A food that [inputs] leaves out only loses its place in the meal: its
/// row is open again, and its stock goes back to the Vorrat. The open or
/// ignored [deletedRows] leave the meal. No edit fills an open row: a food
/// keeps the row it fills, an added food fills none, and only the cook fills
/// a row, through "Zeile füllen".
PreparedMealBuildResult buildPreparedMealEditResult({
  required PreparedMeal currentMeal,
  required List<InventoryItem> currentItems,
  required DateTime now,
  required String name,
  required bool imageChanged,
  required String? imageAssetId,
  required int totalPortions,
  required List<PreparedMealItemInput> inputs,
  List<String> deletedRows = const <String>[],
}) {
  final trimmedName = name.trim();
  final consumedPortions = _consumedPortions(currentMeal);
  final rowsMeal = currentMeal.withEditedInputs(
    inputItemIds: [for (final input in inputs) input.itemId],
    pinned: [for (final input in inputs) input.componentIndex],
    added: [for (final input in inputs) input.isNewFood],
    deletedRows: deletedRows,
  );
  if (trimmedName.isEmpty ||
      totalPortions < 1 ||
      totalPortions < consumedPortions ||
      (inputs.isEmpty && rowsMeal.pendingRecipeIngredients.isEmpty)) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.invalidInput,
    );
  }

  final nextRemainingPortions = totalPortions - consumedPortions;
  final nextItems = restoreItemsFromPreparedMeal(
    currentItems: currentItems,
    meal: currentMeal,
  );
  final components = buildEditedComponents(
    nextItems: nextItems,
    currentMeal: currentMeal,
    inputs: inputs,
    totalPortions: totalPortions,
    remainingPortions: nextRemainingPortions,
  );
  final nutritionTotals = components.nutritionTotals;

  return PreparedMealBuildResult(
    nextItems: nextItems,
    preparedMeal: currentMeal.copyWith(
      name: trimmedName,
      imageAssetId: imageChanged
          ? normalizeOptionalImageAssetId(imageAssetId)
          : currentMeal.imageAssetId,
      totalPortions: totalPortions,
      remainingPortions: nextRemainingPortions,
      // A weighing counts grams per portion left; new portions void it.
      potWeighing: totalPortions == currentMeal.totalPortions
          ? currentMeal.potWeighing
          : null,
      totalKcal: nutritionTotals.totalKcal,
      totalProtein: nutritionTotals.totalProtein,
      totalCarbs: nutritionTotals.totalCarbs,
      totalFat: nutritionTotals.totalFat,
      pendingRecipeIngredients: rowsMeal.pendingRecipeIngredients,
      ignoredPendingRecipeIngredients: rowsMeal.ignoredPendingRecipeIngredients,
      updatedAt: now,
      components: components,
    ),
  );
}

/// The meal back as [previous] was before an edit, with the stock its foods
/// took then: the foods of [currentMeal] go back to the Vorrat and those of
/// [previous] are taken again. A food made only for a cooking
/// (`InventoryItem.neverStocked`) neither goes back nor is taken. Portions
/// eaten since stay eaten, the pot stays as it is now, and the foods stay
/// once a portion is gone.
PreparedMealBuildResult buildPreparedMealRestoreResult({
  required PreparedMeal currentMeal,
  required PreparedMeal previous,
  required List<InventoryItem> currentItems,
  required DateTime now,
}) {
  final remainingPortions =
      previous.totalPortions - _consumedPortions(currentMeal);
  if (remainingPortions <= 0) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.invalidInput,
    );
  }
  final restored = previous.copyWith(
    remainingPortions: remainingPortions,
    // The edit does not change the pot; a change since then stays.
    inPot: currentMeal.inPot,
    potTareWeight: currentMeal.potTareWeight,
    updatedAt: now,
  );
  final sameFoods = const ListEquality<PreparedMealComponent>().equals(
    previous.components,
    currentMeal.components,
  );
  if (previous.totalPortions == currentMeal.totalPortions && sameFoods) {
    // Only the name, the picture or the rows changed; the stock stays.
    return PreparedMealBuildResult(
      nextItems: currentItems,
      preparedMeal: restored,
    );
  }
  if (!sameFoods && !currentMeal.allows(PreparedMealAction.editIngredients)) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.invalidInput,
    );
  }

  final nextItems = restoreItemsFromPreparedMeal(
    currentItems: currentItems,
    meal: currentMeal,
  );
  for (final component in previous.components) {
    if (component.sourceItemSnapshot.neverStocked) {
      continue;
    }
    reserveInventoryAmount(
      nextItems: nextItems,
      item: findInventoryItem(nextItems, component.inventoryItemId),
      itemId: component.inventoryItemId,
      amount: remainingPreparedMealShareAmount(
        usedAmount: component.usedAmount,
        totalPortions: previous.totalPortions,
        remainingPortions: remainingPortions,
      ),
    );
  }
  return PreparedMealBuildResult(nextItems: nextItems, preparedMeal: restored);
}

num _consumedPortions(PreparedMeal meal) {
  final consumed = meal.totalPortions - meal.remainingPortions;
  return consumed < 0 ? 0 : consumed;
}
