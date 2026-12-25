import 'dart:math';

import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/domain/inventory_stock_count.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_food_builders.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_generic_food.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

/// What the plus takes of [item], a found or recent product: in the diary its
/// smallest portion in [unit] (K23), in the Vorrat what [collectedVorratPlus]
/// says of its package, [size] or the one [item] names. Null when the cook
/// has to say how much (K36).
CollectedAmount? collectedPlusAmount(
  InventoryItem item, {
  required bool isDiary,
  required InventoryAmountUnit unit,
  ProductSearchPackageSize? size,
}) => isDiary
    ? CollectedMeasure(collectedPlusPortion(collectedPortions(item)), unit)
    : collectedVorratPlus(
        item,
        size ?? parseProductSearchPackageSize(item.weight),
      );

/// How a collected food goes into the diary.
sealed class CollectedEat {
  const new(this.request);

  /// What is eaten, and when.
  final InventoryItemEatRequest request;
}

/// Eaten from a pack of the Vorrat.
final class CollectedPackEat extends CollectedEat {
  /// Creates the eat of [pack].
  const new(this.pack, super.request);

  /// The pack the food comes from.
  final InventoryItem pack;
}

/// A new product that is saved as it is eaten.
final class CollectedProductEat extends CollectedEat {
  /// Creates the eat of [result], counted in [unit].
  const new(this.result, super.request, this.unit);

  /// The product to save.
  final InventoryReceiptManualProductResult result;

  /// The g or ml of the request.
  final InventoryAmountUnit unit;
}

/// How [food] goes into the diary on the day and meal of [when]. [asPlan]
/// plans it instead, on [planDays] when the cook picked some, of which
/// [when] is the first.
CollectedEat collectedEat(
  CollectedFood food, {
  required ({DateTime loggedAt, MealType mealType}) when,
  bool asPlan = false,
  List<DateTime> planDays = const [],
}) {
  InventoryItemEatRequest planned(InventoryItemEatRequest request) =>
      asPlan ? request.copyWith(isPlan: true, planDays: planDays) : request;

  final measure = food.amount;
  if (measure is CollectedUnweighedPieces) {
    return _unweighedEat(food, measure.count, when, planned);
  }
  if (measure is! CollectedMeasure) {
    throw StateError('The diary takes only eaten amounts: ${food.key}.');
  }
  final value = measure.value;
  // What the cook entered on the food's page, while the amount still is that.
  final entered = food.isAmountChanged ? null : food.request;
  switch (food.source) {
    case CollectedStockFood(:final packs) when entered != null:
      return CollectedPackEat(
        packs.first,
        planned(
          _request(
            when,
            entered.inventoryAmount,
            entered: entered,
            calorieAmount: entered.calorieAmount,
            calorieUnit: entered.calorieUnit,
          ),
        ),
      );
    case CollectedStockFood(:final packs):
      final pack = collectedStockPack(packs, value);
      return CollectedPackEat(
        pack,
        planned(
          collectedStockRequest(
            pack,
            value,
            base: _request(when, 1, chosen: food.request),
            packAmount: food.request?.inventoryAmount ?? 1,
          ),
        ),
      );
    case CollectedNewFood(:final result):
      // The stock takes whole units, the diary the exact amount (S64).
      final amount = max(1, value.round());
      final isExact = value != amount;
      return CollectedProductEat(
        collectedResultToSave(result, measure),
        planned(
          _request(
            when,
            amount,
            chosen: food.request,
            entered: entered,
            calorieAmount: isExact ? value : null,
            calorieUnit: isExact ? collectedConsumedUnit(measure.unit) : null,
          ),
        ),
        measure.unit,
      );
  }
}

/// The eat of [count] pieces of an unknown weight. Such an amount comes from
/// the food's page only, so its request is there; a changed count takes its
/// own pieces from the stock.
CollectedEat _unweighedEat(
  CollectedFood food,
  double count,
  ({DateTime loggedAt, MealType mealType}) when,
  InventoryItemEatRequest Function(InventoryItemEatRequest) planned,
) {
  final entered = food.request!;
  final pack = switch (food.source) {
    CollectedStockFood(:final packs) => packs.first,
    CollectedNewFood(:final result) => result.item,
  };
  final stock = food.isAmountChanged
      ? max(1, pieceStockAmount(pack, count))
      : entered.inventoryAmount;
  final request = planned(
    _request(
      when,
      stock,
      entered: entered,
      calorieAmount: entered.calorieAmount,
      calorieUnit: entered.calorieUnit,
      portionCount: count,
    ),
  );
  return switch (food.source) {
    CollectedStockFood(:final packs) => CollectedPackEat(packs.first, request),
    CollectedNewFood(:final result) => CollectedProductEat(
      result,
      request,
      InventoryAmountUnit.piece,
    ),
  };
}

/// The eat request on [when]: the plan of [chosen] stays a plan, and the
/// portion counted in [entered] stays with its name.
InventoryItemEatRequest _request(
  ({DateTime loggedAt, MealType mealType}) when,
  int inventoryAmount, {
  InventoryItemEatRequest? chosen,
  InventoryItemEatRequest? entered,
  double? calorieAmount,
  ConsumedUnit? calorieUnit,
  double? portionCount,
}) {
  final plan = chosen ?? entered;
  return InventoryItemEatRequest(
    inventoryAmount: inventoryAmount,
    loggedAt: when.loggedAt,
    mealType: when.mealType,
    calorieAmount: calorieAmount,
    calorieUnit: calorieUnit,
    portionBaseAmount: entered?.portionBaseAmount,
    portionBaseUnit: entered?.portionBaseUnit,
    portionCount: portionCount ?? entered?.portionCount,
    portionLabel: entered?.portionLabel,
    isPlan: plan?.isPlan ?? false,
  ).withCarriedDays(plan?.planDays ?? const []);
}
