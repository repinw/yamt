import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_schedule.dart';

ShoppingListItem _item({
  int quantity = 0,
  bool favorite = true,
  bool archived = true,
  bool done = false,
  int days = 7,
  DateTime? due,
}) => ShoppingListItem(
  id: 'milk',
  name: 'Milk',
  normalizedName: 'milk',
  normalizedBrand: '',
  quantity: quantity,
  estimatedUnitPrice: 2,
  isFavorite: favorite,
  isArchived: archived,
  isDone: done,
  repeatEveryDays: days,
  repeatQuantity: 2,
  nextDueDate: due ?? DateTime(2026, 9),
);

void main() {
  test('old JSON receives safe defaults', () {
    final old = ShoppingListItem.fromJson({
      'id': 'old',
      'name': 'Milk',
      'normalized_name': 'milk',
      'normalized_brand': '',
      'quantity': 1,
      'estimated_unit_price': 0,
      'is_done': false,
    });
    expect(old.isFavorite, isFalse);
    expect(old.isArchived, isFalse);
    expect(old.repeatEveryDays, 0);
    expect(old.nextDueDate, isNull);
  });
  test('favorite and recurrence metadata survives persistence', () {
    final item = _item();
    expect(ShoppingListItem.fromJson(item.toJson()).toJson(), item.toJson());
  });
  test('reactivates due product once without accumulating missed weeks', () {
    final next = renewDueShoppingItems([_item()], DateTime(2026, 9, 23))!;
    expect(next.single.quantity, 2);
    expect(next.single.isArchived, isFalse);
    expect(next.single.nextDueDate, DateTime(2026, 9, 29));
    expect(renewDueShoppingItems(next, DateTime(2026, 9, 23)), isNull);
  });
  test('keeps existing quantity instead of duplicating an open entry', () {
    final next = renewDueShoppingItems([
      _item(quantity: 5, archived: false),
    ], DateTime(2026, 9))!;
    expect(next.single.quantity, 5);
    expect(next.single.nextDueDate, DateTime(2026, 9, 8));
  });
  test('a due entry in the cart comes back with the schedule quantity', () {
    final next = renewDueShoppingItems([
      _item(quantity: 5, archived: false, done: true),
    ], DateTime(2026, 9))!;
    expect(next.single.isDone, isFalse);
    expect(next.single.quantity, 2);
  });
  test('removing a saved entry in the cart archives it as not done', () {
    final removed = removeShoppingItems([
      _item(quantity: 3, archived: false, done: true),
    ], (_) => true).single;
    expect(removed.isArchived, isTrue);
    expect(removed.isDone, isFalse);
  });
  test('removing a saved entry drops its note', () {
    final removed = removeShoppingItems([
      _item(quantity: 3, archived: false).copyWith(note: '2 Packungen'),
    ], (_) => true).single;
    expect(removed.note, isNull);
  });
  test('disabled and future schedules do not change list', () {
    expect(
      renewDueShoppingItems([
        _item(days: 0),
        _item(due: DateTime(2026, 10)),
      ], DateTime(2026, 9)),
      isNull,
    );
  });
  test(
    'removal retains favorites and schedules but deletes ordinary entries',
    () {
      for (final saved in [_item(days: 0), _item(favorite: false)]) {
        final removed = removeShoppingItems([saved], (_) => true).single;
        expect(removed.isArchived, isTrue);
        expect(removed.quantity, 0);
        expect(removed.isSaved, isTrue);
      }
      expect(
        removeShoppingItems([_item(favorite: false, days: 0)], (_) => true),
        isEmpty,
      );
    },
  );

  group('reAddSavedShoppingItem', () {
    final now = DateTime(2026, 12, 22, 10);

    ShoppingListItem saved({
      bool archived = false,
      bool done = false,
      int days = 0,
      int quantity = 3,
    }) => ShoppingListItem(
      id: 'milk',
      name: 'Milk',
      normalizedName: 'milk',
      normalizedBrand: '',
      quantity: quantity,
      estimatedUnitPrice: 2,
      isArchived: archived,
      isDone: done,
      repeatEveryDays: days,
      repeatQuantity: 2,
    );

    test('an open item stays unchanged', () {
      final open = saved();
      expect(reAddSavedShoppingItem(open, now: now, quantity: 9), same(open));
    });

    test('an archived item with a repeat returns with the repeat quantity', () {
      final back = reAddSavedShoppingItem(
        saved(archived: true, days: 7),
        now: now,
      );
      expect(back.quantity, 2);
      expect(back.isArchived, isFalse);
      expect(back.isDone, isFalse);
    });

    test('an archived item without a repeat returns with quantity 1', () {
      final back = reAddSavedShoppingItem(saved(archived: true), now: now);
      expect(back.quantity, 1);
      expect(back.isArchived, isFalse);
    });

    test('an explicit quantity wins', () {
      final back = reAddSavedShoppingItem(
        saved(archived: true, days: 7),
        now: now,
        quantity: 5,
      );
      expect(back.quantity, 5);
    });

    test('a bought item that is not archived comes back with quantity 1 (K117, '
        'K124)', () {
      final back = reAddSavedShoppingItem(saved(done: true), now: now);
      expect(back.quantity, 1);
      expect(back.addedAt, now);
      expect(back.isDone, isFalse);
      expect(back.isArchived, isFalse);
    });
  });
}
