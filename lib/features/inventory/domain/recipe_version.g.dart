// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_version.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipeVersion _$RecipeVersionFromJson(
  Map<String, dynamic> json,
) => RecipeVersion(
  id: json['id'] as String,
  recipeId: json['recipe_id'] as String,
  name: json['name'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  portions: (json['portions'] as num).toInt(),
  ingredients: (json['ingredients'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  originals: (json['originals'] as List<dynamic>)
      .map((e) => e as String?)
      .toList(),
  steps: (json['steps'] as List<dynamic>).map((e) => e as String).toList(),
  ignoredIngredients: (json['ignored_ingredients'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  lineWeights: (json['line_weights'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, RecipeLineWeight.fromJson(e as Map<String, dynamic>)),
  ),
  amountConversions: (json['amount_conversions'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(
      k,
      RecipeIngredientAmountConversion.fromJson(e as Map<String, dynamic>),
    ),
  ),
  estimate: json['estimate'] == null
      ? null
      : RecipeEstimate.fromJson(json['estimate'] as Map<String, dynamic>),
  assignment: json['assignment'] == null
      ? null
      : RecipeAiAssignment.fromJson(json['assignment'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RecipeVersionToJson(
  RecipeVersion instance,
) => <String, dynamic>{
  'id': instance.id,
  'recipe_id': instance.recipeId,
  'name': instance.name,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'portions': instance.portions,
  'ingredients': instance.ingredients,
  'originals': instance.originals,
  'steps': instance.steps,
  'ignored_ingredients': instance.ignoredIngredients,
  'line_weights': instance.lineWeights.map((k, e) => MapEntry(k, e.toJson())),
  'amount_conversions': instance.amountConversions.map(
    (k, e) => MapEntry(k, e.toJson()),
  ),
  'estimate': ?instance.estimate?.toJson(),
  'assignment': ?instance.assignment?.toJson(),
};
