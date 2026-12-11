import 'dart:developer' show log;

import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_schedule.dart';

/// The household entries of [saved] and the private entries of [current].
/// Used when the private list could not be read: a list saved from such a
/// read holds no private entries, and [current] still knows them.
List<ShoppingListItem> keepPrivateEntries(
  List<ShoppingListItem> saved,
  List<ShoppingListItem> current,
) => [
  for (final item in saved)
    if (!item.isPrivate) item,
  for (final item in current)
    if (item.isPrivate) item,
];

/// Stores the entries that the first [snapshot] of a list build shows as
/// due, or all of them when [mayRewrite], through [writer]'s queue, and
/// returns the list the build shows. A save that ran since [savesAtStart]
/// is newer than [snapshot], so the work starts from it. A failed save
/// leaves [snapshot]. Nothing is stored when [mayStore] says no: the
/// start of [snapshot] was replaced or stopped, or got no stored list.
Future<List<ShoppingListItem>> renewStoredShoppingList({
  required ShoppingListWriter writer,
  required int savesAtStart,
  required List<ShoppingListItem> snapshot,
  required bool Function() mayStore,
  required DateTime now,
  required bool mayRewrite,
  required bool privateUnreadable,
}) async {
  try {
    return await writer.run((save) async {
      if (!mayStore()) return snapshot;
      final saved = writer.saves == savesAtStart ? null : writer.lastSaved;
      final base = saved == null
          ? snapshot
          : privateUnreadable
          ? keepPrivateEntries(saved, snapshot)
          : saved;
      final next =
          renewDueShoppingItems(base, now) ?? (mayRewrite ? base : null);
      return next != null && await save(next) ? next : base;
    });
  } on Object catch (error, stack) {
    logShoppingListFailure(error, stack);
    return snapshot;
  }
}

/// Logs a list change that failed.
void logShoppingListFailure(Object error, StackTrace stackTrace) => log(
  'Shopping list change failed.',
  name: 'ShoppingListController',
  error: error,
  stackTrace: stackTrace,
);
