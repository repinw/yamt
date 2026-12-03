import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_old_direct_eat.dart';

// Source: K77 "What I ate before this change is treated the same" in
// lib/features/shoppinglist/CRITERIA.md: by hand, no receipt, nothing left,
// last use not later than one minute after adding (also before adding).
final _added = DateTime(2026, 11, 20, 20);

InventoryItem _row({
  DateTime? lastUse,
  InventoryItemOrigin origin = InventoryItemOrigin.manualAdd,
  String? receiptId,
  int amount = 0,
}) => InventoryItem.create(
  id: 'a',
  name: 'Lasagne',
  entryDate: _added,
  storeName: 'Manual',
  quantity: amount > 0 ? 1 : 0,
  weight: '500 g',
  initialAmount: 500,
  currentAmount: amount,
  amountUnit: InventoryAmountUnit.gram,
  origin: origin,
  receiptId: receiptId,
  lastConsumedAt: lastUse,
);

void main() {
  final cases = <(String, InventoryItem, bool)>[
    ('last use at the adding time', _row(lastUse: _added), true),
    (
      'last use 60 seconds after adding',
      _row(lastUse: _added.add(const Duration(seconds: 60))),
      true,
    ),
    (
      'last use 61 seconds after adding',
      _row(lastUse: _added.add(const Duration(seconds: 61))),
      false,
    ),
    (
      'last use 2 minutes after adding',
      _row(lastUse: _added.add(const Duration(minutes: 2))),
      false,
    ),
    (
      'last use before the adding time',
      _row(lastUse: _added.subtract(const Duration(hours: 12))),
      true,
    ),
    ('no last use', _row(), false),
    ('from a receipt', _row(lastUse: _added, receiptId: 'receipt-1'), false),
    (
      'origin standard',
      _row(lastUse: _added, origin: InventoryItemOrigin.standard),
      false,
    ),
    ('some of it left', _row(lastUse: _added, amount: 200), false),
  ];
  for (final (label, item, expected) in cases) {
    test('$label: ${expected ? 'an old direct eat row' : 'stock'}', () {
      expect(isOldDirectEatRow(item), expected);
    });
  }
}
