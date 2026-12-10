import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/inventory/application/prepared_meal_edit.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/inventory_combine_pick_page.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'prepared_meal_edit_draft.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_combine_food_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'prepared_meal_edit_open_rows.dart';

import '../../../helpers/prepared_meal_edit_harness.dart';
import 'prepared_meal_edit_page_harness.dart';

// One Vorrat item, flour, fills two rows of the meal (#903).
//
// The 1000 g pack holds 850 g; the meal took the other 150 g.
final InventoryItem _flour = gramItem('flour', 'Mehl', grams: 850);

PreparedMeal _meal() => mealOf([
  componentOf(_flour, 100, row: '100 g Mehl'),
  componentOf(_flour, 50, row: '50 g Mehl'),
]);

Finder _remove(int occurrence) =>
    find.byKey(PreparedMealEditPage.removeKey('flour', occurrence: occurrence));

PreparedMealBuildResult _build(
  PreparedMealEditResult result, {
  List<InventoryItem>? items,
}) => buildPreparedMealEditResult(
  currentMeal: _meal(),
  currentItems: items ?? [_flour],
  now: editedAt,
  name: result.name,
  imageChanged: false,
  imageAssetId: null,
  totalPortions: result.totalPortions,
  inputs: result.items,
  deletedRows: result.deletedRows,
);

/// The open rows the page shows.
List<String> _shownOpenRows(WidgetTester tester) {
  final prefix = PreparedMealEditOpenRows.openKey('').value;
  return [
    for (final element
        in find
            .byWidgetPredicate(
              (widget) =>
                  widget.key is ValueKey<String> &&
                  (widget.key! as ValueKey<String>).value.startsWith(prefix),
            )
            .evaluate())
      (element.widget.key! as ValueKey<String>).value.substring(prefix.length),
  ];
}

/// Opens the ruler of the row whose x is [_remove] of [occurrence] and drags
/// it to its end at [toRight], else to its start.
Future<void> _dragRuler(
  WidgetTester tester,
  int occurrence, {
  required bool toRight,
}) async {
  final row = find.ancestor(
    of: _remove(occurrence),
    matching: find.byType(EatCombineFoodRow),
  );
  await tapEditor(
    tester,
    find.descendant(of: row, matching: find.byType(AppInkWell)).first,
  );
  final slider = find.descendant(
    of: row,
    matching: find.byKey(EatRuler.sliderKey),
  );
  await tester.ensureVisible(slider);
  await tester.drag(slider, Offset(toRight ? 3000 : -3000, 0));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('both foods of one Vorrat item show as rows', (tester) async {
    await openMealEditor(tester, _meal(), [_flour]);

    expect(tester.takeException(), isNull);
    expect(_remove(0), findsOne);
    expect(_remove(1), findsOne);
    expect(find.text('100 g'), findsOne);
    expect(find.text('50 g'), findsOne);
  });

  testWidgets('the x of the first row removes only that food and the save '
      'keeps the second one with its row', (tester) async {
    final results = await openMealEditor(tester, _meal(), [_flour]);

    await tapEditor(tester, _remove(0));

    expect(find.text('100 g'), findsNothing);
    expect(find.text('50 g'), findsOne);
    expect(
      find.byKey(PreparedMealEditOpenRows.openKey('100 g Mehl')),
      findsOne,
    );
    await tapEditor(tester, find.byKey(PreparedMealEditPage.saveKey));

    final built = _build(results.single!).preparedMeal;
    expect(built.components.map((c) => c.usedAmount), [50]);
    expect(built.components.single.pendingRecipeIngredient, '50 g Mehl');
    expect(built.pendingRecipeIngredients, ['100 g Mehl']);
  });

  testWidgets('the ruler of one row leaves the amount of the other alone', (
    tester,
  ) async {
    final results = await openMealEditor(tester, _meal(), [_flour]);

    await _dragRuler(tester, 0, toRight: false);

    expect(find.text('100 g'), findsNothing);
    expect(find.text('50 g'), findsOne);
    await tapEditor(tester, find.byKey(PreparedMealEditPage.saveKey));
    final built = _build(results.single!).preparedMeal;
    expect(built.components.map((c) => c.usedAmount), [1, 50]);
    expect(built.components.map((c) => c.pendingRecipeIngredient), [
      '100 g Mehl',
      '50 g Mehl',
    ]);
  });

  testWidgets('K26: the open rows after taking both foods out and adding '
      'flour again are both rows, in the page and in the saved meal alike', (
    tester,
  ) async {
    final results = await openMealEditor(tester, _meal(), [_flour]);

    await tapEditor(tester, _remove(0));
    await tapEditor(tester, _remove(0));
    expect(_shownOpenRows(tester), ['100 g Mehl', '50 g Mehl']);

    await tapEditor(tester, find.byKey(PreparedMealEditPage.addKey));
    await tapEditor(
      tester,
      find.byKey(const ValueKey<String>('combine_pick_row_flour')),
    );
    await tapEditor(tester, find.byKey(InventoryCombinePickPage.confirmKey));
    final shown = _shownOpenRows(tester);
    await tapEditor(tester, find.byKey(PreparedMealEditPage.saveKey));

    final built = _build(results.single!).preparedMeal;
    expect(shown, ['100 g Mehl', '50 g Mehl']);
    expect(built.pendingRecipeIngredients, ['100 g Mehl', '50 g Mehl']);
    expect(built.components.single.pendingRecipeIngredient, isNull);
  });

  testWidgets('#903: the rulers of two rows of one item together never '
      'reach more than the stock holds', (tester) async {
    final results = await openMealEditor(tester, _meal(), [_flour]);

    await _dragRuler(tester, 0, toRight: true);
    await _dragRuler(tester, 1, toRight: true);
    await tapEditor(tester, find.byKey(PreparedMealEditPage.saveKey));

    // The pack holds 850 g and the meal took 150 g of it: 1000 g at most.
    final sum = results.single!.items.fold<int>(
      0,
      (sum, input) => sum + input.usedAmount,
    );
    expect(sum, lessThanOrEqualTo(1000));
  });
}
