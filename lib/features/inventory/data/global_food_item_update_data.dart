const List<String> _patchableGlobalFoodItemFields = <String>[
  'brand',
  'category',
  'store_name',
  'barcode',
  'image_url',
  'package_weight',
  'serving_size',
  'serving_quantity',
  'serving_quantity_unit',
  'normalized_brand',
  'normalized_store_name',
];
const List<String> _patchableNutritionFields = <String>[
  'quality_status',
  'per_100_kcal',
  'per_100_protein',
  'per_100_carbs',
  'per_100_fat',
  'per_100_salt',
  'per_100_saturated_fat',
  'per_100_polyunsaturated_fat',
  'per_100_sugar',
  'per_100_fiber',
];
final Object _omittedValue = Object();

/// The fields of [mergedData] that differ from [currentData], as one Firestore
/// update map. Only the fields that may be patched are considered.
Map<String, dynamic> buildGlobalFoodItemUpdateData({
  required Map<String, dynamic> currentData,
  required Map<String, dynamic> mergedData,
}) {
  final updateData = <String, dynamic>{'updated_at': mergedData['updated_at']};

  for (final key in _patchableGlobalFoodItemFields) {
    if (!mergedData.containsKey(key)) {
      continue;
    }
    if (currentData[key] == mergedData[key]) {
      continue;
    }
    updateData[key] = mergedData[key];
  }

  final currentNutrition = _readMap(currentData['nutrition']);
  final mergedNutrition = _readMap(mergedData['nutrition']);
  if (mergedNutrition == null) {
    return updateData;
  }
  if (currentNutrition == null) {
    updateData['nutrition'] = mergedNutrition;
    return updateData;
  }

  for (final key in _patchableNutritionFields) {
    if (!mergedNutrition.containsKey(key)) {
      continue;
    }
    if (currentNutrition[key] == mergedNutrition[key]) {
      continue;
    }
    updateData['nutrition.$key'] = mergedNutrition[key];
  }

  return updateData;
}

Map<String, dynamic>? _readMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map(
      (key, nestedValue) => MapEntry(key.toString(), nestedValue),
    );
  }
  return null;
}

/// [input] without its `null` values, at every depth.
///
/// `null` in an upsert payload means "do not patch this field". Deletions are
/// intentionally not supported here because Firestore rules only allow
/// fill-missing updates for global food items.
Map<String, dynamic> compactGlobalFoodItemMap(Map<String, dynamic> input) {
  final compacted = <String, dynamic>{};
  for (final entry in input.entries) {
    final compactedValue = _compactValue(entry.value);
    if (identical(compactedValue, _omittedValue)) {
      continue;
    }
    compacted[entry.key] = compactedValue;
  }
  return compacted;
}

dynamic _compactValue(Object? value) {
  if (value == null) {
    return _omittedValue;
  }
  if (value is Map<String, dynamic>) {
    return compactGlobalFoodItemMap(value);
  }
  if (value is Map) {
    return compactGlobalFoodItemMap(
      value.map((key, nestedValue) => MapEntry(key.toString(), nestedValue)),
    );
  }
  if (value is Iterable) {
    return value
        .map(_compactValue)
        .where((item) => !identical(item, _omittedValue))
        .toList(growable: false);
  }
  return value;
}
