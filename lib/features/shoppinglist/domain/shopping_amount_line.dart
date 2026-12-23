import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';

/// The amount of an entry: the `count` when it is more than one, and the
/// `note` that reads as an amount. Both null: there is nothing to show.
typedef ShoppingAmount = ({int? count, String? note});

/// What a row in the shop says under the name: the brand, the note that is no
/// amount, and the planned meal, each when there is one.
typedef ShoppingDetails = ({
  String? brand,
  String? note,
  ShoppingPlannedMeal? plannedFor,
});

final _startsWithNumber = RegExp(r'^[\d½¼¾⅓⅔]');

/// The longest note that still reads as an amount.
const _longestAmount = 9;

/// The amount of [entry], as its tile and its row show it.
ShoppingAmount shoppingAmountOf(ShoppingListItem entry) => (
  count: entry.quantity > 1 ? entry.quantity : null,
  note: _isAmount(entry.note) ? entry.note : null,
);

/// What the row of [entry] says under the name in the shop.
ShoppingDetails shoppingDetailsOf(ShoppingListItem entry) => (
  brand: entry.brand,
  note: _isAmount(entry.note) ? null : entry.note,
  plannedFor: entry.plannedFor,
);

/// Whether [note] starts with a number and is short, like "500 g".
bool _isAmount(String? note) =>
    note != null &&
    note.length <= _longestAmount &&
    _startsWithNumber.hasMatch(note);
