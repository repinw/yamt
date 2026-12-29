import 'package:collection/collection.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_plan_need.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';

/// [needs] grouped by day and meal ([compareShoppingPlannedMeals]),
/// without the foods that [listed] already holds. Within a group the needs
/// keep their order.
List<ShoppingPlanNeedGroup> groupShoppingPlanNeeds(
  List<ShoppingPlanNeed> needs,
  Set<String> listed,
) {
  final open = needs.where(
    (need) => !isSourceItemInActiveShoppingList(
      item: (
        name: need.name,
        brand: need.brand,
        initialQuantity: 1,
        unitPrice: 0,
      ),
      activeItemKeys: listed,
    ),
  );
  final byMeal = groupBy(
    open,
    (need) => (day: dateOnly(need.day), mealType: need.mealType),
  );
  final keys = byMeal.keys.sorted(compareShoppingPlannedMeals);
  return [
    for (final key in keys)
      (
        day: key.day,
        mealType: key.mealType,
        needs: List.unmodifiable(byMeal[key]!),
      ),
  ];
}
