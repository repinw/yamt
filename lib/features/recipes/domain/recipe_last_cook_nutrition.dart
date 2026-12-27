import 'package:yamt/core/domain/nutrition_facts.dart';

const Map<Nutrient, String> _nutrientKeys = {
  Nutrient.kcal: 'kcal',
  Nutrient.fat: 'fat',
  Nutrient.saturatedFat: 'saturated_fat',
  Nutrient.polyunsaturatedFat: 'polyunsaturated_fat',
  Nutrient.carbs: 'carbs',
  Nutrient.sugar: 'sugar',
  Nutrient.fiber: 'fiber',
  Nutrient.protein: 'protein',
  Nutrient.salt: 'salt',
};

/// Reads the nutrients of a last cooking. An unknown one is an error.
NutritionFacts readLastCookNutrition(Map<String, dynamic> json) {
  if (json.keys.any((key) => !_nutrientKeys.containsValue(key))) {
    throw FormatException('Unknown nutrient: ${json.keys.join(', ')}');
  }
  double? read(Nutrient nutrient) =>
      (json[_nutrientKeys[nutrient]] as num?)?.toDouble();
  return NutritionFacts(
    kcal: read(Nutrient.kcal),
    fat: read(Nutrient.fat),
    saturatedFat: read(Nutrient.saturatedFat),
    polyunsaturatedFat: read(Nutrient.polyunsaturatedFat),
    carbs: read(Nutrient.carbs),
    sugar: read(Nutrient.sugar),
    fiber: read(Nutrient.fiber),
    protein: read(Nutrient.protein),
    salt: read(Nutrient.salt),
  );
}

/// The stored form of the nutrients of a last cooking.
Map<String, dynamic> writeLastCookNutrition(NutritionFacts facts) => {
  for (final MapEntry(key: nutrient, value: key) in _nutrientKeys.entries)
    key: ?nutrient.of(facts),
};

/// Reads which nutrients of a last cooking are minimums, named as its
/// nutrients are stored. An unknown one is an error.
Set<Nutrient>? readLastCookMinimums(List<dynamic>? json) => json == null
    ? null
    : {
        for (final key in json)
          _nutrientKeys.keys.firstWhere(
            (nutrient) => _nutrientKeys[nutrient] == key,
            orElse: () => throw FormatException('Unknown nutrient: $key'),
          ),
      };

/// The stored form of the minimums of a last cooking.
List<String>? writeLastCookMinimums(Set<Nutrient>? minimums) => minimums == null
    ? null
    : [for (final nutrient in minimums) _nutrientKeys[nutrient]!];
