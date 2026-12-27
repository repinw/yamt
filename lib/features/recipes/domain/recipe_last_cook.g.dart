// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_last_cook.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipeLastCookMeal _$RecipeLastCookMealFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['meal_id', 'portions', 'in_pieces'],
    requiredKeys: const ['meal_id', 'portions', 'in_pieces'],
  );
  return RecipeLastCookMeal(
    mealId: json['meal_id'] as String,
    portions: (json['portions'] as num).toInt(),
    inPieces: json['in_pieces'] as bool,
  );
}

Map<String, dynamic> _$RecipeLastCookMealToJson(RecipeLastCookMeal instance) =>
    <String, dynamic>{
      'meal_id': instance.mealId,
      'portions': instance.portions,
      'in_pieces': instance.inPieces,
    };

RecipeLastCookLine _$RecipeLastCookLineFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'text',
      'index',
      'amount',
      'unit',
      'food',
      'state',
      'original',
      'swapped_to',
    ],
    requiredKeys: const ['text'],
  );
  return RecipeLastCookLine(
    text: json['text'] as String,
    index: (json['index'] as num?)?.toInt(),
    amount: (json['amount'] as num?)?.toInt(),
    unit: _readUnit(json['unit'] as String?),
    food: json['food'] as String?,
    state: $enumDecodeNullable(_$RecipeLastCookLineStateEnumMap, json['state']),
    original: json['original'] as String?,
    swappedTo: json['swapped_to'] as String?,
  );
}

Map<String, dynamic> _$RecipeLastCookLineToJson(RecipeLastCookLine instance) =>
    <String, dynamic>{
      'text': instance.text,
      'index': ?instance.index,
      'amount': ?instance.amount,
      'unit': ?_writeUnit(instance.unit),
      'food': ?instance.food,
      'state': ?_$RecipeLastCookLineStateEnumMap[instance.state],
      'original': ?instance.original,
      'swapped_to': ?instance.swappedTo,
    };

const _$RecipeLastCookLineStateEnumMap = {
  RecipeLastCookLineState.taken: 'taken',
  RecipeLastCookLineState.omitted: 'omitted',
  RecipeLastCookLineState.notWeighed: 'not_weighed',
};

RecipeLastCook _$RecipeLastCookFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'recipe_id',
      'version_id',
      'cooked_at',
      'cooking_id',
      'run_portions',
      'meals',
      'total',
      'at_least',
      'lines',
      'steps',
      'base_portions',
    ],
    requiredKeys: const [
      'recipe_id',
      'cooked_at',
      'cooking_id',
      'meals',
      'total',
      'lines',
      'steps',
    ],
    disallowNullValues: const ['steps'],
  );
  return RecipeLastCook(
    recipeId: json['recipe_id'] as String,
    versionId: json['version_id'] as String?,
    cookedAt: DateTime.parse(json['cooked_at'] as String),
    cookingId: json['cooking_id'] as String,
    runPortions: (json['run_portions'] as num?)?.toInt(),
    meals: (json['meals'] as List<dynamic>)
        .map((e) => RecipeLastCookMeal.fromJson(e as Map<String, dynamic>))
        .toList(),
    total: readLastCookNutrition(json['total'] as Map<String, dynamic>),
    lines: (json['lines'] as List<dynamic>)
        .map((e) => RecipeLastCookLine.fromJson(e as Map<String, dynamic>))
        .toList(),
    steps:
        (json['steps'] as List<dynamic>?)?.map((e) => e as String).toList() ??
        const <String>[],
    basePortions: (json['base_portions'] as num?)?.toInt(),
    atLeast: readLastCookMinimums(json['at_least'] as List?),
  );
}

Map<String, dynamic> _$RecipeLastCookToJson(RecipeLastCook instance) =>
    <String, dynamic>{
      'recipe_id': instance.recipeId,
      'version_id': ?instance.versionId,
      'cooked_at': instance.cookedAt.toIso8601String(),
      'cooking_id': instance.cookingId,
      'run_portions': ?instance.runPortions,
      'meals': instance.meals.map((e) => e.toJson()).toList(),
      'total': writeLastCookNutrition(instance.total),
      'at_least': ?writeLastCookMinimums(instance.atLeast),
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'steps': instance.steps,
      'base_portions': ?instance.basePortions,
    };
