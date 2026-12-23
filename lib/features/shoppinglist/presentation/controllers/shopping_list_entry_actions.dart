import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_favorites.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_addition.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_schedule.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_scope.dart';

/// The changes to one stored entry of the list: quantity, tick, note,
/// favorite, schedule and the way onto and off the list. The list controller
/// saves them through its queue.
mixin ShoppingListEntryActions {
  /// The time of the app.
  @protected
  DateTime now();

  /// Saves what [change] makes of the list; null from [change] means there is
  /// nothing to save. [isAddition] tells that the user put something on the
  /// list. Returns whether that worked.
  @protected
  Future<bool> mutate(
    List<ShoppingListItem>? Function(List<ShoppingListItem> items) change, {
    bool isAddition = false,
  });

  /// Removes a list entry while retaining favorite and schedule settings.
  /// An entry that was ticked off is gone for good, unless it is saved.
  Future<bool> removeItem(String id) =>
      mutate((items) => removeShoppingItems(items, (item) => item.id == id));

  /// Deletes every ticked entry of the name of the entry [id] on the lists
  /// [view] shows, which its one tile stands for, so that no older one shows
  /// in its place. Open entries stay, and a favorite or a schedule stays
  /// saved.
  Future<bool> removeTicked(String id, {required ShoppingListScope view}) =>
      mutate((items) {
        final entry = items.firstWhereOrNull((item) => item.id == id);
        if (entry == null) return null;
        final product = shoppingProductOf(entry.name, null);
        return removeShoppingItems(
          items,
          (item) =>
              item.isInCart &&
              view.shows(item) &&
              shoppingEntryMatches(shoppingProductOf(item.name, null), product),
        );
      });

  /// Increases the requested quantity.
  Future<bool> incrementQuantity(String id) => _update(
    id,
    (item) => item.copyWith(quantity: item.quantity + 1, isArchived: false),
  );

  /// Reduces the requested quantity, down to one.
  Future<bool> decrementQuantity(String id) => _update(
    id,
    (item) => item.copyWith(quantity: (item.quantity - 1).clamp(1, 999999)),
  );

  /// Ticks an entry off or takes the tick back. It keeps everything, also its
  /// place among the open entries.
  Future<bool> setDone(String id, {required bool done}) => _update(
    id,
    (item) => item.copyWith(isDone: done, doneAt: done ? now() : null),
  );

  /// Stores [note] on the entry; an empty one removes the note. An entry that
  /// is off the list by now keeps what it has.
  Future<bool> setNote(String id, String note) {
    final text = note.trim();
    return mutate((items) {
      final entry = items.firstWhereOrNull((item) => item.id == id);
      if (entry == null || entry.isArchived || (entry.note ?? '') == text) {
        return null;
      }
      final next = entry.copyWith(note: text, clearNote: text.isEmpty);
      return [
        for (final item in items)
          if (item.id == id) next else item,
      ];
    });
  }

  /// Toggles persistence in the favorites section.
  Future<bool> toggleFavorite(String id) =>
      _update(id, (item) => item.copyWith(isFavorite: !item.isFavorite));

  /// Saves a product that is offered but not stored as a favorite, without
  /// putting it on the list.
  Future<bool> saveAsFavorite(ShoppingListItem product) => mutate(
    (items) => shoppingItemsWithFavorite(items, product, newId: _uuid.v4()),
  );

  /// Configures recurrence; zero disables it.
  Future<bool> setSchedule(
    String id, {
    required int days,
    required int quantity,
    DateTime? firstDue,
  }) {
    if (days < 0 || days > 365 || quantity < 1 || quantity > 999) {
      return Future.value(false);
    }
    return _update(
      id,
      (item) => configureShoppingSchedule(
        item,
        days: days,
        quantity: quantity,
        firstDue: firstDue,
        now: now(),
      ),
    );
  }

  /// Brings the saved or ticked [entry] back onto its list, fresh, without
  /// duplicating an open one: with [quantity] when given, else with the one of
  /// its schedule, else one. When [entry] is no longer stored, as another
  /// member deleted it, its product is added anew.
  Future<bool> addSavedItem(ShoppingListItem entry, {int? quantity}) => mutate((
    items,
  ) {
    if (items.any((item) => item.id == entry.id)) {
      return [
        for (final item in items)
          if (item.id == entry.id)
            reAddSavedShoppingItem(item, quantity: quantity, now: now())
          else
            item,
      ];
    }
    const addition = ShoppingListAddition();
    final input = addition.parseAddItemInput(
      name: entry.name,
      brand: entry.brand,
      stock: entry.stock,
      icon: entry.icon,
      quantity: quantity ?? reAddSavedShoppingItem(entry, now: now()).quantity,
      estimatedUnitPrice: entry.estimatedUnitPrice,
      isPrivate: entry.isPrivate,
    );
    if (input == null) return null;
    return addition.mergeAddedItems(items, [input], now: now());
  }, isAddition: true);

  static const _uuid = Uuid();

  Future<bool> _update(
    String id,
    ShoppingListItem Function(ShoppingListItem) update,
  ) => mutate((items) {
    if (!items.any((item) => item.id == id)) return null;
    return [
      for (final item in items)
        if (item.id == id) update(item) else item,
    ];
  });
}
