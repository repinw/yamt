import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';

ShoppingListItem _item(String name, {ShoppingStockLink? stock}) =>
    ShoppingListItem(
      id: name,
      name: name,
      normalizedName: name.toLowerCase(),
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
      stock: stock,
    );

void main() {
  group('shoppingItemImage', () {
    test('the current image of the item wins over the kept one', () {
      final item = _item('Milch', stock: (itemId: 'v1', imageUrl: 'old'));

      expect(shoppingItemImage(item, {'v1': 'new'}), 'new');
    });

    test('the kept image shows when the item is gone from the map', () {
      final item = _item('Milch', stock: (itemId: 'v1', imageUrl: 'old'));

      expect(shoppingItemImage(item, const {}), 'old');
      expect(shoppingItemImage(item, {'v2': 'other'}), 'old');
    });

    test('a link without any image gives null', () {
      final item = _item('Milch', stock: (itemId: 'v1', imageUrl: null));

      expect(shoppingItemImage(item, const {}), isNull);
    });

    test('the item image shows for a link that kept none', () {
      final item = _item('Milch', stock: (itemId: 'v1', imageUrl: null));

      expect(shoppingItemImage(item, {'v1': 'new'}), 'new');
    });

    test('an entry typed by hand gives null, whatever the map holds', () {
      expect(
        shoppingItemImage(_item('Milch'), {'Milch': 'x', 'v1': 'y'}),
        isNull,
      );
    });
  });

  group('shoppingItemsWithStockImages', () {
    test('sets the kept image to the current one, other entries stay the '
        'same instances', () {
      final tied = _item('Milch', stock: (itemId: 'v1', imageUrl: 'old'));
      final typed = _item('Brot');
      final other = _item('Eier', stock: (itemId: 'v2', imageUrl: 'e'));

      final next = shoppingItemsWithStockImages(
        [tied, typed, other],
        {'v1': 'new', 'v2': 'e'},
      )!;

      expect(next[0].stock, (itemId: 'v1', imageUrl: 'new'));
      expect(identical(next[1], typed), isTrue);
      expect(identical(next[2], other), isTrue);
    });

    test('a link without a kept image gets the current one', () {
      final tied = _item('Milch', stock: (itemId: 'v1', imageUrl: null));

      final next = shoppingItemsWithStockImages([tied], {'v1': 'new'})!;

      expect(next.single.stock, (itemId: 'v1', imageUrl: 'new'));
    });

    test('is null when nothing changes', () {
      final items = [
        _item('Milch', stock: (itemId: 'v1', imageUrl: 'same')),
        _item('Brot'),
      ];

      expect(shoppingItemsWithStockImages(items, {'v1': 'same'}), isNull);
      expect(shoppingItemsWithStockImages(items, const {}), isNull);
      expect(shoppingItemsWithStockImages(items, {'v9': 'x'}), isNull);
      expect(shoppingItemsWithStockImages(const [], {'v1': 'x'}), isNull);
    });

    test('an item gone from the map keeps its kept image', () {
      final items = [_item('Milch', stock: (itemId: 'v1', imageUrl: 'old'))];

      expect(shoppingItemsWithStockImages(items, {'v2': 'x'}), isNull);
    });
  });
}
