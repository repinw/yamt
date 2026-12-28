import 'dart:async';
import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/inventory/application/pending_ingredient_stock.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_service.dart';
import 'package:yamt/features/inventory/application/prepared_meal_reminder_plan_service.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';

export 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart'
    show
        PreparedMealCreationFailureReason,
        PreparedMealCreationResult,
        PreparedMealItemInput;

part 'prepared_meals_controller.g.dart';

const _preparedMealsControllerLogName = 'PreparedMealsController';

/// Writes the Vorrat meals. The list itself is [PreparedMeals].
@riverpod
class PreparedMealsController extends _$PreparedMealsController {
  @override
  void build() {
    // Kept so the list outlives a single write.
    ref.listen(preparedMealsProvider, (_, _) {});
  }

  /// Creates a meal from explicit Vorrat selections.
  Future<PreparedMealCreationResult> createPreparedMeal({
    required String name,
    required int totalPortions,
    required List<PreparedMealItemInput> items,
    String? imageAssetId,
    bool startInPot = false,
  }) => _keptAlive(
    (service) => service.createPreparedMeal(
      name: name,
      totalPortions: totalPortions,
      items: items,
      imageAssetId: imageAssetId,
      startInPot: startInPot,
    ),
    failed: const PreparedMealCreationResult.failure(
      PreparedMealCreationFailureReason.mealSaveFailed,
    ),
  );

  /// Changes a meal's name, image, portions or ingredients. A food that
  /// [items] leaves out opens its row again; [deletedRows] leave the meal.
  Future<bool> updatePreparedMealDetails({
    required String mealId,
    required String name,
    bool imageChanged = false,
    String? imageAssetId,
    int? totalPortions,
    List<PreparedMealItemInput>? items,
    List<String> deletedRows = const <String>[],
  }) => _rowsChanged(
    (service, onSaved) => service.updatePreparedMealDetails(
      mealId: mealId,
      name: name,
      imageChanged: imageChanged,
      imageAssetId: imageAssetId,
      totalPortions: totalPortions,
      items: items,
      deletedRows: deletedRows,
      onSaved: onSaved,
    ),
  );

  /// Puts the meal back as [previous] was before an edit.
  Future<bool> restorePreparedMeal(PreparedMeal previous) => _rowsChanged(
    (service, onSaved) =>
        service.restorePreparedMeal(previous, onSaved: onSaved),
  );

  /// Fills the open row [ingredient] with the Vorrat items [inventoryItemIds].
  Future<bool> fillPreparedMealPendingIngredient({
    required String mealId,
    required String ingredient,
    required List<String> inventoryItemIds,
  }) => _rowsChanged(
    (service, onSaved) => service.fillPreparedMealPendingIngredient(
      mealId: mealId,
      ingredient: ingredient,
      inventoryItemIds: inventoryItemIds,
      onSaved: onSaved,
    ),
  );

  /// The items of [inventoryItems] that can fill the open row [ingredient]
  /// with the row's own amount: the best one and all of them.
  PendingIngredientStock pendingIngredientStock({
    required String ingredient,
    required List<InventoryItem> inventoryItems,
    required String localeCode,
  }) {
    return findPendingIngredientStock(
      ingredient: ingredient,
      inventoryItems: inventoryItems,
      ingredientParser: ref.read(templateIngredientParserProvider),
      localeCode: localeCode,
    );
  }

  /// Fills the open row [ingredient] with [usedAmount] of the item [itemId].
  Future<bool> fillPreparedMealPendingIngredientWithItem({
    required String mealId,
    required String ingredient,
    required String itemId,
    required int usedAmount,
  }) => _rowsChanged(
    (service, onSaved) => service.fillPreparedMealPendingIngredientWithItem(
      mealId: mealId,
      ingredient: ingredient,
      itemId: itemId,
      usedAmount: usedAmount,
      onSaved: onSaved,
    ),
  );

  /// Marks the open row [ingredient] as left out on purpose.
  Future<bool> ignorePreparedMealPendingIngredient({
    required String mealId,
    required String ingredient,
  }) => _rowsChanged(
    (service, onSaved) => service.ignorePreparedMealPendingIngredient(
      mealId: mealId,
      ingredient: ingredient,
      onSaved: onSaved,
    ),
  );

