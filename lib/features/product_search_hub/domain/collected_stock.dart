import 'package:collection/collection.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_stock_count.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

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

/// The eat request that takes [value] g or ml from [pack], on the day and
/// meal of [base]. [packAmount] is the stock taken when the pack counts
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
  return InventoryItemEatRequest(
    inventoryAmount: stockAmount,
    loggedAt: base.loggedAt,
    mealType: base.mealType,
    calorieAmount: isWeighed ? null : value,
    calorieUnit: isWeighed
        ? null
        : consumed == InventoryAmountUnit.milliliter
        ? ConsumedUnit.milliliters
        : ConsumedUnit.grams,
    isPlan: base.isPlan,
    planDays: base.planDays,
  );
}

/// What the plus takes in the Vorrat (K33) of [item], a new pack of
/// [size]: one piece, or one pack. Null when the cook has to say how much
/// (K36).
CollectedAmount? collectedVorratPlus(
  InventoryItem item,
  ProductSearchPackageSize? size,
) {
  if (item.amountUnit == InventoryAmountUnit.piece) {
    final piece = collectedPieceWeight(item);
    return piece == null
        ? const CollectedPacks(1)
        : CollectedPieces(1, piece.weight, piece.unit);
  }
  return size == null ? null : CollectedPacks(1, size: size);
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
        value.round(),
        unit,
      ),
    };
