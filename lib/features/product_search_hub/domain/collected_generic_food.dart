import 'package:collection/collection.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// The g or ml of one piece of the plain [food] in the Vorrat (S22): its
/// medium piece, else its smallest counted one; null when it is not counted.
double? _pieceWeight(GenericFood food) {
  final counted = food.portions.where((portion) => portion.counted);
  return (counted.firstWhereOrNull((portion) => portion.id == 'medium') ??
          counted.firstOrNull)
      ?.amount;
}

/// What the plus takes in the diary of the plain [food] (K23, S41).
CollectedMeasure collectedGenericPortion(GenericFood food) => CollectedMeasure(
  collectedPlusPortion(food.portions.map((portion) => portion.amount)),
  food.unit,
);

/// What the plus takes in the Vorrat of the plain [food] (K33): one piece.
/// Null when it is not counted, so the cook says how much (K36).
CollectedPieces? collectedGenericPiece(GenericFood food) =>
    switch (_pieceWeight(food)) {
      final weight? => CollectedPieces(1, weight, food.unit),
      null => null,
    };

/// What one pack of [replaced] holds, as an amount of the plain [food] that
/// takes its place ("Produkt wechseln"); null when [replaced] names no
/// amount.
CollectedAmount? genericReplacementAmount(
  InventoryItem replaced,
  GenericFood food,
) {
  final parsed =
      const InventoryAmountParser().tryParse(
        rawWeight: replaced.weight,
        quantity: 1,
      ) ??
      switch (replaced.amountUnit) {
        final unit? => InventoryAmountParseResult(
          amount: replaced.initialAmount ~/ replaced.effectiveInitialQuantity,
          unit: unit,
          scale: replaced.amountScale,
        ),
        null => null,
      };
  if (parsed == null || parsed.amount <= 0) return null;
  final value = parsed.amount / parsed.scale;
  if (parsed.unit != InventoryAmountUnit.piece) {
    return CollectedMeasure(value, food.unit);
  }
  final count = value.round();
  if (_pieceWeight(food) case final weight?) {
    return CollectedPieces(count, weight, food.unit);
  }
  return switch (collectedPieceWeight(replaced)) {
    final piece? => CollectedMeasure(count * piece.weight, food.unit),
    null => null,
  };
}

/// The product of [amount], in pieces or g or ml, of the plain [food] under
/// [name], the name its row showed.
InventoryReceiptManualProductResult collectedGenericResult({
  required InventoryItem baseItem,
  required GenericFood food,
  required String name,
  required CollectedAmount amount,
  required InventoryReceiptManualProductAction action,
  InventoryItemEatRequest? eatRequest,
}) => genericFoodResult(
  baseItem: baseItem,
  food: food,
  name: name,
  amount: switch (amount) {
    CollectedPieces(:final count, :final pieceWeight) => GenericFoodPieces(
      count,
      pieceWeight,
    ),
    CollectedMeasure(:final value) => GenericFoodMeasure(value),
    CollectedPacks() => throw ArgumentError.value(
      amount,
      'amount',
      'A plain food has no packs',
    ),
  },
  action: action,
  eatRequest: eatRequest,
);

/// What saving [result] with the collected [amount] writes: a plain food is
/// built from that amount (#967), every other product stays as it is.
InventoryReceiptManualProductResult collectedResultToSave(
  InventoryReceiptManualProductResult result,
  CollectedAmount amount,
) {
  final food = result.item.asGenericFood;
  if (food == null || amount is CollectedPacks) return result;
  return collectedGenericResult(
    baseItem: result.item,
    food: food,
    name: result.item.name,
    amount: amount,
    action: result.action,
    eatRequest: result.eatRequest,
  );
}

/// What the Vorrat page of [item] collects: its packages of [size]. A plain
/// food has no package: it counts its pieces, or one amount in g or ml
/// (K34).
CollectedAmount collectedPageAmount(
  InventoryItem item,
  ProductSearchPackageSize? size,
) {
  final packs = CollectedPacks(item.quantity, size: size);
  if (item.genericFood == null) return packs;
  final unit = item.amountUnit;
  if (unit == null || item.initialAmount <= 0) return packs;
  final value = item.initialAmount / item.amountScale;
  if (unit == InventoryAmountUnit.piece) {
    final piece = collectedPieceWeight(item);
    return piece == null
        ? packs
        : CollectedPieces(value.round(), piece.weight, piece.unit);
  }
  return item.quantity == 1 ? CollectedMeasure(value, unit) : packs;
}
