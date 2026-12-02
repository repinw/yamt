import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

InventoryItem _item({bool neverStocked = false}) => InventoryItem.create(
  id: 'a',
  name: 'Lasagne',
  entryDate: DateTime(2026, 11, 20),
  storeName: 'Manual',
  quantity: 1,
).copyWith(neverStocked: neverStocked);

// Source: K77 in lib/features/shoppinglist/CRITERIA.md and K6 in the
// inventory criteria (2026-12-02).
void main() {
  test('a normal item is stock', () {
    expect(_item().neverStocked, isFalse);
  });

  test('the marker survives JSON and copyWith', () {
    final stored = InventoryItem.fromJson(_item(neverStocked: true).toJson());

    expect(stored.neverStocked, isTrue);
    expect(stored.copyWith(name: 'Eier').neverStocked, isTrue);
    expect(stored.copyWith(neverStocked: false).neverStocked, isFalse);
  });

  test('an item stored without the field reads as stock', () {
    final json = _item(neverStocked: true).toJson()..remove('never_stocked');

    expect(InventoryItem.fromJson(json).neverStocked, isFalse);
  });

  test('the marker takes part in equality', () {
    expect(_item(), isNot(_item(neverStocked: true)));
  });
}
