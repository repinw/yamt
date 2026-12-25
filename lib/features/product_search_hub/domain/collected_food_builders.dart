import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';

/// The collected food that saves [result] as a new product.
CollectedFood collectedNewFood(
  String key,
  InventoryReceiptManualProductResult result,
  CollectedAmount amount, {
  InventoryItemEatRequest? request,
}) => CollectedFood(
  key: key,
  name: result.item.name,
  brand: result.item.brand,
  imageUrl: result.item.imageUrl,
  nutrition: result.item.nutrition,
  amount: amount,
  source: CollectedNewFood(result),
  request: request,
);

/// The collected food that is eaten from one of the Vorrat [packs].
CollectedFood collectedStockFood(
  String key,
  List<InventoryItem> packs,
  CollectedAmount amount, {
  InventoryItemEatRequest? request,
}) => CollectedFood(
  key: key,
  name: packs.first.name,
  brand: packs.first.brand,
  imageUrl: packs.first.imageUrl,
  nutrition: packs.first.nutrition,
  amount: amount,
  source: CollectedStockFood(packs),
  request: request,
);

/// The portions the product of [item] names itself, in g or ml (K23).
List<double> collectedPortions(InventoryItem item) => [
  if (item.amountUnit != InventoryAmountUnit.piece) ?item.servingQuantity,
];

/// What [request] eats of [item]: g or ml, or pieces of an unknown weight.
CollectedAmount collectedRequestedAmount(
  InventoryItemEatRequest request,
  InventoryItem item,
) => countsUnweighedPieces(item, request)
    ? CollectedUnweighedPieces(request.portionCount!)
    : CollectedMeasure(
        request.calorieAmount ?? request.inventoryAmount.toDouble(),
        switch (request.calorieUnit) {
          ConsumedUnit.milliliters => InventoryAmountUnit.milliliter,
          ConsumedUnit.grams => InventoryAmountUnit.gram,
          null =>
            item.amountUnit == InventoryAmountUnit.milliliter
                ? InventoryAmountUnit.milliliter
                : InventoryAmountUnit.gram,
        },
      );
