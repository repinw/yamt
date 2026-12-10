import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_hub_result.dart';

/// Nutrients of the meal that the hub builds: [picks], with the hub item's
/// amount from [hub] when [includesHub]. An empty hub amount counts as
/// unknown, so energy and the macros show "–" and the other totals a minimum.
EatMealNutrition eatHubMealNutrition({
  required InventoryItemEatSheetState hub,
  required List<InventoryCombinePick> picks,
  required bool includesHub,
}) {
  final nutrition = hub.nutrition;
  return EatMealNutrition.combine([
    if (includesHub)
      (
        eaten: nutrition?.eaten ?? const NutritionFacts(),
        amount: nutrition?.amount ?? 0,
        unit: hub.nutritionConsumedUnit,
      ),
    for (final pick in picks) ?eatMealFoodOfRequest(pick.item, pick.request),
  ]);
}
