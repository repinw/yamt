import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/application/inventory_low_stock_shopping_service.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';

final _now = DateTime(2026, 11, 25, 12);

/// A pack of 500 g with [left] g left, eaten from a minute ago.
InventoryItem _pack(
  String id,
  int left, {
  String name = 'Magerquark',
  String? brand,
}) => InventoryItem.create(
  id: id,
  name: name,
  brand: brand,
  entryDate: DateTime(2026, 11),
  storeName: 'Aldi',
  quantity: 1,
  initialAmount: 500,
  currentAmount: left,
  amountUnit: InventoryAmountUnit.gram,
  lastConsumedAt: _now.subtract(const Duration(minutes: 1)),
);

ShoppingListItem _listed(
  String name, {
  String? brand,
  bool isPrivate = false,
}) => ShoppingListItem(
  id: name,
  name: name,
  brand: brand,
  normalizedName: name.toLowerCase(),
  normalizedBrand: (brand ?? '').toLowerCase(),
  quantity: 1,
  estimatedUnitPrice: 0,
  isPrivate: isPrivate,
);

class _Harness {
  new({
    required List<InventoryItem> vorratAfter,
    List<ShoppingListItem> onList = const [],
  }) : vorrat = FakeInventoryItemRepository(vorratAfter),
       list = FakeShoppingListRepository(initialItems: onList) {
    container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(vorrat),
        shoppingListRepositoryProvider.overrideWithValue(list),
        clockProvider.overrideWithValue(() => _now),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(list.dispose);
  }

  final FakeInventoryItemRepository vorrat;
  final FakeShoppingListRepository list;
  late final ProviderContainer container;

  InventoryLowStockShoppingService get service =>
      container.read(inventoryLowStockShoppingServiceProvider);
}

void main() {
  group('shortageToAsk', () {
    test('asks when the eat took the food from above the mark to it', () async {
      // 325 g before, 200 g eaten, 125 g left.
      final h = _Harness(vorratAfter: [_pack('a', 125)]);

      expect(await h.service.shortageToAsk(_pack('a', 325), 200), isNotNull);
    });

    test('does not ask while the food stays above the mark', () async {
      final h = _Harness(vorratAfter: [_pack('a', 300)]);

      expect(await h.service.shortageToAsk(_pack('a', 500), 200), isNull);
    });

    test('does not ask again once the food was low before the eat', () async {
      // 125 g before, 50 g eaten: it was low already.
      final h = _Harness(vorratAfter: [_pack('a', 75)]);

      expect(await h.service.shortageToAsk(_pack('a', 125), 50), isNull);
    });

    test('asks when the eat used the Vorrat up and the item is gone', () async {
      final h = _Harness(vorratAfter: const []);

      expect(await h.service.shortageToAsk(_pack('a', 200), 200), isNotNull);
    });

    test('asks when the eat used the item up but it stays at zero', () async {
      final h = _Harness(vorratAfter: [_pack('a', 0)]);

      expect(await h.service.shortageToAsk(_pack('a', 200), 200), isNotNull);
    });

    test('counts all packs of the food together', () async {
      // Two opened packs: 120 g and 60 g before, 60 g eaten from the first.
      final low = _Harness(vorratAfter: [_pack('a', 60), _pack('b', 60)]);
      final notLow = _Harness(
        vorratAfter: [_pack('a', 100), _pack('b', 500), _pack('c', 500)],
      );

      expect(await low.service.shortageToAsk(_pack('a', 120), 60), isNotNull);
      expect(await notLow.service.shortageToAsk(_pack('a', 300), 200), isNull);
    });

    test('does not ask when the food is on the household list', () async {
      final h = _Harness(
        vorratAfter: [_pack('a', 125)],
        onList: [_listed('Magerquark')],
      );

      expect(await h.service.shortageToAsk(_pack('a', 325), 200), isNull);
    });

    test('does not ask when the food is on the list under another brand '
        '(shoppinglist K79, K84)', () async {
      final h = _Harness(
        vorratAfter: [_pack('a', 125, brand: 'Arla')],
        onList: [_listed('Magerquark', brand: 'Weihenstephan')],
      );

      expect(
        await h.service.shortageToAsk(_pack('a', 325, brand: 'Arla'), 200),
        isNull,
      );
    });

    test('asks when only the private list has the food', () async {
      final h = _Harness(
        vorratAfter: [_pack('a', 125)],
        onList: [_listed('Magerquark', isPrivate: true)],
      );

      expect(await h.service.shortageToAsk(_pack('a', 325), 200), isNotNull);
    });

    // Source: K6 in the inventory criteria (2026-12-02): eating straight into
    // the diary never asks.
    test('does not ask for an item that never was stock', () async {
      final eaten = _pack('a', 200).copyWith(neverStocked: true);
      final h = _Harness(
        vorratAfter: [_pack('a', 0).copyWith(neverStocked: true)],
      );

      expect(await h.service.shortageToAsk(eaten, 200), isNull);
    });

    test('does not ask when the item is gone and was never stock', () async {
      final h = _Harness(vorratAfter: const []);

      expect(
        await h.service.shortageToAsk(
          _pack('a', 200).copyWith(neverStocked: true),
          200,
        ),
        isNull,
      );
    });

    test('a failed read of the Vorrat throws', () async {
      final h = _Harness(vorratAfter: [_pack('a', 125)]);
      h.container.dispose();
      final failing = ProviderContainer(
        overrides: [
          inventoryItemRepositoryProvider.overrideWithValue(
            _UnreadableVorrat(),
          ),
          shoppingListRepositoryProvider.overrideWithValue(h.list),
          clockProvider.overrideWithValue(() => _now),
        ],
      );
      addTearDown(failing.dispose);

      await expectLater(
        failing
            .read(inventoryLowStockShoppingServiceProvider)
            .shortageToAsk(_pack('a', 325), 200),
        throwsStateError,
      );
    });
  });

  group('addToList', () {
    test('puts one of the food on the list by the name of the item', () async {
      final h = _Harness(vorratAfter: [_pack('a', 125, brand: 'Arla')]);

      await h.service.addToList(_pack('a', 125, brand: 'Arla'));

      final saved = h.list.savedItems.single;
      expect(
        (saved.name, saved.brand, saved.quantity),
        ('Magerquark', 'Arla', 1),
      );
      expect(saved.isOpen, isNotNull);
    });

    test('ties the entry to the item with its image (K89)', () async {
      final item = _pack('a', 125).copyWith(imageUrl: 'https://x.test/q.jpg');
      final h = _Harness(vorratAfter: [item]);

      await h.service.addToList(item);

      expect(h.list.savedItems.single.stock, (
        itemId: 'a',
        imageUrl: 'https://x.test/q.jpg',
      ));
    });

    test(
      'an item without an image gives a link without an image (K89)',
      () async {
        final h = _Harness(vorratAfter: [_pack('a', 125)]);

        await h.service.addToList(_pack('a', 125));

        expect(h.list.savedItems.single.stock, (itemId: 'a', imageUrl: null));
      },
    );

    test('a failed save throws', () async {
      final h = _Harness(vorratAfter: [_pack('a', 125)]);
      h.list.saveAllShouldFail = true;

      await expectLater(h.service.addToList(_pack('a', 125)), throwsStateError);
    });
  });
}

class _UnreadableVorrat extends FakeInventoryItemRepository {
  new() : super(const []);

  @override
  Future<List<InventoryItem>> readAll() => Future.error(StateError('offline'));
}
