import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_replenishment.dart';

final _now = DateTime(2026, 9, 7, 12);
InventoryItem _item(
  String id, {
  String name = 'Milk',
  String? receipt,
  String? brand = 'Farm',
  int quantity = 1,
  int initialQuantity = 1,
  int remaining = 1000,
  int initial = 1000,
  int daysAgo = 1,
  bool deposit = false,
  String? imageUrl,
}) => InventoryItem.create(
  id: id,
  name: name,
  brand: brand,
  entryDate: DateTime(_now.year, _now.month, _now.day - daysAgo, _now.hour),
  storeName: 'Store',
  quantity: quantity,
  initialQuantity: initialQuantity,
  initialAmount: initial,
  currentAmount: remaining,
  amountUnit: InventoryAmountUnit.milliliter,
  receiptId: receipt,
  isDeposit: deposit,
  imageUrl: imageUrl,
);

void main() {
  group('stockedLast (K89)', () {
    test('is the pack with the latest entry date of the food', () {
      final result = inventoryReplenishment([
        _item('old', daysAgo: 10, remaining: 0, imageUrl: 'old.jpg'),
        _item('new', daysAgo: 2, remaining: 0, imageUrl: 'new.jpg'),
        _item('older', daysAgo: 20, remaining: 0),
      ], _now).single;

      expect(result.stockedLast.id, 'new');
    });

    test('counts a used-up pack and packs of another brand', () {
      final result = inventoryReplenishment([
        _item('full', daysAgo: 10),
        _item('gone', remaining: 0, brand: 'Other'),
      ], _now);

      expect(result, isEmpty, reason: 'a full pack covers the used-up one');
      final low = inventoryReplenishment([
        _item('a', daysAgo: 10, remaining: 0),
        _item('b', remaining: 0, brand: 'Other'),
      ], _now).single;
      expect(low.stockedLast.id, 'b');
    });

    test('of one pack is that pack', () {
      final result = inventoryReplenishment([
        _item('only', remaining: 0),
      ], _now).single;

      expect(result.stockedLast.id, 'only');
    });
  });

  test(
    'counts distinct receipts, not duplicate rows or package quantities',
    () {
      final results = inventoryReplenishment([
        _item('1', receipt: 'a'),
        _item('2', receipt: 'a'),
        _item('3', receipt: 'b', name: ' MILK '),
      ], _now);
      expect(results.single.purchaseCount, 2);
      expect(results.single.isLowStock, isFalse);
    },
  );
  test('manual stock additions are not evidence of purchases', () {
    expect(inventoryReplenishment([_item('1'), _item('2')], _now), isEmpty);
  });
  test('low stock includes partial and depleted recent products', () {
    for (final remaining in [0, 250]) {
      expect(
        inventoryReplenishment([
          _item('1', remaining: remaining),
        ], _now).single.isLowStock,
        isTrue,
      );
    }
    expect(inventoryReplenishment([_item('1', remaining: 251)], _now), isEmpty);
  });
  test('distinguishes empty stock from a small remaining amount', () {
    final empty = inventoryReplenishment([
      _item('1', remaining: 0),
    ], _now).single;
    final low = inventoryReplenishment([
      _item('2', remaining: 100),
    ], _now).single;
    expect(empty.isOutOfStock, isTrue);
    expect(low.isOutOfStock, isFalse);
    expect(low.isLowStock, isTrue);
  });

  test('a full second batch prevents a false low-stock suggestion', () {
    expect(
      inventoryReplenishment([_item('1', remaining: 50), _item('2')], _now),
      isEmpty,
    );
  });
  test('a stocked base product covers a depleted named variant', () {
    expect(
      inventoryReplenishment([
        _item('1', name: 'Eiweißbrot - Proteinkorn', remaining: 0),
        _item('2', name: 'Eiweißbrot'),
      ], _now),
      isEmpty,
    );
  });
  test('a matching stocked variant removes the out-of-stock reason', () {
    final result = inventoryReplenishment([
      _item('1', name: 'Eiweißbrot - Proteinkorn', receipt: 'a', remaining: 0),
      _item('2', name: 'EIWEISSBROT', receipt: 'b', daysAgo: 2),
    ], _now).single;
    expect(result.purchaseCount, 2);
    expect(result.isLowStock, isFalse);
    expect(result.isOutOfStock, isFalse);
  });
  test('aggregates pack equivalents across different pack sizes', () {
    expect(
      inventoryReplenishment([
        _item('1', initial: 500, remaining: 100),
        _item('2', initial: 2000, remaining: 200),
      ], _now),
      isEmpty,
    );
  });
  test('a multi-pack uses all original packages for remaining pack count', () {
    expect(
      inventoryReplenishment([
        _item('1', initial: 4000, remaining: 500, initialQuantity: 4),
      ], _now),
      isEmpty,
    );
  });
  // Source: K76 in lib/features/shoppinglist/CRITERIA.md (phone findings of
  // the user 2026-11-25): one food, whatever the brand of its packs.
  test('packs of two brands are one food: their receipts add up', () {
    final results = inventoryReplenishment([
      _item('1', receipt: 'a'),
      _item('2', receipt: 'b', brand: 'Other'),
    ], _now);

    expect(results, hasLength(1));
    expect(results.single.purchaseCount, 2);
  });

  test('excludes deposits, future and stale history', () {
    expect(
      inventoryReplenishment([
        _item('1', receipt: 'a'),
        _item('3', receipt: 'c', daysAgo: 181),
        _item('4', receipt: 'd', daysAgo: -1),
        _item('5', receipt: 'e', remaining: 0, deposit: true),
      ], _now),
      isEmpty,
    );
    expect(
      inventoryReplenishment([_item('6', remaining: 0, daysAgo: 61)], _now),
      isEmpty,
    );
  });

  group('one food of several brands (K76)', () {
    // A pack of 1000 ml with [remaining] ml left, low when little is left.
    InventoryItem pack(
      String id,
      int remaining, {
      String? brand,
      String? receipt,
    }) => _item(id, brand: brand, remaining: remaining, receipt: receipt);

    test('the item carries the brand only when all its packs have it', () {
      final same = inventoryReplenishment([
        pack('1', 100, brand: 'Arla'),
        pack('2', 0, brand: 'arla'),
      ], _now);
      final mixed = inventoryReplenishment([
        pack('1', 100, brand: 'Arla'),
        pack('2', 0, brand: 'Weihenstephan'),
      ], _now);
      final none = inventoryReplenishment([pack('1', 100), pack('2', 0)], _now);
      final someWithout = inventoryReplenishment([
        pack('1', 100, brand: 'Arla'),
        pack('2', 0),
      ], _now);

      expect(same.single.brand, 'Arla');
      expect(mixed.single.brand, isNull);
      expect(none.single.brand, isNull);
      expect(someWithout.single.brand, isNull);
    });

    test('a receipt with two brands counts once', () {
      final results = inventoryReplenishment([
        pack('1', 100, brand: 'Arla', receipt: 'x'),
        pack('2', 0, brand: 'Weihenstephan', receipt: 'x'),
      ], _now);

      expect(results.single.purchaseCount, 1);
    });

    // Not decided in K76; the rule is the coordinator's proposal, built by
    // the building session and not yet confirmed by the user: used up only
    // when no pack of any brand has stock.
    test('used up only when no pack of any brand has stock', () {
      final allEmpty = inventoryReplenishment([
        pack('1', 0, brand: 'Arla'),
        pack('2', 0, brand: 'Weihenstephan'),
      ], _now);
      final oneLow = inventoryReplenishment([
        pack('1', 0, brand: 'Arla'),
        pack('2', 100, brand: 'Weihenstephan'),
      ], _now);

      expect(allEmpty.single.isOutOfStock, isTrue);
      expect(oneLow.single.isOutOfStock, isFalse);
      expect(oneLow.single.isLowStock, isTrue);
    });

    test('a full pack of another brand covers a used up one', () {
      final results = inventoryReplenishment([
        pack('1', 0, brand: 'Arla'),
        pack('2', 1000, brand: 'Weihenstephan'),
      ], _now);

      expect(results, isEmpty);
    });
  });
  test('prioritizes low stock before purchase frequency', () {
    final results = inventoryReplenishment([
      _item('1', receipt: 'a'),
      _item('2', receipt: 'b'),
      _item('3', name: 'Bread', remaining: 100),
    ], _now);
    expect(results.map((item) => item.name), ['Bread', 'Milk']);
  });

  group('isInventoryFoodLow (K4)', () {
    // Packs of 500 g of one food, with [left] g left in each.
    InventoryItem pack(
      String id,
      int left, {
      String name = 'Magerquark',
      String? brand,
    }) => _item(id, name: name, brand: brand, initial: 500, remaining: left);

    bool isLow(List<InventoryItem> items, [InventoryItem? of]) =>
        isInventoryFoodLow(items, of ?? items.first, _now);

    test('a quarter of one pack is low, a little more is not', () {
      expect(isLow([pack('a', 125)]), isTrue);
      expect(isLow([pack('a', 100)]), isTrue);
      expect(isLow([pack('a', 126)]), isFalse);
      expect(isLow([pack('a', 300)]), isFalse);
    });

    test('an empty pack is low', () {
      expect(isLow([pack('a', 0)]), isTrue);
    });

    test('a food without any pack in the Vorrat is low', () {
      final eaten = pack('a', 200);

      expect(isLow(const [], eaten), isTrue);
      expect(isLow([pack('b', 500, name: 'Haferflocken')], eaten), isTrue);
    });

    test('all packs of the food count together', () {
      expect(isLow([pack('a', 60), pack('b', 60)]), isTrue);
      expect(isLow([pack('a', 100), pack('b', 500), pack('c', 500)]), isFalse);
      expect(isLow([pack('a', 100), pack('b', 500)]), isFalse);
    });

    test('another food does not count', () {
      final items = [pack('a', 100), pack('b', 500, name: 'Haferflocken')];

      expect(isLow(items), isTrue);
    });

    // Source: K4 in lib/features/inventory/CRITERIA.md ("all packs of a food
    // count together"; no brand is named) and K76 in the shoppinglist
    // criteria: one food, whatever the brand.
    test('packs of another brand count too', () {
      final items = [
        pack('a', 100, brand: 'Arla'),
        pack('b', 500, brand: 'Weihenstephan'),
      ];

      expect(isLow(items), isFalse);
      expect(
        isLow([
          pack('a', 60, brand: 'Arla'),
          pack('b', 60, brand: 'Weihenstephan'),
        ]),
        isTrue,
      );
    });

    test('is the rule of the suggestion "Fast leer"', () {
      for (final left in [0, 100, 125, 126, 300, 500]) {
        final items = [pack('a', left)];

        expect(
          isInventoryFoodLow(items, items.first, _now),
          inventoryReplenishment(items, _now).any((hit) => hit.isLowStock),
          reason: '$left g left',
        );
      }
    });
  });

  group('an item that never was stock (K77, inventory K6)', () {
    // Source: K77/K6 (2026-12-02): what was eaten straight into the diary is
    // never suggested and never asks.
    InventoryItem eatenAtOnce() =>
        _item('x', name: 'Lasagne', remaining: 0).copyWith(neverStocked: true);

    test('is not suggested, even used up and recent', () {
      expect(inventoryReplenishment([eatenAtOnce()], _now), isEmpty);
    });

    test('is not suggested beside real stock of another food', () {
      final results = inventoryReplenishment([
        eatenAtOnce(),
        _item('y', name: 'Bread', remaining: 100),
      ], _now);

      expect(results.map((item) => item.name), ['Bread']);
    });

    test('the food is not low (no question)', () {
      final item = eatenAtOnce();

      expect(isInventoryFoodLow([item], item, _now), isFalse);
    });

    test('does not hide a real used up pack of the same food', () {
      final real = _item('r', name: 'Lasagne', remaining: 0);

      final results = inventoryReplenishment([real, eatenAtOnce()], _now);

      expect(results.single.isOutOfStock, isTrue);
    });
  });
}
