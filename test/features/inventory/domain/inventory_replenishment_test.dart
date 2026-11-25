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
);

void main() {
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
  test(
    'keeps brands distinct and excludes deposits, future and stale history',
    () {
      expect(
        inventoryReplenishment([
          _item('1', receipt: 'a'),
          _item('2', receipt: 'b', brand: 'Other'),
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
    },
  );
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

    test('another brand of the food does not count', () {
      final items = [
        pack('a', 100, brand: 'Arla'),
        pack('b', 500, brand: 'Weihenstephan'),
      ];

      expect(isLow(items), isTrue);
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
}
