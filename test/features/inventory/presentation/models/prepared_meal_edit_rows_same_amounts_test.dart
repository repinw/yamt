import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'prepared_meal_edit_draft.dart';

import '../../../../helpers/prepared_meal_edit_harness.dart';

final InventoryItem _flour = gramItem('flour', 'Mehl', grams: 850);
final InventoryItem _sugar = gramItem('sugar', 'Zucker', grams: 300);

List<PreparedMealEditRow> _rows() => [
  PreparedMealEditRow.ofComponent(
    componentOf(_flour, 100),
    index: 0,
    available: 850,
  ),
  PreparedMealEditRow.ofComponent(
    componentOf(_sugar, 20),
    index: 1,
    available: 300,
  ),
];

void main() {
  group('hasSameAmountsAs', () {
    test('rows are the same as themselves and as an equal copy', () {
      expect(_rows().hasSameAmountsAs(_rows()), isTrue);
    });

    test('another amount in one row is a change', () {
      expect(_rows().withAmountAt(0, 150).hasSameAmountsAs(_rows()), isFalse);
    });

    test('the amount set back to the opened one is no change', () {
      final back = _rows().withAmountAt(1, 30).withAmountAt(1, 20);

      expect(back.hasSameAmountsAs(_rows()), isTrue);
    });

    test('a removed row is a change', () {
      final rows = _rows();

      expect(rows.sublist(0, 1).hasSameAmountsAs(rows), isFalse);
      expect(rows.hasSameAmountsAs(rows.sublist(0, 1)), isFalse);
    });

    test('the same rows in another order are a change', () {
      final rows = _rows();

      expect(rows.reversed.toList().hasSameAmountsAs(rows), isFalse);
    });

    test('two empty lists are the same', () {
      expect(<PreparedMealEditRow>[].hasSameAmountsAs([]), isTrue);
    });
  });
}
