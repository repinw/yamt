import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';

/// What a user ate last time of a food, and the sizes all users share.
abstract interface class GlobalFoodServingSuggestionRepository {
  /// What the server has of the food. It waits for the server as long as that
  /// takes, fills the cache, and throws when the read fails.
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  });

  /// What the phone's cache holds of the food, or null when this phone never
  /// loaded it. Throws when the cache cannot be read.
  Future<GlobalFoodServingSuggestionSet?> readCachedSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  });

  /// Records an eat: [totalAmount] as what the user ate last time, with
  /// [label] as the name of the counted portion, and [amount], the weight of
  /// one portion, for the suggestions that all users share unless [share] is
  /// false.
  Future<void> recordSelection({
    required String foodFingerprint,
    required double amount,
    required double totalAmount,
    required ConsumedUnit unit,
    required DateTime selectedAt,
    String? globalFoodItemId,
    String? label,
    bool share = true,
  });
}
