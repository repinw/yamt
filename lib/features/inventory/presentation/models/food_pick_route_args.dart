import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/presentation/models/prepared_meal_food_source.dart';

/// What the food pick (`AppRoutes.homeFoodPick`) for a meal food starts with:
/// the search for [query], the barcode scanner, or the AI ([source]).
class FoodPickRouteArgs {
  /// Creates the args.
  const new({
    required this.genericFoodOrder,
    this.source = PreparedMealFoodSource.search,
    this.query,
  });

  /// The order of the plain foods the search of a meal food asks for (#967):
  /// as eaten for "Kombinieren", as bought for an open line of a meal.
  final GenericFoodOrder genericFoodOrder;

  /// Where the pick starts.
  final PreparedMealFoodSource source;

  /// The text the search starts with.
  final String? query;
}
