import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rows.dart';

import '../../../helpers/prepared_meal_edit_harness.dart';

void main() {
  final flour = gramItem('flour', 'Mehl', grams: 850);
  final salt = gramItem('salt', 'Salz', grams: 500);

  group('added foods (#903, K20)', () {
    final meal = mealOf([
      componentOf(flour, 100, row: '100 g Mehl'),
      componentOf(flour, 50, row: '50 g Mehl'),
      componentOf(salt, 5),
    ]);

    test('an added id continues no food, though one of its item is free', () {
      expect(meal.componentIndexesFor(['flour'], added: const [true]), [null]);
      expect(meal.componentIndexesFor(['flour']), [0]);
    });

    test('added, pinned and unpinned ids mix by position', () {
      expect(
        meal.componentIndexesFor(
          ['flour', 'flour', 'salt', 'flour'],
          pinned: const [1, null, null, null],
          added: const [false, true, false, false],
        ),
        [1, null, 2, 0],
      );
      // An unpinned id never takes a food that an earlier added id skipped.
      expect(
        meal.componentIndexesFor(
          ['flour', 'flour'],
          added: const [true, false],
        ),
        [null, 0],
      );
    });

    test(
      'with an added input the rows of all foods nothing continues open',
      () {
        final edited = meal.withEditedInputs(
          inputItemIds: ['flour'],
          added: const [true],
          deletedRows: const [],
        );

        expect(edited.pendingRecipeIngredients, [
          '100 g Mehl',
          '50 g Mehl',
          '5 g Salz',
        ]);
      },
    );

    test('an input that is not added keeps the food and its row closed', () {
      final edited = meal.withEditedInputs(
        inputItemIds: ['flour', 'salt'],
        added: const [false, false],
        deletedRows: const [],
      );

      expect(edited.pendingRecipeIngredients, ['50 g Mehl']);
    });
  });
}
