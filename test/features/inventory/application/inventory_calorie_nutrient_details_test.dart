import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/inventory/application/inventory_calorie_nutrient_details.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import '../../../support/prepared_meal_test_data.dart';

void main() {
  test('maps label nutrients beyond the macros', () {
    final details = calorieNutrientDetailsFrom(
      const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 68,
        per100SaturatedFat: 0.1,
        per100Sugar: 4.1,
        per100Salt: 0.1,
      ),
    );

    expect(details?.per100SaturatedFat, 0.1);
    expect(details?.per100Sugar, 4.1);
    expect(details?.per100Salt, 0.1);
    expect(details?.per100Fiber, isNull);
  });

  group('calorieNutrientDetailsOfMeal', () {
    final rice = labeledIngredientTestData(
      labeledFoodTestData(
        id: 'rice',
        name: 'Reis',
        grams: 1000,
        label: riceLabelTestData,
      ),
      200,
    );
    final sauce = labeledIngredientTestData(
      labeledFoodTestData(
        id: 'sauce',
        name: 'Tomatensauce',
        grams: 500,
        label: sauceLabelTestData,
      ),
      300,
    );

    test('takes the meal totals as values and the incomplete as minimums', () {
      final meal = EatMealNutrition.ofPreparedMeal(
        labeledMealTestData(ingredients: [rice, sauce]),
        1,
      );

      final details = calorieNutrientDetailsOfMeal(meal)!;

      expect(details.per100SaturatedFat, 1);
      expect(details.per100Sugar, 2);
      expect(details.per100Fiber, 4);
      expect(details.per100Salt, 0.5);
      expect(details.per100PolyunsaturatedFat, isNull);
      expect(details.atLeast, {
        Nutrient.saturatedFat,
        Nutrient.sugar,
        Nutrient.fiber,
        Nutrient.salt,
      });
    });

    test('has no minimum when every food lists the values', () {
      final meal = EatMealNutrition.ofPreparedMeal(
        labeledMealTestData(ingredients: [rice]),
        1,
      );

      expect(calorieNutrientDetailsOfMeal(meal)!.atLeast, isEmpty);
    });

    test('is null for a meal that lists no such value', () {
      final meal = EatMealNutrition.ofPreparedMeal(
        labeledMealTestData(ingredients: [sauce]),
        1,
      );

      expect(calorieNutrientDetailsOfMeal(meal), isNull);
    });
  });

  test('returns null without extra nutrients', () {
    expect(calorieNutrientDetailsFrom(null), isNull);
    expect(
      calorieNutrientDetailsFrom(
        const GlobalFoodNutrition(
          qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
          per100Kcal: 68,
          per100Protein: 12,
        ),
      ),
      isNull,
    );
  });
}
