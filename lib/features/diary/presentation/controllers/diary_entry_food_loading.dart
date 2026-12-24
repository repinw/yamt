import 'dart:developer' as developer;

import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/application/diary_entry_food_service.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

const _logName = 'DiaryEntryFood';

/// The food of [entry] for its page. What cannot be read is logged and left
/// out, so the page still works with what the entry holds.
Future<DiaryEntryFood> loadDiaryEntryFood(
  DiaryEntryFoodService service,
  CalorieEntry entry,
) async {
  InventoryItem? item;
  try {
    item = await service.readItem(entry);
  } on Object catch (error, stackTrace) {
    developer.log(
      'Failed to read the Vorrat item of ${entry.name}.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
  }
  var ownPortions = const <ServingSizeSuggestion>[];
  try {
    ownPortions = await service.readOwnPortions(entry: entry, item: item);
  } on Object catch (error, stackTrace) {
    developer.log(
      'Failed to read the portions of ${entry.name}.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
  }
  return (item: item, ownPortions: ownPortions);
}

/// Saves the portion [label] of [amount] for the food of [entry]. Returns
/// false when saving failed.
Future<bool> saveDiaryEntryPortion(
  DiaryEntryFoodService service, {
  required CalorieEntry entry,
  required InventoryItem? item,
  required String label,
  required double amount,
}) async {
  try {
    await service.savePortion(
      entry: entry,
      item: item,
      label: label,
      amount: amount,
    );
    return true;
  } on Object catch (error, stackTrace) {
    developer.log(
      'Failed to save a portion.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
    return false;
  }
}

/// Deletes the portion [label] of the food of [entry]. Returns false when
/// deleting failed.
Future<bool> deleteDiaryEntryPortion(
  DiaryEntryFoodService service, {
  required CalorieEntry entry,
  required InventoryItem? item,
  required String label,
}) async {
  try {
    await service.deletePortion(entry: entry, item: item, label: label);
    return true;
  } on Object catch (error, stackTrace) {
    developer.log(
      'Failed to delete a portion.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
    return false;
  }
}
