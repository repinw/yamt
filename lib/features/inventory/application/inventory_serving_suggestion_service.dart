import 'dart:async';
import 'dart:developer' as developer;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/own_serving_portion_repository.dart';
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
  const new(
    this._repository,
    this._ownPortions, {
    InventoryServingSuggestionLogger? logger,
  }) : _logger = logger ?? developer.log;

  final GlobalFoodServingSuggestionRepository _repository;
  final OwnServingPortionRepository _ownPortions;
  final InventoryServingSuggestionLogger _logger;

  /// What is known of [item]: what the user ate of it last time, the sizes
  /// all users share, and the portions the user named.
  ///
  /// A food that the phone loaded before answers from its cache at once, also
  /// without a connection and when the cache holds only one of both parts,
  /// and loads from the server in the background for the next time. Only a
  /// food the phone never loaded waits for the server, for
  /// [servingFirstReadPatience] in total. A failed read is logged and counts
  /// as nothing known.
  Future<GlobalFoodServingSuggestionSet> readSuggestions(
    InventoryItem item, {
    int limit = 5,
  }) async {
    try {
      final cached = await _readCached(item, limit);
      final fromServer = _readFromServer(item, limit);
      if (cached != null) {
        unawaited(refreshServingCache(fromServer));
        return cached;
      }
      return await fromServer.timeout(
        servingFirstReadPatience,
        onTimeout: () => const GlobalFoodServingSuggestionSet.empty(),
      );
    } on Object catch (error, stackTrace) {
      _logger(
        'Failed to read serving suggestions.',
        name: 'InventoryServingSuggestionService',
        error: error,
        stackTrace: stackTrace,
      );
      return const GlobalFoodServingSuggestionSet.empty();
    }
  }

  /// What the phone holds of [item], or null when it never loaded the food.
  /// A cache that cannot be read counts as never loaded.
  Future<GlobalFoodServingSuggestionSet?> _readCached(
    InventoryItem item,
    int limit,
  ) async {
    try {
      final (learned, own) = await (
        _repository.readCachedSuggestions(
          foodFingerprint: item.resolvedFoodFingerprint,
          globalFoodItemId: item.globalFoodItemId,
          limit: limit,
        ),
        _ownPortions.readCached(foodFingerprint: item.resolvedFoodFingerprint),
      ).wait;
      if (learned == null && own.isEmpty) return null;
      return GlobalFoodServingSuggestionSet(
        personalSuggestion: learned?.personalSuggestion,
        globalSuggestions: learned?.globalSuggestions ?? const [],
        ownPortions: own,
      );
    } on Object catch (error, stackTrace) {
      _logger(
        'Failed to read cached serving suggestions.',
        name: 'InventoryServingSuggestionService',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<GlobalFoodServingSuggestionSet> _readFromServer(
    InventoryItem item,
    int limit,
  ) async {
    final (learned, own) = await (
      _repository.readSuggestions(
        foodFingerprint: item.resolvedFoodFingerprint,
        globalFoodItemId: item.globalFoodItemId,
        limit: limit,
      ),
      _ownPortions.readFromServer(
        foodFingerprint: item.resolvedFoodFingerprint,
      ),
    ).wait;
    return GlobalFoodServingSuggestionSet(
      personalSuggestion: learned.personalSuggestion,
      globalSuggestions: learned.globalSuggestions,
      ownPortions: own,
    );
  }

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
    return _ownPortions.save(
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
    return _ownPortions.delete(foodFingerprint: foodFingerprint, label: label);
  }
}

/// The inventory serving suggestion service provider.
@riverpod
InventoryServingSuggestionService inventoryServingSuggestionService(Ref ref) {
  return InventoryServingSuggestionService(
    ref.watch(globalFoodServingSuggestionRepositoryProvider),
    ref.watch(ownServingPortionRepositoryProvider),
  );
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
