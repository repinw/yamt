import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/eat_nutrition.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';

/// How far apart two amounts in g or ml may be and still be the same: what a
/// multiplication of decimals leaves over.
const _sameAmount = 1e-6;

/// What saving a collected food writes.
sealed class CollectedSource {
  const new();
}

/// A food that is saved as a new product, as a single pick of it is.
///
/// Generic foods (#967) build their [result] from the amount when saved.
final class CollectedNewFood extends CollectedSource {
  /// Creates the source of [result].
  const new(this.result);

  /// The product to save.
  final InventoryReceiptManualProductResult result;
}

/// A food of the Vorrat that is eaten from one of its [packs] (S19).
final class CollectedStockFood extends CollectedSource {
  /// Creates the source of [packs], the one to eat from first.
  const new(this.packs);

  /// The stocked packs of the food.
  final List<InventoryItem> packs;
}

/// One food of the collection.
@immutable
class CollectedFood {
  /// Creates a collected food.
  const new({
    required this.key,
    required this.name,
    required this.amount,
    required this.source,
    this.brand,
    this.imageUrl,
    this.nutrition,
    this.request,
    this.isAmountChanged = false,
    this.rowName,
  });

  /// The food; the collection holds each key once.
  final String key;

  /// The product name, or the row name of a generic food (S29).
  final String name;

  /// The brand, if the food has one.
  final String? brand;

  /// The name of the search row that took the food; null without a row, as
  /// for an AI estimate.
  final String? rowName;

  /// The name the bar of the diary says (S89).
  String get barName => rowName ?? name;

  /// The product picture.
  final String? imageUrl;

  /// The values per 100 g or ml.
  final GlobalFoodNutrition? nutrition;

  /// How much of it.
  final CollectedAmount amount;

  /// What saving writes.
  final CollectedSource source;

  /// The eat request the cook entered on the page of this food, if any.
  final InventoryItemEatRequest? request;

  /// Whether the cook changed the amount afterwards, so [request] no longer
  /// says how much.
  final bool isAmountChanged;

  /// The same food with [next] as its amount.
  CollectedFood withAmount(CollectedAmount next) => CollectedFood(
    key: key,
    name: name,
    brand: brand,
    imageUrl: imageUrl,
    nutrition: nutrition,
    amount: next,
    source: source,
    request: request,
    isAmountChanged: true,
    rowName: rowName,
  );

  /// The same food, taken by the row named [next].
  CollectedFood named(String next) => CollectedFood(
    key: key,
    name: name,
    brand: brand,
    imageUrl: imageUrl,
    nutrition: nutrition,
    amount: amount,
    source: source,
    request: request,
    isAmountChanged: isAmountChanged,
    rowName: next,
  );

  /// The g or ml this food adds to the diary; null for packs and pieces.
  double? get measure => switch (amount) {
    CollectedMeasure(:final value) => value,
    _ => null,
  };

  /// The whole pieces the amount makes, when it comes from a pack of the
  /// Vorrat that counts pieces of a known weight (K24); else null.
  int? get eatenPieces {
    final source = this.source;
    final value = measure;
    if (source is! CollectedStockFood || value == null) return null;
    final pack = collectedStockPack(source.packs, value);
    final weight = collectedPieceWeight(pack)?.weight;
    if (pack.amountUnit != InventoryAmountUnit.piece || weight == null) {
      return null;
    }
    final pieces = (value / weight).round();
    return pieces > 0 && (value - pieces * weight).abs() < _sameAmount
        ? pieces
        : null;
  }

  /// The kcal of the amount, unrounded.
  double? get kcal => _ofAmount(nutrition?.per100Kcal);

  /// The fat of the amount.
  double? get fat => _ofAmount(nutrition?.per100Fat);

  /// The carbs of the amount.
  double? get carbs => _ofAmount(nutrition?.per100Carbs);

  /// The protein of the amount.
  double? get protein => _ofAmount(nutrition?.per100Protein);

  /// This food in the sum of a meal, at its amount. As on the page of a meal,
  /// an empty amount lists no values.
  EatMealFood get mealFood {
    final values = nutrition;
    final value = measure ?? 0;
    return (
      eaten: values == null || value <= 0
          ? const NutritionFacts()
          : EatNutrition.fromPer100(values, value).eaten,
      amount: value,
      unit: collectedConsumedUnit(switch (amount) {
        CollectedMeasure(:final unit) => unit,
        _ => null,
      }),
    );
  }

  double? _ofAmount(double? per100) {
    final value = measure;
    return per100 == null || value == null ? null : per100 * value / 100;
  }

  /// The most the Vorrat gives of this food, in g or ml; null without a
  /// limit.
  double? get stockLimit => switch (source) {
    CollectedStockFood(:final packs) => collectedStockLimit(packs),
    CollectedNewFood() => null,
  };

  /// Whether the amount is more than the Vorrat holds (S21).
  bool get isOverStock {
    final limit = stockLimit;
    final value = measure;
    return limit != null && value != null && value > limit;
  }

  /// Whether the food can be saved.
  bool get isReady => !amount.isEmpty && !isOverStock;
}

/// The sum of [value] over [foods], from the exact values; null when no food
/// has one.
double? collectedSum(
  Iterable<CollectedFood> foods,
  double? Function(CollectedFood food) value,
) {
  final values = foods.map(value).nonNulls;
  return values.isEmpty ? null : values.sum;
}
