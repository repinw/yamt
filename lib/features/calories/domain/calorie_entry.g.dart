// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calorie_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CalorieEntry _$CalorieEntryFromJson(Map<String, dynamic> json) => CalorieEntry(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  name: json['name'] as String,
  mealType:
      $enumDecodeNullable(
        _$MealTypeEnumMap,
        json['meal_type'],
        unknownValue: MealType.snack,
      ) ??
      MealType.snack,
  consumedAmount: const FlexibleDoubleConverter().fromJson(
    json['consumed_amount'],
  ),
  consumedUnit:
      $enumDecodeNullable(
        _$ConsumedUnitEnumMap,
        json['consumed_unit'],
        unknownValue: ConsumedUnit.grams,
      ) ??
      ConsumedUnit.grams,
  per100Kcal: const FlexibleDoubleConverter().fromJson(json['per100_kcal']),
  per100Protein: const FlexibleDoubleConverter().fromJson(
    json['per100_protein'],
  ),
  per100Carbs: const FlexibleDoubleConverter().fromJson(json['per100_carbs']),
  per100Fat: const FlexibleDoubleConverter().fromJson(json['per100_fat']),
  totalKcal: const FlexibleDoubleConverter().fromJson(json['total_kcal']),
  totalProtein: const FlexibleDoubleConverter().fromJson(json['total_protein']),
  totalCarbs: const FlexibleDoubleConverter().fromJson(json['total_carbs']),
  totalFat: const FlexibleDoubleConverter().fromJson(json['total_fat']),
  loggedAt: const FlexibleDateTimeConverter().fromJson(json['logged_at']),
  createdAt: const FlexibleDateTimeConverter().fromJson(json['created_at']),
  updatedAt: const FlexibleDateTimeConverter().fromJson(json['updated_at']),
  isQuickEntry: json['is_quick_entry'] as bool? ?? false,
  brand: json['brand'] as String?,
  imageUrl: json['image_url'] as String?,
  imageAssetId: json['image_asset_id'] as String?,
  icon: json['icon'] == null
      ? null
      : ItemIcon.fromJson(json['icon'] as Map<String, dynamic>),
  sourceInventoryItemId: json['source_inventory_item_id'] as String?,
  sourceInventoryAmountToRestore:
      (json['source_inventory_amount_to_restore'] as num?)?.toInt(),
  bundleSourcePreparedMealId: json['bundle_source_prepared_meal_id'] as String?,
  bundleSourceTemplateId: json['bundle_source_template_id'] as String?,
  bundleSourceVersionId: json['bundle_source_version_id'] as String?,
  recipeCooking: json['recipe_cooking'] == null
      ? null
      : PlannedRecipeCooking.fromJson(
          json['recipe_cooking'] as Map<String, dynamic>,
        ),
  bundleConsumedPortions: json['bundle_consumed_portions'] as num?,
  bundleTotalPortions: (json['bundle_total_portions'] as num?)?.toInt(),
  bundleComponents:
      (json['bundle_components'] as List<dynamic>?)
          ?.map(
            (e) =>
                CalorieEntryBundleComponent.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      [],
  nutrientDetails: const NullableCalorieNutrientDetailsConverter().fromJson(
    json['nutrient_details'],
  ),
  portionAmount: (json['portion_amount'] as num?)?.toDouble(),
  portionLabel: json['portion_label'] as String?,
  pendingNutrition: json['nutrition_pending'] as bool?,
  estimatedNutrition: json['nutrition_estimated'] as bool?,
  withoutMeal: json['without_meal'] as bool?,
);

Map<String, dynamic> _$CalorieEntryToJson(
  CalorieEntry instance,
) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'name': instance.name,
  'brand': instance.brand,
  'image_url': instance.imageUrl,
  'image_asset_id': instance.imageAssetId,
  'icon': ?instance.icon?.toJson(),
  'source_inventory_item_id': instance.sourceInventoryItemId,
  'source_inventory_amount_to_restore': instance.sourceInventoryAmountToRestore,
  'bundle_source_prepared_meal_id': instance.bundleSourcePreparedMealId,
  'bundle_source_template_id': ?instance.bundleSourceTemplateId,
  'bundle_source_version_id': ?instance.bundleSourceVersionId,
  'recipe_cooking': ?instance.recipeCooking?.toJson(),
  'bundle_consumed_portions': instance.bundleConsumedPortions,
  'bundle_total_portions': instance.bundleTotalPortions,
  'bundle_components': instance.bundleComponents
      .map((e) => e.toJson())
      .toList(),
  'nutrient_details': const NullableCalorieNutrientDetailsConverter().toJson(
    instance.nutrientDetails,
  ),
  'is_quick_entry': instance.isQuickEntry,
  'meal_type': _$MealTypeEnumMap[instance.mealType]!,
  'consumed_amount': const FlexibleDoubleConverter().toJson(
    instance.consumedAmount,
  ),
  'consumed_unit': _$ConsumedUnitEnumMap[instance.consumedUnit]!,
  'per100_kcal': const FlexibleDoubleConverter().toJson(instance.per100Kcal),
  'per100_protein': const FlexibleDoubleConverter().toJson(
    instance.per100Protein,
  ),
  'per100_carbs': const FlexibleDoubleConverter().toJson(instance.per100Carbs),
  'per100_fat': const FlexibleDoubleConverter().toJson(instance.per100Fat),
  'total_kcal': const FlexibleDoubleConverter().toJson(instance.totalKcal),
  'total_protein': const FlexibleDoubleConverter().toJson(
    instance.totalProtein,
  ),
  'total_carbs': const FlexibleDoubleConverter().toJson(instance.totalCarbs),
  'total_fat': const FlexibleDoubleConverter().toJson(instance.totalFat),
  'logged_at': const FlexibleDateTimeConverter().toJson(instance.loggedAt),
  'created_at': const FlexibleDateTimeConverter().toJson(instance.createdAt),
  'updated_at': const FlexibleDateTimeConverter().toJson(instance.updatedAt),
  'portion_amount': instance.portionAmount,
  'portion_label': instance.portionLabel,
  'nutrition_pending': ?instance.pendingNutrition,
  'nutrition_estimated': ?instance.estimatedNutrition,
  'without_meal': ?instance.withoutMeal,
};

const _$MealTypeEnumMap = {
  MealType.breakfast: 'breakfast',
  MealType.lunch: 'lunch',
  MealType.dinner: 'dinner',
  MealType.snack: 'snack',
};

const _$ConsumedUnitEnumMap = {
  ConsumedUnit.grams: 'g',
  ConsumedUnit.milliliters: 'ml',
};
