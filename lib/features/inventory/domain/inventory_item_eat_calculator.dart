import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';

/// Amount and portion rules for eating an inventory item.
class InventoryItemEatCalculator {
  /// Creates the calculator for [item] with at most [maxAmount] to eat.
  ///
  /// [rulerMaxAmount] sets the range of the amount ruler when it differs
  /// from [maxAmount], which marks a stock without a real limit.
  /// [packageAmount] is the size of one package when whole packages can be
  /// picked.
  const new({
    required this.item,
    required this.maxAmount,
    this.rulerMaxAmount,
    this.packageAmount,
  });

  /// Item being eaten.
  final InventoryItem item;

  /// Maximum inventory amount that may be eaten.
  final int maxAmount;

  /// Range of the amount ruler for a stock without a real limit.
  final int? rulerMaxAmount;

  /// Size of one package in inventory units, or null when whole packages
  /// cannot be picked.
  final int? packageAmount;

  /// Whether the stock does not limit the amount, as for a newly picked
  /// product whose stock is set to the eaten amount afterwards.
  bool get hasOpenStock => rulerMaxAmount != null;

  /// Whether the eat page counts the stock in pieces. A newly picked food
  /// without any unit is not: it is eaten in grams or milliliters.
  bool get countsPieces =>
      fixedCalorieUnit == null && !(hasOpenStock && item.amountUnit == null);

  /// Largest value of the amount ruler, in inventory units.
  int get rulerMax => rulerMaxAmount ?? maxAmount;

  /// Whether a non-edible amount, such as a peel, can reduce calories for
  /// this item: only a food measured in grams has one.
  bool get supportsInedibleAmountAdjustment {
    return fixedCalorieUnit == ConsumedUnit.grams;
  }

  /// Consumed unit for fixed-unit calorie items.
  ConsumedUnit? get fixedCalorieUnit {
    return inventoryItemConsumedUnit(item);
  }

  /// Inventory unit used by the item.
  InventoryAmountUnit get inventoryAmountUnit {
    if (item.usesAmountProgress && item.amountUnit != null) {
      return item.amountUnit!;
    }
    return InventoryAmountUnit.piece;
  }

  /// Inventory amount scale used by the item.
  int get inventoryAmountScale {
    if (item.usesAmountProgress) {
      return item.amountScale;
    }
    return 1;
  }

  /// Formats an inventory amount in this item's unit.
  String formatInventoryAmount(int amount) {
    return formatInventoryAmountValue(
      amount: amount,
      unit: inventoryAmountUnit,
      scale: inventoryAmountScale,
    );
  }

  /// Parses an inventory amount in this item's unit. A gram or milliliter
  /// amount may have a decimal; the stock takes it rounded to whole units.
  // ponytail: the stock counts whole grams, so 37,5 g takes 38 g; store
  // grams at scale 10 when that rounding shows in the stock.
  int? parseInventoryAmount(String rawValue) {
    final exact = parseExactWeightAmount(rawValue);
    if (exact != null) {
      final rounded = exact.round();
      return rounded < 1 ? null : rounded;
    }
    return parseInventoryAmountInput(
      rawValue: rawValue,
      unit: inventoryAmountUnit,
      scale: inventoryAmountScale,
    );
  }

  /// Whether the amount is a weight or volume typed with one decimal.
  bool get takesDecimalWeight =>
      inventoryAmountUnit != InventoryAmountUnit.piece &&
      inventoryAmountScale == 1;

  /// The typed amount of a gram or milliliter item, to one decimal, or null
  /// for pieces and invalid input.
  double? parseExactWeightAmount(String rawValue) {
    if (!takesDecimalWeight) {
      return null;
    }
    final parsed = parsePositiveDecimalInput(rawValue);
    return parsed == null || !parsed.isFinite ? null : roundEatenAmount(parsed);
  }

  /// [amount] as the eat page counts it: grams and milliliters to one
  /// decimal, other units in whole stock units.
  double roundEatenAmount(double amount) {
    return takesDecimalWeight
        ? (amount * 10).round() / 10
        : amount.roundToDouble();
  }

  /// The typed eaten amount: grams and milliliters to one decimal, other
  /// units in stock units; null when the stock cannot take it.
  double? parseEatenAmount(String rawValue) {
    final amount = parseInventoryAmount(rawValue);
    if (amount == null) {
      return null;
    }
    return parseExactWeightAmount(rawValue) ?? amount.toDouble();
  }
}
