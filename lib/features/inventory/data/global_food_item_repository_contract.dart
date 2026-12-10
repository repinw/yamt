import 'package:yamt/features/inventory/domain/global_food_item.dart';

/// Persists canonical global food items.
abstract interface class GlobalFoodItemRepository {
  /// Search candidates.
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  });

  /// Append all.
  Future<bool> appendAll(List<GlobalFoodItem> items);
}
