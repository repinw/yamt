import 'package:collection/collection.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// The time that stands for "before the times were stored": earlier than any
/// time of adding or ticking since. An entry without a time counts as this.
final shoppingTimeBeforeUpdate = DateTime.utc(1970);

/// The entries of [items] that are on the list, in the order of adding, the
/// oldest first; entries added at the same time stand by name.
List<ShoppingListItem> openShoppingEntries(Iterable<ShoppingListItem> items) =>
    sortedShoppingEntries(
      items.where((item) => item.isOpen),
      time: (item) => item.addedAt ?? shoppingTimeBeforeUpdate,
    );

/// [entries] by [time], the oldest first unless [newestFirst]; entries of the
/// same time stand by name from A to Z, an umlaut like its base letter. The
/// keys are made once for each entry, not for each comparison.
List<ShoppingListItem> sortedShoppingEntries(
  Iterable<ShoppingListItem> entries, {
  required DateTime Function(ShoppingListItem) time,
  bool newestFirst = false,
}) {
  final keyed = [
    for (final entry in entries)
      (entry: entry, time: time(entry), name: _sortName(entry.name)),
  ];
  mergeSort(
    keyed,
    compare: (a, b) {
      final byTime = newestFirst
          ? b.time.compareTo(a.time)
          : a.time.compareTo(b.time);
      return byTime != 0 ? byTime : a.name.compareTo(b.name);
    },
  );
  return [for (final key in keyed) key.entry];
}

String _sortName(String name) => name
    .trim()
    .toLowerCase()
    .replaceAll('ä', 'a')
    .replaceAll('ö', 'o')
    .replaceAll('ü', 'u')
    .replaceAll('ß', 'ss');
