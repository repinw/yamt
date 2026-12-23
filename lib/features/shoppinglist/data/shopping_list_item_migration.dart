import 'package:yamt/features/shoppinglist/domain/shopping_list_order.dart';

/// Temporary migration, added in 3.11.0: removed in 3.14.0. Rewrites a stored
/// shopping list item from before `is_done` into the shape with it.
///
/// Up to 3.10.0 a ticked-off entry was an entry with quantity zero that was
/// not archived, so the asked quantity is lost. Such an entry becomes done
/// with the quantity of its schedule, or one without a schedule. Every other
/// entry is not done. A document that has `is_done` is returned as it is.
Map<String, dynamic> migrateStoredShoppingListItem(Map<String, dynamic> json) {
  if (json.containsKey('is_done')) {
    return json;
  }
  final tickedOff = json['quantity'] == 0 && json['is_archived'] != true;
  if (!tickedOff) {
    return {...json, 'is_done': false};
  }
  final repeatEveryDays = json['repeat_every_days'];
  final repeatQuantity = json['repeat_quantity'];
  final scheduled = repeatEveryDays is num && repeatEveryDays > 0;
  return {
    ...json,
    'is_done': true,
    'quantity': scheduled && repeatQuantity is num && repeatQuantity >= 1
        ? repeatQuantity.toInt()
        : 1,
  };
}

/// Temporary migration, added in 3.12.0: removed in 3.15.0. Reads a stored
/// shopping list item from before the times of adding and ticking. The old
/// list stored no order, so all such entries count as added, and the ticked
/// ones as ticked, at [shoppingTimeBeforeUpdate]: open ones stand before
/// everything added since, ticked ones after everything ticked since, each
/// among themselves by name. A document that has `added_at` is returned as it
/// is.
///
/// The times are stored only with the next change of the list; the list is not
/// rewritten for them. Both fields stay optional also after 3.15.0: an entry
/// that cannot be read is skipped, and the next save would delete it.
Map<String, dynamic> migrateStoredShoppingListTimes(Map<String, dynamic> json) {
  if (json.containsKey('added_at')) {
    return json;
  }
  final before = shoppingTimeBeforeUpdate.toIso8601String();
  return {
    ...json,
    'added_at': before,
    'done_at': json['is_done'] == true ? before : null,
  };
}
