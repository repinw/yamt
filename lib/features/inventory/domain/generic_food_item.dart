import 'package:collection/collection.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_item_product_snapshot.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';

/// How much of a plain food is taken.
sealed class GenericFoodAmount {
  const new();
}

/// An amount in grams or millilitres, the unit of the food.
final class GenericFoodMeasure extends GenericFoodAmount {
  /// Creates the amount.
  const new(this.value);

  /// The grams or millilitres.
  final double value;
}

/// An amount counted in pieces.
final class GenericFoodPieces extends GenericFoodAmount {
  /// Creates the amount.
  const new(this.count, this.pieceWeight);

  /// The number of pieces.
  final int count;

  /// What one piece holds, in the unit of the food.
  final double pieceWeight;
}

/// The result for [amount] of the plain [food], kept under [name], the name
/// its search row showed (#967).
///
/// [baseItem] carries the household and store context of the caller; its
/// product is replaced as a whole. The food has no brand, barcode or photo,
/// shares nothing and asks for no barcode.
InventoryReceiptManualProductResult genericFoodResult({
  required InventoryItem baseItem,
  required GenericFood food,
  required String name,
  required GenericFoodAmount amount,
  required InventoryReceiptManualProductAction action,
  InventoryItemEatRequest? eatRequest,
}) {
  final stock = switch (amount) {
    GenericFoodMeasure(:final value) => InventoryAmountParseResult(
      amount: value.round(),
      unit: food.unit,
    ),
    GenericFoodPieces(:final count) => InventoryAmountParseResult(
      amount: count * inventoryPieceAmountScale,
      unit: InventoryAmountUnit.piece,
      scale: inventoryPieceAmountScale,
    ),
  };
  final pieceWeight = switch (amount) {
    GenericFoodMeasure() => null,
    GenericFoodPieces(:final pieceWeight) => pieceWeight,
  };
  final shown = formatInventoryAmountValue(
    amount: stock.amount,
    unit: stock.unit,
    scale: stock.scale,
  );
  final item = baseItem
      .copyWith(
        globalFoodItemId: buildPendingGlobalFoodItemId(
          computeFoodFingerprint(name: name),
        ),
        productSnapshot: InventoryItemProductSnapshot(
          name: name,
          nutrition: food.nutrition,
          icon: ItemIcon.given(food.icon),
          servingQuantity: pieceWeight,
          servingQuantityUnit: pieceWeight == null ? null : food.unit.code,
          genericFood: SavedGenericFood(
            id: food.id,
            unit: food.unit,
            portions: food.portions,
          ),
        ),
        aiEstimated: false,
      )
      .withResolvedAmount(
        weight: '$shown ${stock.unit.code}',
        parsedAmount: stock,
        quantity: baseItem.quantity,
      );
  return InventoryReceiptManualProductResult(
    item: item,
    action: action,
    requiresGlobalPersistence: false,
    skipMissingBarcodePrompt: true,
    eatRequest: eatRequest,
  );
}

/// A package size and the weight of one piece of it, as a receipt line gets
/// them.
typedef ReceiptLineSize = ({
  String? packageSize,
  double? servingQuantity,
  String? servingQuantityUnit,
});

/// The size of a receipt line that holds the plain [food] (GF17).
///
/// The food has no package, so the amount of the pick plays no part.
/// [lineWeight], what the line says, wins. Without a weight the line counts in
/// pieces of the portion "medium", else of the smallest counted one, and
/// without a counted portion it has no size. A size in pieces brings the
/// weight of one piece.
ReceiptLineSize genericFoodReceiptSize({
  required SavedGenericFood food,
  required String? lineWeight,
}) {
  final counted = food.portions.where((portion) => portion.counted);
  final piece =
      counted.firstWhereOrNull((portion) => portion.id == 'medium') ??
      counted.firstOrNull;
  final said = const InventoryAmountParser().tryParse(
    rawWeight: lineWeight,
    quantity: 1,
  );
  final countsPieces = said == null
      ? piece != null
      : said.unit == InventoryAmountUnit.piece;
  return (
    packageSize: said == null && piece != null
        ? '1 ${InventoryAmountUnit.piece.code}'
        : lineWeight,
    servingQuantity: countsPieces ? piece?.amount : null,
    servingQuantityUnit: countsPieces && piece != null ? food.unit.code : null,
  );
}
