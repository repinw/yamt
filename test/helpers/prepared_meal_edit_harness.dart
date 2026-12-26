import 'package:yamt/core/utils/serialized_mutation_queue.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_inventory_math.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_service.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';

import 'fake_meal_stock_repository.dart';
import 'fake_prepared_meal_repository.dart';
import 'no_last_cook.dart';
import 'prepared_meal_service_fakes.dart';

final editedAt = DateTime.utc(2026, 10, 10, 19);

const nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 100,
  per100Protein: 5,
  per100Carbs: 20,
  per100Fat: 1,
);

/// A Vorrat item kept in grams with [grams] left.
InventoryItem gramItem(String id, String name, {required int grams}) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: DateTime.utc(2026, 10),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 1000,
    currentAmount: grams,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: nutrition,
  );
}

/// A food of [item] in a meal, filling the row [row] when given.
PreparedMealComponent componentOf(
  InventoryItem item,
  int amount, {
  String? row,
  bool? addedForMeal,
}) {
  return buildPreparedMealComponent(
    item: item,
    usedAmount: amount,
    usedUnit: InventoryAmountUnit.gram,
    nutrition: nutrition,
  ).copyWith(pendingRecipeIngredient: row, addedForMeal: addedForMeal);
}

/// A one-portion meal of [components] with the open rows [open].
PreparedMeal mealOf(
  List<PreparedMealComponent> components, {
  List<String> open = const [],
}) {
  final totals = components.nutritionTotals;
  return PreparedMeal(
    id: 'pan',
    name: 'Pfanne',
    totalPortions: 1,
    remainingPortions: 1,
    totalKcal: totals.totalKcal,
    totalProtein: totals.totalProtein,
    totalCarbs: totals.totalCarbs,
    totalFat: totals.totalFat,
    createdAt: editedAt,
    updatedAt: editedAt,
    components: components,
    pendingRecipeIngredients: open,
  );
}

/// One meal and a Vorrat, changed through the meal service.
class EditWorld {
  new({required PreparedMeal meal, required List<InventoryItem> items})
    : _meals = FakePreparedMealRepository(meals: [meal]),
      _items = StoredInventoryItems(items);

  final FakePreparedMealRepository _meals;
  final StoredInventoryItems _items;

  PreparedMeal get meal => _meals.meals.single;

  int stock(String itemId) =>
      _items.items.firstWhere((item) => item.id == itemId).currentAmount;

  late final service = PreparedMealMutationService(
    queue: SerializedMutationQueue(),
    meals: _meals,
    inventory: _items,
    stock: FakeMealStockRepository(items: _items, meals: _meals),
    actor: null,
    ingredientParser: const TemplateIngredientParser(),
    clock: () => editedAt,
    lastCook: noLastCook(),
  );
}
