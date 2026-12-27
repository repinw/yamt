// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'planned_recipe_cooking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlannedRecipeCooking _$PlannedRecipeCookingFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['cooking_id', 'meal_ids', 'portions', 'total_kcal'],
    requiredKeys: const ['cooking_id', 'meal_ids', 'portions', 'total_kcal'],
  );
  return PlannedRecipeCooking(
    cookingId: json['cooking_id'] as String,
    mealIds: (json['meal_ids'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    portions: (json['portions'] as num).toInt(),
    totalKcal: (json['total_kcal'] as num).toDouble(),
  );
}

Map<String, dynamic> _$PlannedRecipeCookingToJson(
  PlannedRecipeCooking instance,
) => <String, dynamic>{
  'cooking_id': instance.cookingId,
  'meal_ids': instance.mealIds,
  'portions': instance.portions,
  'total_kcal': instance.totalKcal,
};
