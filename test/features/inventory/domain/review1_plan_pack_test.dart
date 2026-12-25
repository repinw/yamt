import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';

// Review 1 of #1062, finding 5: "2 Stück Eier" without a known weight is a
// count of pieces. Another pack of Eier with 60 g per egg gives 2 eggs, not
// 2 g.

void main() {
  test('5: the plan "2 Stück Eier" takes 2 eggs, 2000 of the stock, from '
      'another pack with 60 g per egg', () {
    final at = DateTime(2026, 12, 13, 8);
    // What the eat page saves for pieces nobody weighed: the count, a portion
    // amount of 1 labelled "Stück", and no values.
    final plan = CalorieEntry.create(
      id: 'plan',
      userId: 'user-1',
      name: 'Eier',
      mealType: MealType.breakfast,
      consumedAmount: 2,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 0,
      per100Protein: 0,
      per100Carbs: 0,
      per100Fat: 0,
      sourceInventoryItemId: 'gone',
      sourceInventoryAmountToRestore: 2000,
      loggedAt: at,
      createdAt: at,
      updatedAt: at,
    ).copyWith(portionAmount: 1.0, portionLabel: 'Stück');
    final other = InventoryItem.create(
      id: 'other',
      name: 'Eier',
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 140,
        per100Protein: 12,
        per100Carbs: 1,
        per100Fat: 10,
      ),
      entryDate: DateTime(2026, 12),
      storeName: 'Rewe',
      quantity: 1,
      initialAmount: 10000,
      currentAmount: 10000,
      amountScale: 1000,
      amountUnit: InventoryAmountUnit.piece,
      servingQuantity: 60,
      servingQuantityUnit: 'g',
    );

    expect(inventoryAmountForPlan(plan, other), 2000);
  });

  // Review 3, R2: pieces at scale 1 are whole pieces; a started piece is one.
  CalorieEntry plan(double count) {
    final at = DateTime(2026, 12, 13, 8);
    return CalorieEntry.create(
      id: 'plan',
      userId: 'user-1',
      name: 'Brötchen',
      mealType: MealType.breakfast,
      consumedAmount: count,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 0,
      per100Protein: 0,
      per100Carbs: 0,
      per100Fat: 0,
      sourceInventoryItemId: 'gone',
      loggedAt: at,
      createdAt: at,
      updatedAt: at,
    ).copyWith(portionAmount: 1.0, portionLabel: 'Stück');
  }

  InventoryItem pieces({InventoryAmountUnit? unit}) => InventoryItem.create(
    id: 'other',
    name: 'Brötchen',
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 250,
      per100Protein: 8,
      per100Carbs: 50,
      per100Fat: 2,
    ),
    entryDate: DateTime(2026, 12),
    storeName: 'Rewe',
    quantity: 6,
    initialAmount: 6,
    currentAmount: 6,
    amountUnit: unit,
  );

  test('R2: at scale 1 a plan of 1,2 pieces takes 2 whole pieces', () {
    expect(
      inventoryAmountForPlan(
        plan(1.2),
        pieces(unit: InventoryAmountUnit.piece),
      ),
      2,
    );
  });

  test('R2: at scale 1 a plan of 0,4 pieces takes 1 piece', () {
    expect(
      inventoryAmountForPlan(
        plan(0.4),
        pieces(unit: InventoryAmountUnit.piece),
      ),
      1,
    );
  });

  test('R2: an old stock without a unit counts pieces too', () {
    expect(inventoryAmountForPlan(plan(2), pieces()), 2);
  });
}
