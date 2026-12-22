// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_candidate.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductCandidate _$ProductCandidateFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['confidence', 'source', 'requiresPersistence'],
    disallowNullValues: const ['confidence', 'source', 'requiresPersistence'],
  );
  return _ProductCandidate(
    id: json['id'] as String,
    name: json['name'] as String,
    brand: json['brand'] as String?,
    category: json['category'] as String?,
    barcode: json['barcode'] as String?,
    imageUrl: json['imageUrl'] as String?,
    packageSize: json['packageSize'] as String?,
    confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
    source:
        $enumDecodeNullable(_$CandidateSourceEnumMap, json['source']) ??
        CandidateSource.catalogFuzzy,
    requiresPersistence: json['requiresPersistence'] as bool? ?? false,
    nutrition: _nutritionFromJson(json['nutrition'] as Map<String, dynamic>?),
    servingSize: json['servingSize'] as String?,
    servingQuantity: (json['servingQuantity'] as num?)?.toDouble(),
    servingQuantityUnit: json['servingQuantityUnit'] as String?,
    genericFood: _genericFoodFromJson(
      json['genericFood'] as Map<String, dynamic>?,
    ),
    iconName: json['iconName'] as String?,
  );
}

Map<String, dynamic> _$ProductCandidateToJson(_ProductCandidate instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'brand': instance.brand,
      'category': instance.category,
      'barcode': instance.barcode,
      'imageUrl': instance.imageUrl,
      'packageSize': instance.packageSize,
      'confidence': instance.confidence,
      'source': _$CandidateSourceEnumMap[instance.source]!,
      'requiresPersistence': instance.requiresPersistence,
      'nutrition': _nutritionToJson(instance.nutrition),
      'servingSize': instance.servingSize,
      'servingQuantity': instance.servingQuantity,
      'servingQuantityUnit': instance.servingQuantityUnit,
      'genericFood': _genericFoodToJson(instance.genericFood),
      'iconName': instance.iconName,
    };

const _$CandidateSourceEnumMap = {
  CandidateSource.aliasExact: 'aliasExact',
  CandidateSource.history: 'history',
  CandidateSource.catalogFuzzy: 'catalogFuzzy',
  CandidateSource.barcode: 'barcode',
  CandidateSource.manualSearch: 'manualSearch',
  CandidateSource.created: 'created',
  CandidateSource.aiEstimate: 'aiEstimate',
  CandidateSource.plainFood: 'plainFood',
};
