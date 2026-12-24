import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';

/// Defines global food serving suggestion repository.
abstract interface class GlobalFoodServingSuggestionRepository {
  /// Read suggestions.
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  });

  /// The portions the user named for the food, smallest first. Without a
  /// connection these are the ones the phone holds, maybe none. Throws when
  /// the read fails otherwise.
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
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

  /// Saves a portion the user named, for this user only. It replaces the
  /// portion of the same name of the food. Throws when nothing was saved.
  Future<void> saveOwnPortion({
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String label,
    required DateTime savedAt,
    String? globalFoodItemId,
  });

  /// Deletes the portion that this user named [label] for the food, in any
  /// case of its letters. Throws when nothing can be deleted. Offline the
  /// portion goes from the phone at once and from the server later.
  Future<void> deleteOwnPortion({
    required String foodFingerprint,
    required String label,
  });
}
