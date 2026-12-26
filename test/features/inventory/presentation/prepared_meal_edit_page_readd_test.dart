import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/inventory/application/prepared_meal_edit.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/inventory_combine_pick_page.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_combine_food_row.dart';

import '../../../helpers/prepared_meal_edit_harness.dart';
import 'prepared_meal_edit_page_harness.dart';

// The 1000 g pack holds 850 g; the meal took 150 g in two foods (#903).
final InventoryItem _flour = gramItem('flour', 'Mehl', grams: 850);

PreparedMeal _meal() => mealOf([
  componentOf(_flour, 100, row: '100 g Mehl'),
  componentOf(_flour, 50, row: '50 g Mehl'),
]);

Finder _remove(int occurrence) =>
    find.byKey(PreparedMealEditPage.removeKey('flour', occurrence: occurrence));

void main() {
  testWidgets(
    'K26: flour taken out of the meal and added again reaches what the '
    'removed foods held plus the free stock, and the save works',
    (tester) async {
      final results = await openMealEditor(tester, _meal(), [_flour]);

      await tapEditor(tester, _remove(0));
      await tapEditor(tester, _remove(0));
      await tapEditor(tester, find.byKey(PreparedMealEditPage.addKey));
      await tapEditor(
        tester,
        find.byKey(const ValueKey<String>('combine_pick_row_flour')),
      );
      await tapEditor(tester, find.byKey(InventoryCombinePickPage.confirmKey));

      final row = find.ancestor(
        of: _remove(0),
        matching: find.byType(EatCombineFoodRow),
      );
      await tapEditor(
        tester,
        find.descendant(of: row, matching: find.byType(AppInkWell)).first,
      );
      // The most the added flour reaches: what the removed foods held plus
      // the free stock, typed into the field under the row.
      final field = find.descendant(of: row, matching: find.byType(TextField));
      expect(field, findsOneWidget, reason: 'the row has its amount field');
      await tester.ensureVisible(field);
      await tester.enterText(field, '1000');
      await tester.pumpAndSettle();
      await tapEditor(tester, find.byKey(PreparedMealEditPage.saveKey));

      final input = results.single!.items.single;
      expect(input.usedAmount, 1000);
      final built = buildPreparedMealEditResult(
        currentMeal: _meal(),
        currentItems: [_flour],
        now: editedAt,
        name: results.single!.name,
        imageChanged: false,
        imageAssetId: null,
        totalPortions: results.single!.totalPortions,
        inputs: results.single!.items,
        deletedRows: results.single!.deletedRows,
      );
      expect(built.preparedMeal.components.single.usedAmount, 1000);
      // K26: the added flour is a new ingredient and fills no row.
      expect(
        built.preparedMeal.components.single.pendingRecipeIngredient,
        isNull,
      );
      expect(built.preparedMeal.pendingRecipeIngredients, [
        '100 g Mehl',
        '50 g Mehl',
      ]);
    },
  );
}
