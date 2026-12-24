import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

part 'inventory_serving_suggestion_service.g.dart';

/// Logs serving suggestion failures.
typedef InventoryServingSuggestionLogger = void Function(
  String message, {
  String name,
  Object? error,
  StackTrace? stackTrace,
});

/// Coordinates serving suggestion reads and writes for inventory items.
class InventoryServingSuggestionService {
  /// The inventory serving suggestion service.
  const new(this._repository, {InventoryServingSuggestionLogger? logger})
    : _logger = logger ?? developer.log;

  final GlobalFoodServingSuggestionRepository _repository;
  final InventoryServingSuggestionLogger _logger;

  /// Reads learned suggestions for [item].
  Future<GlobalFoodServingSuggestionSet> readSuggestions(
    InventoryItem item, {
    int limit = 5,
  }) {
    return _repository.readSuggestions(
      foodFingerprint: item.resolvedFoodFingerprint,
      globalFoodItemId: item.globalFoodItemId,
      limit: limit,
    );
  }

  /// The portions the user named for a food that need not be in the Vorrat.
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
  }) => _repository.readOwnPortions(foodFingerprint: foodFingerprint);

  /// Records a background learned serving selection without surfacing failures.
  Future<void> recordSelection({
    required String foodFingerprint,
    required double amount,
    required double totalAmount,
    required ConsumedUnit unit,
    required DateTime selectedAt,
    String? globalFoodItemId,
    String? label,
    bool share = true,
  }) async {
    try {
      await _repository.recordSelection(
        foodFingerprint: foodFingerprint,
        globalFoodItemId: globalFoodItemId,
        amount: amount,
        totalAmount: totalAmount,
        unit: unit,
        label: label,
        selectedAt: selectedAt,
        share: share,
      );
    } on Object catch (error, stackTrace) {
      _logger(
        'Failed to record inventory serving suggestion.',
        name: 'InventoryServingSuggestionService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Saves a portion the user named. A failure reaches the caller, so that
  /// the page can tell the user.
  Future<void> saveOwnPortion({
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String label,
    required DateTime savedAt,
    String? globalFoodItemId,
  }) {
    return _repository.saveOwnPortion(
      foodFingerprint: foodFingerprint,
      globalFoodItemId: globalFoodItemId,
      amount: amount,
      unit: unit,
      label: label,
      savedAt: savedAt,
    );
  }

  /// Deletes the portion the user named [label]. A failure reaches the
  /// caller, so that the page can tell the user.
  Future<void> deleteOwnPortion({
    required String foodFingerprint,
    required String label,
  }) {
    return _repository.deleteOwnPortion(
      foodFingerprint: foodFingerprint,
      label: label,
    );
  }
}

/// The inventory serving suggestion service provider.
@riverpod
InventoryServingSuggestionService inventoryServingSuggestionService(Ref ref) {
  final repository = ref.watch(globalFoodServingSuggestionRepositoryProvider);
  return InventoryServingSuggestionService(repository);
}

/// What is known of [item] for its eat page. The page's opener reads it
/// before the page shows, so the page starts right from its first frame and
/// does not change afterwards (K122). A failed read counts as nothing known.
@riverpod
Future<GlobalFoodServingSuggestionSet> itemServingSuggestions(
  Ref ref,
  InventoryItem item,
) async {
  final service = ref.watch(inventoryServingSuggestionServiceProvider);
  try {
    return await service.readSuggestions(item);
  } on Object catch (error, stackTrace) {
    developer.log(
      'Failed to read what is known of ${item.id}.',
      name: 'InventoryServingSuggestionService',
      error: error,
      stackTrace: stackTrace,
    );
    return const GlobalFoodServingSuggestionSet.empty();
  }
}
