import 'package:yamt/features/calories/domain/calorie_entry.dart';

/// Defines calorie inventory create context.
class CalorieInventoryCreateContext {
  /// The calorie inventory create context.
  const new({
    required this.inventoryItemId,
    required this.foodFingerprint,
    required this.globalFoodItemId,
    required this.inventoryAmountToRestore,
    required this.itemName,
    required this.itemBrand,
    required this.consumedAmount,
    required this.consumedUnit,
    this.portionBaseAmount,
    this.portionBaseUnit,
    this.portionCount,
    this.portionLabel,
    this.isPrivateFood = false,
    this.countsUnweighedPieces = false,
  });

  /// Whether the entry only counts pieces of an unknown weight, so it takes
  /// no values.
  final bool countsUnweighedPieces;

  /// Whether the food stays the user's own, so its serving is not shared
  /// with other users (#701).
  final bool isPrivateFood;

  /// The inventory item id.
  final String inventoryItemId;

  /// The food fingerprint.
  final String foodFingerprint;

  /// The global food item id.
  final String globalFoodItemId;

  /// The inventory amount to restore.
  final int inventoryAmountToRestore;

  /// The item name.
  final String itemName;

  /// The item brand.
  final String? itemBrand;

  /// The consumed amount.
  final double consumedAmount;

  /// The consumed unit.
  final ConsumedUnit consumedUnit;

  /// The learned base amount per portion.
  final double? portionBaseAmount;

  /// The learned base unit per portion.
  final ConsumedUnit? portionBaseUnit;

  /// The selected portion count.
  final double? portionCount;

  /// The user-facing portion label.
  final String? portionLabel;

  /// Whether context has portion learning data.
  bool get hasPortionLearning {
    return portionBaseAmount != null &&
        portionBaseUnit != null &&
        portionCount != null;
  }

  /// The picked portion size when [amount] in [unit] is still the portion
  /// count times it; null otherwise.
  double? portionAmountFor(double amount, ConsumedUnit unit) {
    final baseAmount = portionBaseAmount;
    final count = portionCount;
    if (baseAmount == null ||
        count == null ||
        portionBaseUnit != unit ||
        // The amount has one decimal, so 0,5 × 33,3 g logs 16,7 g.
        (amount - baseAmount * count).abs() > 0.05 + 0.001) {
      return null;
    }
    return baseAmount;
  }
}
