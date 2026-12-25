import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';
import 'package:yamt/features/inventory/domain/inventory_serving_candidates.dart';

/// The name the portion list shows for the server portion [portion]: without
/// the leading "1" and without a weight in brackets. A counted piece shows
/// only its size, such as "Klein" for "1 Stück, klein".
String genericPortionName(GenericFoodPortion portion) {
  var name = portion.name
      .replaceAll(RegExp(r'\([^)]*\)'), '')
      .replaceFirst(RegExp(r'^\s*1\s+'), '')
      .trim();
  final comma = name.lastIndexOf(', ');
  if (portion.counted && comma >= 0) {
    name = name.substring(comma + 2).trim();
  }
  if (name.isEmpty) return portion.name;
  return name[0].toUpperCase() + name.substring(1);
}

/// The portions the page of [item] offers, smallest first, and the unit they
/// are in.
///
/// They are the ones the user named, those of a plain food, the serving of
/// the product, the piece weight others learned, and, for a stock in grams
/// or milliliters with a package of [packageSize], a quarter, a half, and a
/// whole package.
///
/// A food without a unit takes the unit of its first portion, else grams. A
/// stock that [countsPieces] has no unit without any portion: its pieces
/// have no known weight.
({ConsumedUnit? unit, List<EatPortion> portions}) eatPortions({
  required InventoryItem item,
  required GlobalFoodServingSuggestionSet learned,
  required EatPortionNames names,
  required int? packageSize,
  required bool countsPieces,
}) {
  final fixed = inventoryItemConsumedUnit(item);
  final defaultName = countsPieces ? names.piece : names.portion;
  final generic = item.genericFood;
  final serving = resolvedServingCandidate(item);
  final product = [
    if (serving != null)
      if (consumedUnitForInventoryUnit(serving.unit) case final unit?)
        (
          name: serving.portionLabel,
          amount: serving.amount,
          unit: unit,
          isOwn: false,
        ),
  ];
  // Names that others gave are theirs. An amount without one is what they
  // learned one piece weighs, for a stock in pieces whose own data names no
  // piece weight.
  final hasPieceWeight =
      product.isNotEmpty ||
      (generic?.portions.any((portion) => portion.counted) ?? false);
  final shared = [
    if (countsPieces && !hasPieceWeight)
      for (final other in learned.globalSuggestions)
        if (other.label == null)
          (name: null, amount: other.amount, unit: other.unit, isOwn: false),
  ];
  final candidates =
      <({String? name, double amount, ConsumedUnit unit, bool isOwn})>[
        for (final own in learned.ownPortions)
          (name: own.label, amount: own.amount, unit: own.unit, isOwn: true),
        if (generic != null)
          if (consumedUnitForInventoryUnit(generic.unit) case final unit?)
            for (final portion in generic.portions)
              // A stock in pieces counts only portions that are a piece.
              if (!countsPieces || portion.counted)
                (
                  name: genericPortionName(portion),
                  amount: portion.amount,
                  unit: unit,
                  isOwn: false,
                ),
        ...product,
        ...shared,
      ];
  final unit =
      fixed ??
      candidates.firstOrNull?.unit ??
      (countsPieces ? null : ConsumedUnit.grams);

  final portions = <EatPortion>[];
  final seenNames = <String>{};
  final seenAmounts = <int>{};
  for (final candidate in candidates) {
    final name = candidate.name?.trim();
    final label = name == null || name.isEmpty ? defaultName : name;
    if (candidate.unit != unit ||
        candidate.amount <= 0 ||
        seenNames.contains(label.toLowerCase())) {
      continue;
    }
    // The user's own portions all stay; of the others each amount shows once.
    final isNewAmount = seenAmounts.add(
      buildServingSuggestionAmountKey(candidate.amount),
    );
    if (!isNewAmount && !candidate.isOwn) continue;
    seenNames.add(label.toLowerCase());
    portions.add(EatPortion(name: label, amount: candidate.amount));
  }

  // A plain food has no package: its weight was only the amount of a pick.
  if (fixed != null && generic == null && packageSize != null) {
    final package = packageSize / math.max(1, item.amountScale);
    for (final (name, share) in [
      (names.quarterPackage, 0.25),
      (names.halfPackage, 0.5),
      (names.package, 1.0),
    ]) {
      final amount = (package * share * 10).round() / 10;
      // A portion of the same name keeps its row.
      if (amount >= 1 &&
          !seenNames.contains(name.toLowerCase()) &&
          seenAmounts.add(buildServingSuggestionAmountKey(amount))) {
        portions.add(EatPortion(name: name, amount: amount, isPackage: true));
      }
    }
  }
  mergeSort<EatPortion>(
    portions,
    compare: (a, b) => a.amount.compareTo(b.amount),
  );
  return (unit: unit, portions: portions);
}

/// A smaller portion, such as a pinch, is no amount to start with (K23).
const _smallestStartPortion = 5;

/// The number and portion the page starts with; no portion counts in [unit].
///
/// It is what was eaten last time, counted in its portion when it still is a
/// whole number of tenths of it. Never eaten, it is one of [usual], the piece
/// of a stock of pieces, else of the smallest portion of 5 g or 5 ml, else of
/// [package], the whole package, else 1. Never more than [maxAmount] of
/// [unit]. Pieces of an unknown weight, a null [unit], start with 1.
({double count, EatPortion? portion}) eatStart({
  required List<EatPortion> portions,
  required ServingSizeSuggestion? lastEaten,
  required ConsumedUnit? unit,
  required double? maxAmount,
  EatPortion? usual,
  EatPortion? package,
}) {
  final max = maxAmount ?? double.infinity;
  if (unit == null) return (count: math.min(1, max), portion: null);
  if (lastEaten != null && lastEaten.unit == unit) {
    final total = lastEaten.amount;
    final counted = portions.firstWhereOrNull(
      (portion) => portion.name == lastEaten.label,
    );
    if (counted != null && total <= max) {
      final count = (total / counted.amount * 10).round() / 10;
      if (count > 0 && (total - count * counted.amount).abs() <= 0.051) {
        return (count: count, portion: counted);
      }
    }
    return (count: math.min(total, max), portion: null);
  }
  final first =
      usual ??
      portions.firstWhereOrNull(
        (portion) =>
            !portion.isPackage && portion.amount >= _smallestStartPortion,
      ) ??
      package;
  if (first == null) return (count: math.min(1, max), portion: null);
  if (first.amount > max) return (count: max, portion: null);
  // A package that is all that is left is no row of the list.
  return portions.contains(first)
      ? (count: 1, portion: first)
      : (count: first.amount, portion: null);
}

/// [value] as the number field shows it: without needless zeros, and with
/// [decimalSeparator].
String formatEatNumber(double value, String decimalSeparator) {
  final fixed = value.toStringAsFixed(3);
  final trimmed = fixed
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  return trimmed.replaceFirst('.', decimalSeparator);
}
