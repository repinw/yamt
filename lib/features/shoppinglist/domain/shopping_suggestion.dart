import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';

/// A product proposed by a data-owning feature. Equal by value.
@immutable
class ShoppingSuggestion {
  /// Creates a shopping suggestion without coupling to inventory models.
  const new({
    required this.name,
    this.brand,
    this.isLowStock = false,
    this.isOutOfStock = false,
    this.plannedFor,
    this.stock,
    this.recipe,
  });

  /// Product name.
  final String name;

  /// Optional brand.
  final String? brand;

  /// Whether remaining stock is low.
  final bool isLowStock;

  /// Whether no stock remains.
  final bool isOutOfStock;

  /// The first planned meal that needs the product and the stock cannot
  /// cover; null for a suggestion from the stock alone.
  final ShoppingPlannedMeal? plannedFor;

  /// The Vorrat item the suggestion comes from; null when none does. Of
  /// several items of one product it is the one stocked last.
  final ShoppingStockLink? stock;

  /// The name of the recipe of [plannedFor]; null when the meal is none.
  final String? recipe;

  /// This suggestion as an entry that is not stored, for its tile and its
  /// sheet: on the private list with [isPrivate], with the recipe of its
  /// planned meal.
  ShoppingListItem asOffer({required bool isPrivate}) => ShoppingListItem(
    id: 'offer_${name}_${brand ?? ''}',
    name: name,
    brand: brand,
    plannedFor: plannedFor,
    stock: stock,
    recipes: [?recipe],
    normalizedName: name.toLowerCase(),
    normalizedBrand: brand?.toLowerCase() ?? '',
    quantity: 1,
    estimatedUnitPrice: 0,
    isArchived: true,
    isPrivate: isPrivate,
  );

  /// This suggestion as one from the stock alone.
  ShoppingSuggestion withoutPlan() => ShoppingSuggestion(
    name: name,
    brand: brand,
    isLowStock: isLowStock,
    isOutOfStock: isOutOfStock,
    stock: stock,
  );

  @override
  bool operator ==(Object other) =>
      other is ShoppingSuggestion &&
      other.name == name &&
      other.brand == brand &&
      other.isLowStock == isLowStock &&
      other.isOutOfStock == isOutOfStock &&
      other.plannedFor == plannedFor &&
      other.stock == stock &&
      other.recipe == recipe;

  @override
  int get hashCode => Object.hash(
    name,
    brand,
    isLowStock,
    isOutOfStock,
    plannedFor,
    stock,
    recipe,
  );
}

/// Suggestions as one immutable value, equal when the suggestions are, so
/// it can key a provider.
@immutable
class ShoppingSuggestionList {
  /// Holds a copy of [suggestions].
  new(List<ShoppingSuggestion> suggestions)
    : items = List.unmodifiable(suggestions);

  static const _equality = ListEquality<ShoppingSuggestion>();

  /// The suggestions, in order.
  final List<ShoppingSuggestion> items;

  @override
  bool operator ==(Object other) =>
      other is ShoppingSuggestionList && _equality.equals(other.items, items);

  @override
  int get hashCode => _equality.hash(items);
}
