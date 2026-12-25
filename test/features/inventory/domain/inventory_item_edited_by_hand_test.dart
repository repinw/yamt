import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';

import '../../kochmodus/kochmodus_fixtures.dart';

// P43: an amount the cook sets by hand makes a food made only for a cooking
// (neverStocked) real stock; a rename does not.
InventoryItem _estimate() =>
    stockItem('est', 100).copyWith(name: 'Gurke', neverStocked: true);

void main() {
  test('P43: a changed amount clears neverStocked', () {
    final before = _estimate();
    final edited = before.copyWith(currentAmount: 40);

    final stored = edited.editedByHand(before);

    expect(edited.availableAmount, isNot(before.availableAmount));
    expect(stored.neverStocked, isFalse);
    expect(stored.availableAmount, 40);
  });

  test('P43: a changed name keeps neverStocked', () {
    final before = _estimate();
    final edited = before.copyWith(name: 'Salatgurke');

    final stored = edited.editedByHand(before);

    expect(stored.name, 'Salatgurke');
    expect(stored.neverStocked, isTrue);
  });

  test('P43: an item that is stock stays stock', () {
    final before = _estimate().copyWith(neverStocked: false);
    final stored = before.copyWith(currentAmount: 5).editedByHand(before);

    expect(stored.neverStocked, isFalse);
  });
}
