import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'prepared_meal_edit_draft.dart';

import '../../../../helpers/prepared_meal_edit_harness.dart';

// K60: a food of a meal made only for the cooking (`neverStocked`) takes
// nothing from the Vorrat and gives nothing to it, so no pack limits it.
final InventoryItem _estimated = gramItem(
  'pap',
  'Paprikapulver',
  grams: 0,
).copyWith(neverStocked: true);

// A pack of the same item id, as the Vorrat may hold one.
final InventoryItem _pack = gramItem('pap', 'Paprikapulver', grams: 100);

PreparedMealEditRow _never({int amount = 6, int available = 0}) =>
    PreparedMealEditRow.ofComponent(
      componentOf(_estimated, amount),
      index: 0,
      available: available,
    );

PreparedMealEditRow _real({int amount = 50, int available = 100}) =>
    PreparedMealEditRow.ofComponent(
      componentOf(_pack, amount),
      index: 1,
      available: available,
    );

PreparedMealEditRow _row(List<PreparedMealEditRow> rows, int id) =>
    rows.firstWhere((row) => row.id == id);

void main() {
  group('a never-stocked row', () {
    test('K60: no pack in the Vorrat: it goes above its old amount', () {
      final rows = [_never()].sharingStock();

      expect(rows.single.maxAmount, greaterThan(6));
      expect(rows.single.withAmount(20).amount, 20);
      expect(rows.single.withAmount(10).amount, 10);
      expect(rows.single.hasRuler, isTrue);
    });

    test('K60: the values follow the new amount', () {
      final row = [_never()].sharingStock().single.withAmount(12);

      expect(row.eaten.kcal, closeTo(_never().eaten.kcal! * 2, 0.001));
    });

    test('K60: sharingStock keeps its maximum, whatever the others do', () {
      final alone = [_never()].sharingStock().single.maxAmount;

      final rows = [_never(), _real()].sharingStock().withAmountAt(1, 150);

      expect(_row(rows, 0).maxAmount, alone);
    });

    test('K60: raising it takes nothing from a real row of the same item', () {
      final before = [_never(), _real()].sharingStock();
      final raised = before.withAmountAt(0, 500);

      expect(_row(raised, 0).amount, 500);
      expect(_row(raised, 1).maxAmount, _row(before, 1).maxAmount);
      expect(_row(raised, 1).maxAmount, 150);
    });

    test('K60: a real row that takes more leaves it its maximum; lowering '
        'it gives nothing to it', () {
      final before = [_never(), _real()].sharingStock();

      final more = before.withAmountAt(1, 150);
      final less = before.withAmountAt(1, 10);

      expect(_row(more, 0).maxAmount, _row(before, 0).maxAmount);
      expect(_row(less, 0).maxAmount, _row(before, 0).maxAmount);
    });

    test('K60: removing the real row gives nothing to it', () {
      final before = [_never(), _real()].sharingStock();

      final rows = before.withoutRow(1);

      expect(rows.single.maxAmount, _row(before, 0).maxAmount);
    });

    test('K60: stockReach is what the pack still holds, not what the row '
        'holds', () {
      expect(_never().stockReach, 0);
      expect(_never(amount: 400, available: 80).stockReach, 80);
      expect(_real().stockReach, 150);
    });
  });

  group('a row of real stock keeps its limit', () {
    test('K60: Zwiebeln: the maximum is the amount plus the stock', () {
      final onion = gramItem('zw', 'Zwiebeln', grams: 100);
      final row = PreparedMealEditRow.ofComponent(
        componentOf(onion, 50),
        index: 0,
        available: 100,
      );
      final rows = [row].sharingStock();

      expect(rows.single.maxAmount, 150);
      expect(rows.single.withAmount(999).amount, 150);
    });
  });
}
