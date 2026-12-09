import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/inventory_shopping_suggestions.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/fake_vorrat_lists.dart';

InventoryItem _item(
  String id,
  String name, {
  String? brand,
  String? imageUrl,
  int quantity = 1,
  DateTime? entryDate,
}) => InventoryItem.create(
  id: id,
  name: name,
  brand: brand,
  imageUrl: imageUrl,
  entryDate: entryDate ?? DateTime(2026, 12, 2),
  storeName: 'Aldi',
  quantity: quantity,
);

ProviderContainer _containerOn(Stream<List<InventoryItem>> source) {
  final container = ProviderContainer(
    overrides: [
      inventoryItemsProvider.overrideWith(() => FakeInventoryItems(source)),
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(inventoryShoppingImagesProvider, (_, _) {})
    ..listen(inventoryItemsProvider, (_, _) {});
  return container;
}

Future<Map<String, String>> _images(List<InventoryItem> items) async {
  final container = _containerOn(Stream.value(items));
  await container.read(inventoryItemsProvider.future);
  final images = container.read(inventoryShoppingImagesProvider);
  return images;
}

void main() {
  test('each item gives its image by its id, also two of one food', () async {
    final images = await _images([
      _item('a', 'Milch', brand: 'Arla', imageUrl: 'https://x.test/a.jpg'),
      _item('b', 'Milch', brand: 'Arla', imageUrl: 'https://x.test/b.jpg'),
      _item('c', 'Brot', imageUrl: 'https://x.test/c.jpg'),
    ]);

    expect(images, {
      'a': 'https://x.test/a.jpg',
      'b': 'https://x.test/b.jpg',
      'c': 'https://x.test/c.jpg',
    });
  });

  test('used-up items still give their image', () async {
    final images = await _images([
      _item('a', 'Milch', imageUrl: 'https://x.test/m.jpg', quantity: 0),
    ]);

    expect(images, {'a': 'https://x.test/m.jpg'});
  });

  test('blank or missing images are left out', () async {
    final images = await _images([
      _item('a', 'Milch', imageUrl: ''),
      _item('b', 'Brot', imageUrl: '   '),
      _item('c', 'Eier'),
      _item('d', 'Salz', imageUrl: 'https://x.test/s.jpg'),
    ]);

    expect(images, {'d': 'https://x.test/s.jpg'});
  });

  test('the last images stay when the stock fails to reload', () async {
    final source = StreamController<List<InventoryItem>>();
    addTearDown(source.close);
    final container = _containerOn(source.stream);
    source.add([_item('a', 'Milch', imageUrl: 'https://x.test/m.jpg')]);
    await container.read(inventoryItemsProvider.future);

    source.addError(StateError('offline'));
    await Future<void>.delayed(Duration.zero);

    expect(container.read(inventoryItemsProvider).hasError, isTrue);
    expect(container.read(inventoryShoppingImagesProvider), {
      'a': 'https://x.test/m.jpg',
    });
  });

  test('a later image of the item replaces the earlier one', () async {
    final source = StreamController<List<InventoryItem>>();
    addTearDown(source.close);
    final container = _containerOn(source.stream);
    source.add([_item('a', 'Milch', imageUrl: 'https://x.test/old.jpg')]);
    await container.read(inventoryItemsProvider.future);

    source.add([_item('a', 'Milch', imageUrl: 'https://x.test/new.jpg')]);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(inventoryShoppingImagesProvider), {
      'a': 'https://x.test/new.jpg',
    });
  });
}
