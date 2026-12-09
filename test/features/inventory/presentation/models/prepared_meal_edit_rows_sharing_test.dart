import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'prepared_meal_edit_draft.dart';

import '../../../../helpers/prepared_meal_edit_harness.dart';

// Flour: a 1000 g pack that holds 850 g; the meal took the other 150 g in two
// foods, 100 g and 50 g. Sugar is a second item with its own stock.
final InventoryItem _flour = gramItem('flour', 'Mehl', grams: 850);
final InventoryItem _sugar = gramItem('sugar', 'Zucker', grams: 300);

List<PreparedMealEditRow> _rows() => [
  PreparedMealEditRow.ofComponent(
    componentOf(_flour, 100),
    index: 0,
    available: 850,
  ),
  PreparedMealEditRow.ofComponent(
    componentOf(_flour, 50),
    index: 1,
    available: 850,
  ),
  PreparedMealEditRow.ofComponent(
    componentOf(_sugar, 20),
    index: 2,
    available: 300,
  ),
].sharingStock();

PreparedMealEditRow _row(List<PreparedMealEditRow> rows, int id) =>
    rows.firstWhere((row) => row.id == id);

void main() {
  group('sharingStock and withAmountAt', () {
    test('two rows of one item each reach their start plus the free stock', () {
      final rows = _rows();

      expect(_row(rows, 0).maxAmount, 950);
      expect(_row(rows, 1).maxAmount, 900);
    });

    test('a row that takes more lowers the max of its sibling by the raise '
        'only', () {
      final rows = _rows().withAmountAt(0, 400);

      expect(_row(rows, 0).amount, 400);
      expect(_row(rows, 1).maxAmount, 600);
      expect(_row(rows, 0).maxAmount, 950);
    });

    test('a row that gave back raises the max of its sibling', () {
      final rows = _rows().withAmountAt(0, 10);

      expect(_row(rows, 1).maxAmount, 990);
    });

    test('rows of different items stay independent', () {
      final rows = _rows().withAmountAt(0, 950).withAmountAt(2, 200);

      expect(_row(rows, 1).maxAmount, 50);
      expect(_row(rows, 2).maxAmount, 320);
      expect(_row(rows, 0).maxAmount, 950);
    });

    test('withAmountAt clamps to the current max', () {
      final rows = _rows().withAmountAt(0, 400).withAmountAt(1, 5000);

      expect(_row(rows, 1).amount, 600);
      expect(_row(rows, 0).maxAmount, 400);
    });
  });

  group('withoutRow', () {
    test('the sibling max includes the start of the removed row', () {
      final rows = _rows().withoutRow(0);

      expect(rows.map((row) => row.id), [1, 2]);
      expect(_row(rows, 1).maxAmount, 1000);
    });

    test('a removed row that had been raised gives back its start only', () {
      final rows = _rows().withAmountAt(0, 400).withoutRow(0);

      expect(_row(rows, 1).amount, 50);
      expect(_row(rows, 1).maxAmount, 1000);
    });

    test('a removed row that had given back some adds only its start', () {
      final rows = _rows().withAmountAt(0, 10).withoutRow(0);

      expect(_row(rows, 1).maxAmount, 1000);
    });

    test('rows of other items are unchanged', () {
      final before = _row(_rows(), 2).maxAmount;
      final rows = _rows().withoutRow(0);

      expect(_row(rows, 2).maxAmount, before);
    });

    test('withAmountAt clamps to the new max after the removal', () {
      final rows = _rows().withoutRow(0).withAmountAt(1, 5000);

      expect(_row(rows, 1).amount, 1000);
    });

    test('stockReach is the start plus the free stock', () {
      final rows = _rows().withAmountAt(0, 400);

      expect(_row(rows, 0).stockReach, 950);
      expect(_row(rows, 1).stockReach, 900);
    });
  });
}
