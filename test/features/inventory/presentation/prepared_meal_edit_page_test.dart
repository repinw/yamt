import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'prepared_meal_edit_draft.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'prepared_meal_edit_open_rows.dart';

import 'prepared_meal_edit_page_harness.dart';

final _now = DateTime.utc(2026, 10, 10, 19);

void main() {
  testWidgets('removing a food keeps its row as an open row', (tester) async {
    final results = await _openEditor(
      tester,
      _meal(open: const ['Salz'], ignored: const ['Pfeffer']),
    );
    expect(find.byKey(PreparedMealEditOpenRows.openKey('Salz')), findsOne);
    expect(
      find.byKey(PreparedMealEditOpenRows.ignoredKey('Pfeffer')),
      findsOne,
    );

    await tapEditor(tester, find.byKey(PreparedMealEditPage.removeKey('rice')));

    expect(find.byKey(PreparedMealEditPage.removeKey('rice')), findsNothing);
    expect(
      find.byKey(PreparedMealEditOpenRows.openKey('150 g Reis')),
      findsOne,
    );

    await tapEditor(tester, find.byKey(PreparedMealEditPage.saveKey));

    final result = results.single!;
    expect(result.items, isEmpty);
    expect(result.deletedRows, isEmpty);
  });

  testWidgets('the x of an open or ignored row deletes it', (tester) async {
    final results = await _openEditor(
      tester,
      _meal(open: const ['Salz'], ignored: const ['Pfeffer']),
    );

    await tapEditor(
      tester,
      find.byKey(PreparedMealEditOpenRows.deleteKey('Salz')),
    );
    await tapEditor(
      tester,
      find.byKey(PreparedMealEditOpenRows.deleteKey('Pfeffer')),
    );

    expect(find.byKey(PreparedMealEditOpenRows.openKey('Salz')), findsNothing);
    expect(
      find.byKey(PreparedMealEditOpenRows.ignoredKey('Pfeffer')),
      findsNothing,
    );
    await tapEditor(tester, find.byKey(PreparedMealEditPage.saveKey));

    final result = results.single!;
    expect(result.items.single.itemId, 'rice');
    expect(result.deletedRows, ['Salz', 'Pfeffer']);
  });

  testWidgets('a meal needs a food or an open row to be saved', (tester) async {
    await _openEditor(tester, _meal());

    await tapEditor(tester, find.byKey(PreparedMealEditPage.removeKey('rice')));
    expect(editorSaveButton(tester).onPressed, isNotNull);

    await tapEditor(
      tester,
      find.byKey(PreparedMealEditOpenRows.deleteKey('150 g Reis')),
    );
    expect(editorSaveButton(tester).onPressed, isNull);
  });

  testWidgets('once a portion is gone, foods and rows stay', (tester) async {
    await _openEditor(
      tester,
      _meal(open: const ['Salz']).copyWith(remainingPortions: 0.5),
    );

    expect(find.byKey(PreparedMealEditOpenRows.openKey('Salz')), findsOne);
    expect(
      find.byKey(PreparedMealEditOpenRows.deleteKey('Salz')),
      findsNothing,
    );
    expect(find.byKey(PreparedMealEditPage.removeKey('rice')), findsNothing);
  });
}

Future<List<PreparedMealEditResult?>> _openEditor(
  WidgetTester tester,
  PreparedMeal meal,
) => openMealEditor(tester, meal, [_riceItem()]);

InventoryItem _riceItem() => InventoryItem.create(
  id: 'rice',
  name: 'Reis',
  entryDate: _now,
  storeName: 'Store',
  quantity: 1,
  initialAmount: 1000,
  currentAmount: 850,
  amountUnit: InventoryAmountUnit.gram,
);

PreparedMeal _meal({
  List<String> open = const [],
  List<String> ignored = const [],
}) {
  return PreparedMeal(
    id: 'pan',
    name: 'Reispfanne',
    totalPortions: 1,
    remainingPortions: 1,
    totalKcal: 195,
    totalProtein: 4,
    totalCarbs: 42,
    totalFat: 1,
    createdAt: _now,
    updatedAt: _now,
    components: [
      PreparedMealComponent(
        inventoryItemId: 'rice',
        name: 'Reis',
        brand: null,
        imageUrl: null,
        usedAmount: 150,
        usedUnit: InventoryAmountUnit.gram,
        totalKcal: 195,
        totalProtein: 4,
        totalCarbs: 42,
        totalFat: 1,
        sourceItemSnapshot: _riceItem(),
        pendingRecipeIngredient: '150 g Reis',
      ),
    ],
    pendingRecipeIngredients: open,
    ignoredPendingRecipeIngredients: ignored,
  );
}
