import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/inventory/application/inventory_calorie_nutrient_details.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart'
    show InventoryAmountUnit, InventoryAmountUnitCode;
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

/// [plan] of a cooked meal with [portions] of [meal] as it is now instead,
/// kept on its id, user, day and meal. A recipe plan stays one: it keeps its
/// recipe and name and lists no foods. Null when the meal has no portions to
/// share.
CalorieEntry? preparedMealPlanWithPortions(
  CalorieEntry plan,
  PreparedMeal meal,
  num portions, {
  required DateTime Function() now,
}) {
  final recipe = plan.bundleSourceTemplateId != null;
  return buildConsumedPreparedMealCalorieEntry(
    meal: meal,
    consumedPortions: portions,
    mealType: plan.mealType,
    now: now,
    nextEntryId: () => plan.id,
  )?.copyWith(
    userId: plan.userId,
    withoutMeal: plan.isWithoutMeal,
    name: recipe ? plan.name : null,
    bundleSourceTemplateId: plan.bundleSourceTemplateId,
    bundleSourceVersionId: plan.bundleSourceVersionId,
    bundleComponents: recipe ? const [] : null,
    loggedAt: plan.loggedAt,
    createdAt: plan.createdAt,
  );
}

/// The diary entry for eating [consumedPortions] of [meal], scaled from the
/// whole meal, or null when the meal has no portions to share.
///
/// The entry carries every value the meal's eat page shows for those
/// portions, minimums included.
///
/// A meal with open rows has no known nutrition, so it can only be planned
/// as a reminder: the entry then has no values and is marked
/// [CalorieEntry.nutritionPending]. [estimated] marks the values as a guess,
/// "≈", as for a meal cooked with a line "nicht gewogen".
CalorieEntry? buildConsumedPreparedMealCalorieEntry({
  required PreparedMeal meal,
  required num consumedPortions,
  required MealType mealType,
  required DateTime Function() now,
  required String Function() nextEntryId,
  DateTime? loggedDay,
  bool estimated = false,
}) {
  if (meal.totalPortions < 1 || consumedPortions <= 0) {
    return null;
  }

  final currentTime = now();
  final loggedAt = _resolveLoggedAt(now: currentTime, loggedDay: loggedDay);
  final portionRatio = consumedPortions / meal.totalPortions;
  final pending = meal.hasPendingRecipeIngredients;
  final share = pending ? 0.0 : portionRatio;
  return CalorieEntry.bundle(
    id: nextEntryId(),
    userId: '',
    name: meal.name,
    imageUrl:
        meal.imageUrl ??
        meal.components
            .map((component) => component.imageUrl)
            .nonNulls
            .firstOrNull,
    imageAssetId: meal.imageAssetId,
    mealType: mealType,
    totalKcal: meal.totalKcal * share,
    totalProtein: meal.totalProtein * share,
    totalCarbs: meal.totalCarbs * share,
    totalFat: meal.totalFat * share,
    bundleSourcePreparedMealId: meal.id,
    bundleConsumedPortions: consumedPortions,
    bundleTotalPortions: meal.totalPortions,
    bundleComponents: _buildBundleComponents(
      meal: meal,
      portionRatio: portionRatio,
    ),
    loggedAt: loggedAt,
    createdAt: currentTime,
    updatedAt: currentTime,
  ).copyWith(
    nutritionPending: pending,
    nutritionEstimated: estimated && !pending,
    nutrientDetails: pending
        ? null
        : calorieNutrientDetailsOfMeal(
            EatMealNutrition.ofPreparedMeal(meal, portionRatio),
          ),
  );
}

DateTime _resolveLoggedAt({
  required DateTime now,
  required DateTime? loggedDay,
}) {
  if (loggedDay == null) {
    return now;
  }

  final normalizedDay = normalizeLocalDay(loggedDay);
  return DateTime(
    normalizedDay.year,
    normalizedDay.month,
    normalizedDay.day,
    now.hour,
    now.minute,
    now.second,
    now.millisecond,
    now.microsecond,
  );
}

List<CalorieEntryBundleComponent> _buildBundleComponents({
  required PreparedMeal meal,
  required double portionRatio,
}) {
  return meal.components
      .map(
        (component) => CalorieEntryBundleComponent(
          name: component.name,
          brand: component.brand,
          imageUrl: component.imageUrl,
          amountLabel: _formatMealComponentAmountLabel(
            amount: preparedMealComponentDisplayAmount(
              component,
              component.usedAmount * portionRatio,
            ).toStringAsFixed(1),
            unit: component.usedUnit,
          ),
          totalKcal: component.totalKcal * portionRatio,
          totalProtein: component.totalProtein * portionRatio,
          totalCarbs: component.totalCarbs * portionRatio,
          totalFat: component.totalFat * portionRatio,
        ),
      )
      .toList(growable: false);
}

String _formatMealComponentAmountLabel({
  required String amount,
  required InventoryAmountUnit unit,
}) {
  final normalizedAmount = amount.endsWith('.0')
      ? amount.substring(0, amount.length - 2)
      : amount;
  return '$normalizedAmount ${unit.code}';
}
