import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meals_controller.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_prepared_meal_edit_coordinator.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'prepared_meal_actions.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_eat_flow.dart';

/// Opens the detail page of a Vorrat meal: eat portions, fill, ignore or
/// open its rows, take foods out again, edit it, and the other meal actions.
abstract final class PreparedMealDetailFlow {
  const new _();

  /// Opens the detail page of [meal]. Without [offersRecipePhoto] it does not
  /// ask for a photo of the recipe.
  static Future<void> open({
    required BuildContext context,
    required WidgetRef ref,
    required PreparedMeal meal,
    bool offersRecipePhoto = true,
  }) async {
    await PreparedMealEatFlow.eat(
      context: context,
      meal: meal,
      actions: actions(context, ref, offersRecipePhoto: offersRecipePhoto),
    );
  }

  /// The meal actions of the detail page, backed by the Vorrat controllers.
  static PreparedMealActions actions(
    BuildContext context,
    WidgetRef ref, {
    bool offersRecipePhoto = true,
  }) {
    const coordinator = InventoryPreparedMealEditCoordinator();
    final meals = ref.read(preparedMealsControllerProvider.notifier);
    return PreparedMealActions(
      offersRecipePhoto: offersRecipePhoto,
      throwAway: (mealId, portions) => meals.throwAwayPreparedMeal(
        mealId: mealId,
        discardedPortions: portions,
      ),
      fillPendingIngredient: (mealId, ingredient, itemIds) =>
          meals.fillPreparedMealPendingIngredient(
            mealId: mealId,
            ingredient: ingredient,
            inventoryItemIds: itemIds,
          ),
      fillPendingIngredientWithItem: (mealId, ingredient, itemId, amount) =>
          meals.fillPreparedMealPendingIngredientWithItem(
            mealId: mealId,
            ingredient: ingredient,
            itemId: itemId,
            usedAmount: amount,
          ),
      ignorePendingIngredient: (mealId, ingredient) =>
          meals.ignorePreparedMealPendingIngredient(
            mealId: mealId,
            ingredient: ingredient,
          ),
      unignorePendingIngredient: (mealId, ingredient) =>
          meals.unignorePreparedMealPendingIngredient(
            mealId: mealId,
            ingredient: ingredient,
          ),
      unassign: (mealId, component) => meals.unassignPreparedMealComponent(
        mealId: mealId,
        component: component,
      ),
      unbundle: meals.unbundlePreparedMeal,
      changeWeight: (meal, netWeight) =>
          meals.changePreparedMealWeight(meal: meal, netWeight: netWeight),
      edit: (mealId, result, messenger) => coordinator.updatePreparedMeal(
        context: context,
        ref: ref,
        mealId: mealId,
        result: result,
        messenger: messenger,
      ),
      saveTemplate: (meal, messenger) => coordinator.saveTemplate(
        context: context,
        ref: ref,
        meal: meal,
        messenger: messenger,
      ),
    );
  }
}
