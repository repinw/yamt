import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_addition.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';

const _addition = ShoppingListAddition();

ShoppingListItem _milk({
  required int quantity,
  bool isDone = false,
  bool isArchived = false,
}) => ShoppingListItem(
  id: 'milk',
  name: 'Milk',
  normalizedName: 'milk',
  normalizedBrand: '',
  quantity: quantity,
  estimatedUnitPrice: 0,
  isFavorite: isArchived,
  isDone: isDone,
  isArchived: isArchived,
);

ShoppingListItem _addTwoTo(ShoppingListItem current) => _addition
    .mergeAddedItem(
      previousItems: [current],
      input: _addition.parseAddItemInput(
        name: ' milk ',
        quantity: 2,
        estimatedUnitPrice: 0,
      )!,
      generatedId: 'new',
    )
    .single;

ShoppingListItem _named(String id, {String? brand, bool isDone = false}) =>
    ShoppingListItem(
      id: id,
      name: 'Milch',
      brand: brand,
      normalizedName: 'milch',
      normalizedBrand: brand?.toLowerCase() ?? '',
      quantity: 1,
      estimatedUnitPrice: 0,
      isDone: isDone,
    );

Map<String, int> _addMilch(List<ShoppingListItem> items, {String? brand}) => {
  for (final item in _addition.mergeAddedItem(
    previousItems: items,
    input: _addition.parseAddItemInput(
      name: 'Milch',
      brand: brand,
      quantity: 1,
      estimatedUnitPrice: 0,
    )!,
    generatedId: 'new',
  ))
    item.id: item.quantity,
};

void main() {
  group('mergeAddedItems', () {
    ShoppingListAddInput input(String name, int quantity) =>
        _addition.parseAddItemInput(
          name: name,
          quantity: quantity,
          estimatedUnitPrice: 0,
        )!;

    test('merges several additions into existing entries', () {
      final result = _addition.mergeAddedItems(
        [_milk(quantity: 1)],
        [input('milk', 2), input('Milk', 3)],
        now: DateTime(2026, 12, 22),
      );

      expect(result, hasLength(1));
      expect(result.single.quantity, 6);
    });

    test('gives every new entry its own id', () {
      final result = _addition.mergeAddedItems(const [], [
        input('Bread', 1),
        input('Eggs', 2),
      ], now: DateTime(2026, 12, 22));

      expect(result.map((i) => i.name), ['Bread', 'Eggs']);
      expect(result.map((i) => i.id).toSet(), hasLength(2));
    });
  });

  _stockMergeTests();
  test('among entries of the name, one still to buy is raised, not a '
      'ticked-off one', () {
    final result = _addMilch([
      _named('done', isDone: true),
      _named('open', brand: 'Alpro'),
    ]);

    expect(result, {'done': 1, 'open': 2});
  });

  test('when only ticked-off entries of the name exist, the first of the '
      'same brand comes back (K87)', () {
    final result = _addMilch([
      _named('a', isDone: true),
      _named('b', isDone: true),
    ]);

    expect(result, {'a': 1, 'b': 1});
    expect(
      _addMilch([
        _named('a', brand: 'Alpro', isDone: true),
        _named('b', isDone: true),
      ]),
      {'a': 1, 'b': 1},
    );
  });

  test('only a ticked-off entry of another brand: a new entry with the added '
      'brand, the old one untouched (K87)', () {
    final items = [_named('old', brand: 'Alpro', isDone: true)];
    final result = _addition.mergeAddedItem(
      previousItems: items,
      input: _addition.parseAddItemInput(
        name: 'Milch',
        brand: 'Weihenstephan',
        quantity: 1,
        estimatedUnitPrice: 0,
      )!,
      generatedId: 'new',
    );

    expect(result.length, 2);
    expect(result.first, items.first);
    expect(result.last.id, 'new');
    expect(result.last.brand, 'Weihenstephan');
    expect(result.last.isDone, isFalse);
  });

  test('another brand raises the open entry, which keeps its own price; '
      'equal brands take the added price (K87)', () {
    ShoppingListItem add(String? brand) => _addition
        .mergeAddedItem(
          previousItems: [
            _named('open', brand: 'Alpro').copyWith(estimatedUnitPrice: 1.5),
          ],
          input: _addition.parseAddItemInput(
            name: 'Milch',
            brand: brand,
            quantity: 1,
            estimatedUnitPrice: 2.5,
          )!,
          generatedId: 'new',
        )
        .single;

    final other = add('Weihenstephan');
    expect(
      (other.id, other.quantity, other.estimatedUnitPrice),
      ('open', 2, 1.5),
    );
    final same = add('alpro');
    expect((same.id, same.quantity, same.estimatedUnitPrice), ('open', 2, 2.5));
  });

  test('among open entries the same brand wins, else the first', () {
    final items = [_named('first'), _named('second', brand: 'Alpro')];

    expect(_addMilch(items, brand: 'alpro'), {'first': 1, 'second': 2});
    expect(_addMilch(items, brand: 'Andere'), {'first': 2, 'second': 1});
  });

  test('adding to an entry that is still to buy puts the quantity on top', () {
    final merged = _addTwoTo(_milk(quantity: 3));

    expect((merged.id, merged.quantity, merged.isDone), ('milk', 5, false));
  });

  test('adding to an entry in the cart brings it back with the new '
      'quantity alone', () {
    final merged = _addTwoTo(_milk(quantity: 3, isDone: true));

    expect((merged.id, merged.quantity, merged.isDone), ('milk', 2, false));
  });

  test('adding to an archived saved product puts it back on the list', () {
    final merged = _addTwoTo(_milk(quantity: 0, isArchived: true));

    expect(
      (merged.quantity, merged.isArchived, merged.isFavorite),
      (2, false, true),
    );
  });

  test('an entry in the cart comes back without its old note', () {
    final merged = _addTwoTo(
      _milk(quantity: 3, isDone: true).copyWith(note: 'laktosefrei'),
    );

    expect(merged.note, isNull);
  });

  test('an entry still to buy keeps its note when more is added', () {
    final merged = _addTwoTo(_milk(quantity: 3).copyWith(note: 'laktosefrei'));

    expect(merged.note, 'laktosefrei');
  });

  test('an entry in the cart comes back without its old planned meal', () {
    final merged = _addTwoTo(
      _milk(quantity: 3, isDone: true).copyWith(plannedFor: _thursdayBreakfast),
    );

    expect(merged.plannedFor, isNull);
  });

  test('a planned meal of the addition replaces the old one', () {
    final merged = _addition
        .mergeAddedItem(
          previousItems: [
            _milk(quantity: 1).copyWith(plannedFor: _thursdayBreakfast),
          ],
          input: _addition.parseAddItemInput(
            name: 'Milk',
            quantity: 1,
            estimatedUnitPrice: 0,
            plannedFor: (day: DateTime(2026, 11, 20), mealType: MealType.lunch),
          )!,
          generatedId: 'new',
        )
        .single;

    expect(merged.plannedFor, (
      day: DateTime(2026, 11, 20),
      mealType: MealType.lunch,
    ));
  });
}

