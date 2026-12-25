import 'dart:math';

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

/// What the plus takes in the diary of the plain [food] (K23, S41).
CollectedMeasure collectedGenericPortion(GenericFood food) => CollectedMeasure(
  collectedPlusPortion(food.portions.map((portion) => portion.amount)),
  food.unit,
);

/// What the plus takes in the Vorrat of the plain [food] (K33): one piece.
/// Null when it is not counted, so the cook says how much (K36).
CollectedPieces? collectedGenericPiece(GenericFood food) =>
    switch (genericFoodCountedPiece(food.portions)?.amount) {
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
  if (genericFoodCountedPiece(food.portions)?.amount case final weight?) {
    return CollectedPieces(count, weight, food.unit);
  }
  return switch (collectedPieceWeight(replaced)) {
    final piece? => CollectedMeasure(count * piece.weight, food.unit),
    null => null,
  };
}

/// What "Produkt ersetzen" takes of the plain [food] without asking: what one
/// pack of the [replaced] food holds, else its smallest portion where there is
/// no stock to keep. Null when the cook says it, as the amount becomes the
/// stock: never a portion or a piece (S58, K73). A receipt line takes no
/// amount. [vorrat] is null while its foods are not read, [hasVorratError] says
/// that reading them failed.
CollectedAmount? productSearchReplacementAmount({
  required InventoryItem? replaced,
  required GenericFood food,
  required List<InventoryItem>? vorrat,
  required bool hasVorratError,
  required bool replacesProduct,
  required bool isReceiptLine,
}) {
  if (replaced == null) return collectedGenericPortion(food);
  // "Produkt ersetzen" takes no amount while the Vorrat cannot be read (S58).
  if (hasVorratError && vorrat == null && replacesProduct) return null;
  final amount = genericReplacementAmount(replaced, food);
  if (amount != null) return amount;
  // A Vorrat that cannot be read may hold it.
  final isStocked =
      vorrat?.any((item) => item.id == replaced.id) ?? !isReceiptLine;
  return isStocked ? null : collectedGenericPortion(food);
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
    // The stock takes whole units, at least one (S64).
    CollectedMeasure(:final value) => GenericFoodMeasure(max(1, value)),
    CollectedPacks() || CollectedUnweighedPieces() => throw ArgumentError.value(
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
/// (K34). A food [fromAiPage] has none either: that page counts grams (K52).
CollectedAmount collectedPageAmount(
  InventoryItem item,
  ProductSearchPackageSize? size, {
  bool fromAiPage = false,
}) {
  final packs = collectedPacksOf(item, item.quantity, size: size);
  if (item.genericFood == null && !fromAiPage) return packs;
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
