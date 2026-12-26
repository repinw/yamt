import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'prepared_meal_edit_draft.dart';

import '../../../../helpers/prepared_meal_edit_harness.dart';

// K158: the field of a row shows the amount as a number of its unit; pieces
// count in thousandths of a piece when the item keeps a scale.
InventoryItem _pieces({int initial = 5000, int scale = 1000}) =>
    InventoryItem.create(
      id: 'eier',
      name: 'Eier',
      entryDate: DateTime.utc(2026, 10),
      storeName: 'Store',
      quantity: 1,
      initialAmount: initial,
      currentAmount: initial,
      amountUnit: InventoryAmountUnit.piece,
      amountScale: scale,
      nutrition: nutrition,
    );

PreparedMealEditRow _ofMeal(InventoryItem item, int amount) =>
    PreparedMealEditRow.ofComponent(
      componentOf(item, amount).copyWith(usedUnit: InventoryAmountUnit.piece),
      index: 0,
    );

void main() {
  test('grams show as the whole number', () {
    final row = PreparedMealEditRow.ofComponent(
      componentOf(gramItem('reis', 'Reis', grams: 500), 125),
      index: 0,
      available: 375,
    );

    expect(row.amountNumber, '125');
  });

  test('a new row of pieces counts by the scale of an item with progress', () {
    final row = PreparedMealEditRow.ofItem(_pieces(), 1500, 1)!;

    expect(row.amountNumber, '1.5');
  });

  test('a meal food counts by its own scale, also in a copy with no '
      'initial amount', () {
    final copy = _pieces(initial: 0);
    expect(copy.usesAmountProgress, isFalse);

    expect(_ofMeal(copy, 2500).amountNumber, '2.5');
    expect(_ofMeal(copy, 2000).amountNumber, '2');
  });

  test('a new row of an item with no initial amount counts whole units', () {
    final row = PreparedMealEditRow.ofItem(_pieces(initial: 0), 3, 1)!;

    expect(row.amountNumber, '3');
  });
}
