import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion.dart';

/// The collection under a user of what they ate last time and of the portions
/// they named.
const servingPrefsCollection = 'global_food_item_serving_prefs';

/// The item key prefix of a portion the user named. It tells these documents
/// apart from what the user ate last time, which shares their collection.
const String _prefix = 'portion_';

/// Whether [itemKey] is that of a portion the user named.
bool isOwnServingPortionKey(String itemKey) => itemKey.startsWith(_prefix);

/// The item key and document id of the portion the user named [label]. The
/// name is encoded, so that it can be part of a document id.
String buildOwnServingPortionKey({
  required String fingerprintKey,
  required double amount,
  required ConsumedUnit unit,
  required String label,
}) {
  final valueKey = buildServingSuggestionDocumentId(
    itemKey: fingerprintKey,
    amount: amount,
    unit: unit,
  );
  return '$_prefix${valueKey}_${Uri.encodeComponent(label)}';
}

/// The portion that the stored [data] holds.
ServingSizeSuggestion ownServingPortionFromData(Map<String, dynamic> data) {
  return ServingSizeSuggestion(
    amount: (data['amount'] as num).toDouble(),
    unit: ConsumedUnit.values.firstWhere(
      (unit) => unit.jsonValue == data['unit'],
    ),
    label: data['label'] as String,
  );
}

/// What a document of [servingPrefsCollection] holds.
Map<String, dynamic> buildServingPreferenceData({
  required String itemKey,
  required String foodFingerprint,
  required double amount,
  required ConsumedUnit unit,
  required String updatedAtText,
  String? globalFoodItemId,
  String? label,
}) {
  return <String, dynamic>{
    'item_key': itemKey,
    'global_food_item_id': globalFoodItemId?.trim(),
    'food_fingerprint': foodFingerprint.trim(),
    'amount': amount,
    'unit': unit.jsonValue,
    'label': label,
    'updated_at': updatedAtText,
  };
}
