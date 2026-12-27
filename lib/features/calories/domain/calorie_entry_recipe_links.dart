import 'package:yamt/features/calories/domain/calorie_entry.dart';

/// What links an entry or a plan to a recipe and to cooked meals.
extension CalorieEntryRecipeLinksX on CalorieEntry {
  /// Whether a recipe plan takes its values from what was cooked, a meal or
  /// a whole cooking.
  bool get isRecipePlanLinked =>
      bundleSourceTemplateId != null &&
      (bundleSourcePreparedMealId != null || recipeCooking != null);

  /// Whether return prepared meal to inventory.
  bool get canReturnPreparedMealToInventory => takenPortionsByMealId.isNotEmpty;

  /// The portions the entry took from cooked meals, by meal id: from its one
  /// meal, or from each meal its foods come from.
  Map<String, num> get takenPortionsByMealId {
    if (bundleSourcePreparedMealId?.trim() case final mealId?
        when mealId.isNotEmpty) {
      final portions = bundleConsumedPortions ?? 0;
      return portions > 0 ? {mealId: portions} : const {};
    }
    return {
      for (final component in bundleComponents)
        if (component.sourcePreparedMealId case final mealId?
            when (component.sourcePortions ?? 0) > 0)
          mealId: component.sourcePortions!,
    };
  }
}
