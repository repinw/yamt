// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generic_food.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GenericFoodPortion _$GenericFoodPortionFromJson(Map<String, dynamic> json) =>
    GenericFoodPortion(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      counted: json['counted'] as bool,
    );

Map<String, dynamic> _$GenericFoodPortionToJson(GenericFoodPortion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'amount': instance.amount,
      'counted': instance.counted,
    };

GenericFood _$GenericFoodFromJson(Map<String, dynamic> json) => GenericFood(
  id: json['id'] as String,
  name: json['name'] as String,
  note: json['note'] as String?,
  icon: json['icon'] as String,
  unit: $enumDecode(_$InventoryAmountUnitEnumMap, json['basis']),
  nutrition: _readNutrition(json['nutrition'] as Map<String, dynamic>),
  portions: (json['portions'] as List<dynamic>)
      .map((e) => GenericFoodPortion.fromJson(e as Map<String, dynamic>))
      .toList(),
);

const _$InventoryAmountUnitEnumMap = {
  InventoryAmountUnit.gram: 'g',
  InventoryAmountUnit.milliliter: 'ml',
  InventoryAmountUnit.piece: 'pc',
};

SavedGenericFood _$SavedGenericFoodFromJson(Map<String, dynamic> json) =>
    SavedGenericFood(
      id: json['id'] as String,
      unit: $enumDecode(_$InventoryAmountUnitEnumMap, json['unit']),
      portions: (json['portions'] as List<dynamic>)
          .map((e) => GenericFoodPortion.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SavedGenericFoodToJson(SavedGenericFood instance) =>
    <String, dynamic>{
      'id': instance.id,
      'unit': _$InventoryAmountUnitEnumMap[instance.unit]!,
      'portions': instance.portions.map((e) => e.toJson()).toList(),
    };
