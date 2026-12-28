import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

/// Told a meal that a save changed: as it was before and as it was saved.
typedef PreparedMealSaved = void Function(
  PreparedMeal previous,
  PreparedMeal meal,
);

/// Defines prepared meal creation failure reason.
enum PreparedMealCreationFailureReason {
  /// Documented member.
  invalidInput,

  /// Documented member.
  itemUnavailable,

  /// Documented member.
  insufficientAmount,

  /// Documented member.
  missingNutrition,

  /// Documented member.
  mealSaveFailed,
}

/// Defines prepared meal creation result.
class PreparedMealCreationResult {
  const new _({
    required this.isSuccess,
    this.preparedMealId,
    this.failureReason,
  });

  /// Creates a [PreparedMealCreationResult] for success.
  const new success(String preparedMealId)
    : this._(isSuccess: true, preparedMealId: preparedMealId);

  /// Creates a [PreparedMealCreationResult] for failure.
  const new failure(PreparedMealCreationFailureReason reason)
    : this._(isSuccess: false, failureReason: reason);

  /// Whether success.
  final bool isSuccess;

  /// The prepared meal id.
  final String? preparedMealId;

  /// The failure reason.
  final PreparedMealCreationFailureReason? failureReason;
}

/// Defines prepared meal item input.
class PreparedMealItemInput {
  /// The prepared meal item input.
  const new({
    required this.itemId,
    required this.usedAmount,
    this.manualNutrition,
    this.addedForMeal = false,
    this.componentIndex,
    this.isNewFood = false,
  });

  /// The item id.
  final String itemId;

  /// The used amount.
  final int usedAmount;

  /// The manual nutrition.
  final GlobalFoodNutrition? manualNutrition;

  /// Whether the item was added to the Vorrat only for this meal, such as a
  /// food found by search while combining.
  final bool addedForMeal;

  /// Index in the edited meal's foods of the food this input continues, when
  /// the caller knows it. Without it, the input continues the first food of
  /// its item that no earlier input took.
  final int? componentIndex;

  /// Whether the input is a food that joins the meal, never the continuation
  /// of one of its foods, even when the meal holds a food of the same item
  /// that no input continues.
  final bool isNewFood;
}

/// Carries built inventory and meal changes before persistence.
class PreparedMealBuildResult {
  /// Creates a prepared meal build result.
  const new({required this.nextItems, required this.preparedMeal});

  /// Updated inventory items after consumption.
  final List<InventoryItem> nextItems;

  /// Prepared meal snapshot ready to save.
  final PreparedMeal preparedMeal;
}

/// Signals validation failure while building a prepared meal draft.
class PreparedMealBuildException implements Exception {
  /// Creates a build exception.
  const new(this.reason);

  /// The reason the build failed.
  final PreparedMealCreationFailureReason reason;
}

/// Carries pending-ingredient fill changes before persistence.
class PreparedMealPendingIngredientFillResult {
  /// Creates a pending ingredient fill result.
  const new({
    required this.nextItems,
    required this.components,
    this.remainingIngredient,
  });

  /// Updated inventory items after consumption.
  final List<InventoryItem> nextItems;

  /// Components added to the prepared meal.
  final List<PreparedMealComponent> components;

  /// Remaining ingredient label when only part could be filled.
  final String? remainingIngredient;
}

/// Sums macro totals from prepared meal components.
extension PreparedMealComponentNutritionTotals
    on Iterable<PreparedMealComponent> {
  /// Combined nutrition totals across all components.
  ({double totalCarbs, double totalFat, double totalKcal, double totalProtein})
  get nutritionTotals {
    return fold(
      (totalCarbs: 0.0, totalFat: 0.0, totalKcal: 0.0, totalProtein: 0.0),
      (totals, component) => (
        totalCarbs: totals.totalCarbs + component.totalCarbs,
        totalFat: totals.totalFat + component.totalFat,
        totalKcal: totals.totalKcal + component.totalKcal,
        totalProtein: totals.totalProtein + component.totalProtein,
      ),
    );
  }
}

/// Gives a meal new components together with the totals they add up to.
extension PreparedMealComponentsChange on PreparedMeal {
  /// This meal with [components] and their nutrition totals, changed at
  /// [updatedAt]. The totals are summed from the components, never patched,
  /// so taking a food out again gives the same totals as before it came in.
  /// A weight that is only the sum of the ingredients
  /// ([PreparedMealRules.hasIngredientsSumWeight]) follows them.
  PreparedMeal withComponents(
    List<PreparedMealComponent> components,
    DateTime updatedAt,
  ) {
    final totals = components.nutritionTotals;
    final changed = copyWith(
      components: components,
      totalKcal: totals.totalKcal,
      totalProtein: totals.totalProtein,
      totalCarbs: totals.totalCarbs,
      totalFat: totals.totalFat,
      updatedAt: updatedAt,
    );
    // Asked of this meal, whose foods are still the old ones.
    return hasIngredientsSumWeight
        ? changed.copyWith(finalNetWeight: changed.ingredientsGrams)
        : changed;
  }
}
