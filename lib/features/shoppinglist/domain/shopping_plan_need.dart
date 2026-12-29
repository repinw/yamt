import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// A food that a plan needs and the stock cannot cover, proposed by a
/// data-owning feature.
class ShoppingPlanNeed {
  /// Creates the need.
  const new({
    required this.name,
    required this.day,
    required this.mealType,
    required this.amount,
    required this.inMilliliters,
    required this.isPartial,
    this.brand,
    this.stock,
    this.recipe,
  });

  /// Product name.
  final String name;

  /// Optional brand.
  final String? brand;

  /// The Vorrat item the plan uses; null for a need with no Vorrat item.
  final ShoppingStockLink? stock;

  /// The name of the planned recipe; null for a plan of a food that is none.
  final String? recipe;

  /// The planned day.
  final DateTime day;

  /// The planned meal; null for a plan that belongs to no meal yet.
  final MealType? mealType;

  /// The amount to buy, in grams or, with [inMilliliters], milliliters;
  /// null when the plan names none, like "Salz".
  final double? amount;

  /// Whether [amount] counts milliliters.
  final bool inMilliliters;

  /// Whether the stock covers part of the plan, so [amount] is what is
  /// missing rather than the whole plan.
  final bool isPartial;
}

/// The needs of one meal on one day, or of the day's plans without a meal, in
/// plan order.
typedef ShoppingPlanNeedGroup = ({
  DateTime day,
  MealType? mealType,
  List<ShoppingPlanNeed> needs,
});
