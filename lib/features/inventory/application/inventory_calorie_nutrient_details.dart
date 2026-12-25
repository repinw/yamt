import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

/// Label nutrients of [nutrition] beyond the macros, or `null` when it has
/// none of them.
CalorieNutrientDetails? calorieNutrientDetailsFrom(
  GlobalFoodNutrition? nutrition,
) {
  if (nutrition == null) {
    return null;
  }
  final details = CalorieNutrientDetails(
    per100SaturatedFat: nutrition.per100SaturatedFat,
    per100PolyunsaturatedFat: nutrition.per100PolyunsaturatedFat,
    per100Sugar: nutrition.per100Sugar,
    per100Fiber: nutrition.per100Fiber,
    per100Salt: nutrition.per100Salt,
  );
  return details.hasAnyValue ? details : null;
}

/// Label nutrients of [meal] beyond the macros for the one diary entry of the
/// whole amount, or `null` when it has none of them.
///
/// That entry counts as 100 g of itself, so each value per 100 is the meal's
/// total, and a minimum stays one as the meal's table shows it.
CalorieNutrientDetails? calorieNutrientDetailsOfMeal(EatMealNutrition meal) {
  final total = meal.total;
  final details = CalorieNutrientDetails(
    per100SaturatedFat: total.saturatedFat,
    per100PolyunsaturatedFat: total.polyunsaturatedFat,
    per100Sugar: total.sugar,
    per100Fiber: total.fiber,
    per100Salt: total.salt,
    atLeast: meal.incomplete,
  );
  return details.hasAnyValue ? details : null;
}
