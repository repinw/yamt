import 'dart:math';

import 'package:collection/collection.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_stock_count.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// How far apart two amounts in g or ml may be and still be the same: what a
/// multiplication of decimals leaves over.
const _sameAmount = 1e-6;

/// The g or ml of one piece of [item], or null.
({double weight, InventoryAmountUnit unit})? collectedPieceWeight(
  InventoryItem item,
) => hasPieceWeight(item)
    ? (
        weight: item.servingQuantity!,
        unit: item.servingQuantityUnit == InventoryAmountUnit.milliliter.code
            ? InventoryAmountUnit.milliliter
            : InventoryAmountUnit.gram,
      )
    : null;

/// The unit in which [pack] can be eaten by weight: its own g or ml, or that
/// of its pieces. Null when the pack counts something without a weight.
InventoryAmountUnit? collectedStockUnit(InventoryItem pack) {
  if (!pack.usesAmountProgress) return null;
  return switch (pack.amountUnit!) {
    InventoryAmountUnit.gram => InventoryAmountUnit.gram,
    InventoryAmountUnit.milliliter => InventoryAmountUnit.milliliter,
    InventoryAmountUnit.piece => collectedPieceWeight(pack)?.unit,
  };
}

/// What is left of [pack] in the unit of [collectedStockUnit].
double? collectedStockLeft(InventoryItem pack) {
  if (collectedStockUnit(pack) == null) return null;
  if (pack.amountUnit != InventoryAmountUnit.piece) {
    return pack.availableAmount.toDouble();
  }
  return pack.availableAmount /
      pack.amountScale *
      collectedPieceWeight(pack)!.weight;
}

/// The most one eat takes of [packs]: an eat takes from one pack, as from
/// the Vorrat page.
double? collectedStockLimit(List<InventoryItem> packs) =>
    packs.map(collectedStockLeft).nonNulls.maxOrNull;

/// The pack [value] g or ml come from: the first one to eat that holds them,
/// else the one with the most.
InventoryItem collectedStockPack(List<InventoryItem> packs, double value) =>
    packs.firstWhereOrNull(
      (pack) => (collectedStockLeft(pack) ?? 0) >= value,
    ) ??
    maxBy(packs, (pack) => collectedStockLeft(pack) ?? 0)!;

/// The whole pieces that [value] g or ml make of the pack of [packs] they come
/// from (K24); null when that pack does not count pieces of a known weight, or
/// [value] is no whole number of them.
int? collectedEatenPieces(List<InventoryItem> packs, double value) {
  final pack = collectedStockPack(packs, value);
  final weight = collectedPieceWeight(pack)?.weight;
  if (pack.amountUnit != InventoryAmountUnit.piece || weight == null) {
    return null;
  }
  final pieces = (value / weight).round();
  return pieces > 0 && (value - pieces * weight).abs() < _sameAmount
      ? pieces
      : null;
}

/// What the plus takes of [packs] in the diary (K23), at most what is left in
/// the pack to eat from first, or null when the food cannot be taken by
/// weight, so its page has to ask.
CollectedMeasure? collectedStockPlus(List<InventoryItem> packs) {
  final pack = packs.firstWhereOrNull((p) => collectedStockUnit(p) != null);
  if (pack == null) return null;
  final serving = pack.servingQuantity;
  return CollectedMeasure(
    collectedPlusPortion([?serving], left: collectedStockLeft(pack)),
    collectedStockUnit(pack)!,
  );
}

/// The g or ml of an amount in [unit] as the diary counts it.
ConsumedUnit collectedConsumedUnit(InventoryAmountUnit? unit) =>
    unit == InventoryAmountUnit.milliliter
    ? ConsumedUnit.milliliters
    : ConsumedUnit.grams;

/// The eat request that takes [value] g or ml from [pack], on the day and
/// meal of [base]. The diary gets [value] exactly, the stock whole units, at
/// least one (S64). [packAmount] is the stock taken when the pack counts
/// something without a weight.
InventoryItemEatRequest collectedStockRequest(
  InventoryItem pack,
  double value, {
  required InventoryItemEatRequest base,
  int packAmount = 1,
}) {
  final unit = collectedStockUnit(pack);
  final consumed = unit ?? collectedPieceWeight(pack)?.unit;
  final isWeighed =
      unit != null && pack.amountUnit != InventoryAmountUnit.piece;
  final pieceWeight = collectedPieceWeight(pack)?.weight;
  final stockAmount = isWeighed
      ? value.round()
      : pack.amountUnit == InventoryAmountUnit.piece && pieceWeight != null
      ? (value / pieceWeight * pack.amountScale).round()
      : packAmount;
  // Else the stock amount says what was eaten.
  final isExact = !isWeighed || value != value.roundToDouble();
  return InventoryItemEatRequest(
    inventoryAmount: max(1, stockAmount),
    loggedAt: base.loggedAt,
    mealType: base.mealType,
    calorieAmount: isExact ? value : null,
    calorieUnit: isExact ? collectedConsumedUnit(consumed) : null,
    isPlan: base.isPlan,
    planDays: base.planDays,
  );
}

/// What the plus takes in the Vorrat (K33) of [item], a new pack of
/// [size]: one piece of a plain food, else one pack, also of a product
/// counted in pieces (S60). Null when the cook has to say how much (K36).
CollectedAmount? collectedVorratPlus(
  InventoryItem item,
  ProductSearchPackageSize? size,
) {
  final countsPieces = item.amountUnit == InventoryAmountUnit.piece;
  if (countsPieces && item.genericFood != null) {
    if (collectedPieceWeight(item) case final piece?) {
      return CollectedPieces(1, piece.weight, piece.unit);
    }
  }
  return countsPieces || size != null
      ? collectedPacksOf(item, 1, size: size)
      : null;
}

/// [count] new packs of [item] of [size]; a product counted in pieces names
/// the pieces of one pack too.
CollectedPacks collectedPacksOf(
  InventoryItem item,
  int count, {
  ProductSearchPackageSize? size,
}) {
  final pieces = item.amountUnit == InventoryAmountUnit.piece
      ? item.initialAmount ~/ item.amountScale ~/ max(1, item.quantity)
      : 0;
  return CollectedPacks(count, size: size, pieces: pieces > 1 ? pieces : null);
}

/// [item] as the Vorrat holds [amount] of it (K37).
InventoryItem collectedVorratItem(InventoryItem item, CollectedAmount amount) =>
    switch (amount) {
      CollectedPacks(:final count) =>
        item
            .withDerivedAmount(quantity: count, fallbackUnit: item.amountUnit)
            .copyWith(initialQuantity: count),
      CollectedPieces(:final count, :final pieceWeight) => stockItemWithPieces(
        item,
        count,
        pieceWeight.round(),
      ),
      CollectedMeasure(:final value, :final unit) => stockItemWithPackWeight(
        item,
        max(1, value.round()),
        unit,
      ),
      CollectedUnweighedPieces() => throw ArgumentError.value(
        amount,
        'amount',
        'Only the diary counts pieces without a weight.',
      ),
    };
