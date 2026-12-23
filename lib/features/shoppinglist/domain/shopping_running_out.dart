import 'package:collection/collection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

/// The tiles of "Geht aus" from the [items] of the view shown and the
/// [suggestions] of the plans and the stock: what a meal from [today] on
/// needs, the earliest meal first, then what is used up, then what is nearly
/// empty. Each name stands once, whatever its brand, and not at all while it
/// is on the list.
List<ShoppingSuggestion> shoppingRunningOut(
  List<ShoppingListItem> items,
  List<ShoppingSuggestion> suggestions, {
  required DateTime today,
}) {
  String nameOf(String name) => shoppingProductOf(name, null).name;
  final firstDay = dateOnly(today);
  // A meal in the past needs nothing any more.
  final current = [
    for (final suggestion in suggestions)
      if (suggestion.plannedFor?.day.isBefore(firstDay) ?? false)
        suggestion.withoutPlan()
      else
        suggestion,
  ];
  final planned = [
    for (final suggestion in current)
      if (suggestion.plannedFor != null) suggestion,
  ];
  mergeSort(
    planned,
    compare: (a, b) {
      final first = a.plannedFor!;
      final second = b.plannedFor!;
      final byDay = first.day.compareTo(second.day);
      return byDay != 0
          ? byDay
          : MealType.sectionOrder
                .indexOf(first.mealType)
                .compareTo(MealType.sectionOrder.indexOf(second.mealType));
    },
  );
  // The names that have their place already.
  final taken = {
    for (final item in items)
      if (item.isOpen) nameOf(item.name),
  };
  return [
    for (final suggestion in [
      ...planned,
      ...current.where((suggestion) => suggestion.isOutOfStock),
      ...current.where((suggestion) => suggestion.isLowStock),
    ])
      if (taken.add(nameOf(suggestion.name))) suggestion,
  ];
}
