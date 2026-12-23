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

  group('shoppingStockImagesToStore', () {
    test('names only the entries whose kept image differs', () {
      final tied = _item('Milch', stock: (itemId: 'v1', imageUrl: 'old'));
      final typed = _item('Brot');
      final other = _item('Eier', stock: (itemId: 'v2', imageUrl: 'e'));

      final links = shoppingStockImagesToStore(
        [tied, typed, other],
        {'v1': 'new', 'v2': 'e'},
      );

      expect(links, {'Milch': (itemId: 'v1', imageUrl: 'new')});
    });

    test('a link without a kept image gets the current one', () {
      final tied = _item('Milch', stock: (itemId: 'v1', imageUrl: null));

      final links = shoppingStockImagesToStore([tied], {'v1': 'new'});

      expect(links, {'Milch': (itemId: 'v1', imageUrl: 'new')});
    });

    test('is empty when nothing changes', () {
      final items = [
        _item('Milch', stock: (itemId: 'v1', imageUrl: 'same')),
        _item('Brot'),
      ];

      expect(shoppingStockImagesToStore(items, {'v1': 'same'}), isEmpty);
      expect(shoppingStockImagesToStore(items, const {}), isEmpty);
      expect(shoppingStockImagesToStore(items, {'v9': 'x'}), isEmpty);
      expect(shoppingStockImagesToStore(const [], {'v1': 'x'}), isEmpty);
    });

    test('an item gone from the map keeps its kept image', () {
      final items = [_item('Milch', stock: (itemId: 'v1', imageUrl: 'old'))];

      expect(shoppingStockImagesToStore(items, {'v2': 'x'}), isEmpty);
    });
  });
}
