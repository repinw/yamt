import 'dart:math';

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_stock_count.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// The smallest portion the plus takes, in g or ml (K23).
const _smallestPlusPortion = 5.0;

/// What the plus takes in the diary of a food without a portion (K23).
const _plusAmountWithoutPortion = 100.0;

/// How much of a collected food goes into the diary or the Vorrat.
@immutable
sealed class CollectedAmount {
  const new();

  /// Whether the cook left no amount.
  bool get isEmpty;
}

/// Grams or milliliters.
final class CollectedMeasure extends CollectedAmount {
  /// Creates [value] in [unit], g or ml.
  const new(this.value, this.unit, {this.pieceWeight});

  /// The amount; zero while the cook left it empty.
  final double value;

  /// Gram or milliliter.
  final InventoryAmountUnit unit;

  /// The g or ml of one piece, when the food can be counted in pieces too.
  final double? pieceWeight;

  @override
  bool get isEmpty => value <= 0;
}

/// Whole packs for the Vorrat.
final class CollectedPacks extends CollectedAmount {
  /// Creates [count] packs of [size], or of [pieces] each.
  const new(this.count, {this.size, this.pieces});

  /// Number of packs.
  final int count;

  /// The size of one pack; null when the pack names none.
  final ProductSearchPackageSize? size;

  /// The pieces in one pack, when it counts more than one.
  final int? pieces;

  @override
  bool get isEmpty => count <= 0;
}

/// Pieces of an unknown weight, for the diary: a count, and no values.
final class CollectedUnweighedPieces extends CollectedAmount {
  /// Creates [count] pieces.
  const new(this.count);

  /// Number of pieces.
  final double count;

  @override
  bool get isEmpty => count <= 0;
}

/// Loose pieces of a known weight for the Vorrat.
final class CollectedPieces extends CollectedAmount {
  /// Creates [count] pieces of [pieceWeight] [unit] each.
  const new(this.count, this.pieceWeight, this.unit);

  /// Number of pieces.
  final int count;

  /// The g or ml of one piece.
  final double pieceWeight;

  /// Gram or milliliter.
  final InventoryAmountUnit unit;

  @override
  bool get isEmpty => count <= 0;
}

/// The amount, in stock units of [item], that its eat page starts with for the
/// [typed] one (K62): g or ml as typed, or for a food counted in pieces of a
/// known weight the pieces that weigh that much. Null for the usual start,
/// where the stock does not count in the typed unit, and where a stock of
/// whole pieces cannot hold the count.
double? collectedStartAmount(InventoryItem item, CollectedMeasure? typed) {
  if (typed == null) return null;
  if (item.amountUnit == typed.unit) return typed.value;
  if (item.amountUnit != InventoryAmountUnit.piece ||
      !hasPieceWeight(item) ||
      item.servingQuantityUnit != typed.unit.code) {
    return null;
  }
  final amount = typed.value / item.servingQuantity! * item.amountScale;
  return item.amountScale > 1 || amount == amount.roundToDouble()
      ? amount
      : null;
}

/// What the plus takes in the diary (K23): the smallest of [portions] from
/// 5 g or ml on, else 100, and at most [left], what the Vorrat holds.
double collectedPlusPortion(Iterable<double> portions, {double? left}) {
  final portion =
      portions.where((p) => p >= _smallestPlusPortion).minOrNull ??
      _plusAmountWithoutPortion;
  return left == null ? portion : min(portion, left);
}

/// The whole pieces that [value] makes, at least one (K35).
int collectedPieceCount(double value, double pieceWeight) =>
    max(1, (value / pieceWeight).round());

/// The weight of [count] pieces (K35): [from], the weight the cook switched
/// from, while the count still stands for it.
double collectedPiecesWeight(int count, double pieceWeight, {double? from}) =>
    from != null && collectedPieceCount(from, pieceWeight) == count
    ? from
    : count * pieceWeight;