  /// Opens the ignored row [ingredient] again.
  Future<bool> unignorePreparedMealPendingIngredient({
    required String mealId,
    required String ingredient,
  }) => _rowsChanged(
    (service, onSaved) => service.unignorePreparedMealPendingIngredient(
      mealId: mealId,
      ingredient: ingredient,
      onSaved: onSaved,
    ),
  );

  /// Takes [component] out of the meal [mealId]: its row opens again and its
  /// stock goes back to the Vorrat.
  Future<bool> unassignPreparedMealComponent({
    required String mealId,
    required PreparedMealComponent component,
  }) => _rowsChanged(
    (service, onSaved) => service.unassignPreparedMealComponent(
      mealId: mealId,
      component: component,
      onSaved: onSaved,
    ),
  );

  /// Throws away [discardedPortions] of a meal.
  Future<bool> throwAwayPreparedMeal({
    required String mealId,
    required num discardedPortions,
  }) => _keptAlive(
    (service) => service.throwAwayPreparedMeal(
      mealId: mealId,
      discardedPortions: discardedPortions,
    ),
    failed: false,
  );

  /// Gives the remaining ingredients of a meal back to the Vorrat.
  Future<bool> unbundlePreparedMeal(String mealId) => _keptAlive(
    (service) => service.unbundlePreparedMeal(mealId),
    failed: false,
  );

  /// Stores that [netWeight] grams of the cooked [meal] are left, with the
  /// portions [meal] has. Returns whether it worked.
  Future<bool> changePreparedMealWeight({
    required PreparedMeal meal,
    required int netWeight,
  }) => _keptAlive((service) async {
    await service.changeWeight(meal: meal, netWeight: netWeight);
    return true;
  }, failed: false);

  /// Divides the meal [mealId] into [portions] portions, all of them left.
  /// Returns whether it was saved.
  Future<bool> splitPreparedMeal({
    required String mealId,
    required int portions,
  }) => _keptAlive((service) async {
    await service.splitPreparedMeal(mealId: mealId, portions: portions);
    return true;
  }, failed: false);

  /// Puts the [row] of the meal [mealId] on the shopping list; it stays too.
  Future<bool> putPendingIngredientOnShoppingList(
    String mealId,
    String row,
  ) async {
    final link = ref.keepAlive();
    final shopping = ref.listen(shoppingListNamesServiceProvider, (_, _) {});
    try {
      final meal = ref
          .read(preparedMealsProvider)
          .value
          ?.firstWhereOrNull((meal) => meal.id == mealId);
      final icon = shownRecipeLineIcon(row, null, ref.read(itemIconsProvider));
      await shopping.read().addMissing(
        [row],
        source: '$mealId/$row',
        recipe: meal?.name,
        icons: {row: ?icon},
      );
      return true;
    } on Object catch (error, stackTrace) {
      log('Row stayed off the list.', error: error, stackTrace: stackTrace);
      return false;
    } finally {
      shopping.close();
      link.close();
    }
  }

  /// Runs [mutation], which changes the rows of a meal, and then brings the
  /// meal's plans in step with them
  /// ([PreparedMealReminderPlanService.refresh]).
  Future<bool> _rowsChanged(
    Future<bool> Function(
      PreparedMealMutationService service,
      PreparedMealSaved onSaved,
    )
    mutation,
  ) => _keptAlive((service) async {
    // Subscribed before the save, so a rebuild during it cannot drop the ref.
    final reminders = ref.listen(
      preparedMealReminderPlanServiceProvider,
      (_, _) {},
    );
    try {
      // Started by the save, awaited outside the queue of the mutations.
      var refreshed = Future<void>.value();
      final saved = await mutation(service, (previous, meal) {
        refreshed = reminders.read().refresh(meal, previous: previous);
      });
      await refreshed;
      return saved;
    } finally {
      reminders.close();
    }
  }, failed: false);

  /// Runs [mutation] on the meal service and keeps this controller and the
  /// service alive until it completes. A thrown error is logged and ends as
  /// [failed].
  Future<T> _keptAlive<T>(
    Future<T> Function(PreparedMealMutationService service) mutation, {
    required T failed,
  }) async {
    final keepAliveLink = ref.keepAlive();
    final service = ref.listen(preparedMealMutationServiceProvider, (_, _) {});
    try {
      return await mutation(service.read());
    } on Object catch (error, stackTrace) {
      log(
        'Prepared meal change failed.',
        name: _preparedMealsControllerLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return failed;
    } finally {
      service.close();
      keepAliveLink.close();
    }
  }
}