ShoppingListItem _mergeStock(
  ShoppingListItem current,
  ShoppingStockLink? added,
) => _addition
    .mergeAddedItem(
      previousItems: [current],
      input: _addition.parseAddItemInput(
        name: 'Milk',
        quantity: 1,
        estimatedUnitPrice: 0,
        stock: added,
      )!,
      generatedId: 'new',
    )
    .single;

const ShoppingStockLink _linkWithImage = (
  itemId: 'v1',
  imageUrl: 'https://x.test/a.jpg',
);
const ShoppingStockLink _otherLinkWithImage = (
  itemId: 'v2',
  imageUrl: 'https://x.test/b.jpg',
);
const ShoppingStockLink _linkWithoutImage = (itemId: 'v3', imageUrl: null);

void _stockMergeTests() {
  group('the Vorrat link of a merged entry', () {
    test('an entry typed by hand takes the link and image of the addition', () {
      final merged = _mergeStock(_milk(quantity: 1), _linkWithImage);

      expect(merged.stock, _linkWithImage);
      expect(merged.quantity, 2);
    });

    test('an entry with a link but no image takes the addition link', () {
      final current = _milk(quantity: 1).copyWith(stock: _linkWithoutImage);

      expect(_mergeStock(current, _linkWithImage).stock, _linkWithImage);
    });

    test('K93: an entry with an image keeps link A when item B is put on '
        'again, and then follows the new image of A', () {
      final current = _milk(quantity: 1).copyWith(stock: _linkWithImage);

      final merged = _mergeStock(current, _otherLinkWithImage);

      expect(merged.stock, _linkWithImage);
      expect(
        shoppingItemImage(merged, {
          _linkWithImage.itemId: 'https://x.test/a-new.jpg',
        }),
        'https://x.test/a-new.jpg',
      );
    });

    test('an addition without a link leaves the entry as it is', () {
      expect(_mergeStock(_milk(quantity: 1), null).stock, isNull);
      final tied = _milk(quantity: 1).copyWith(stock: _linkWithImage);
      expect(_mergeStock(tied, null).stock, _linkWithImage);
    });

    test('an entry that comes back without an image takes the link', () {
      final done = _milk(quantity: 1, isDone: true);

      expect(_mergeStock(done, _linkWithImage).stock, _linkWithImage);
    });

    test('a new entry carries the link of the addition', () {
      final items = _addition.mergeAddedItem(
        previousItems: const [],
        input: _addition.parseAddItemInput(
          name: 'Milk',
          quantity: 1,
          estimatedUnitPrice: 0,
          stock: _linkWithImage,
        )!,
        generatedId: 'new',
      );

      expect(items.single.stock, _linkWithImage);
    });
  });
}

final ShoppingPlannedMeal _thursdayBreakfast = (
  day: DateTime(2026, 11, 19),
  mealType: MealType.breakfast,
);
