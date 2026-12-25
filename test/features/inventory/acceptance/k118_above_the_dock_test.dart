import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: K118 in lib/features/inventory/CRITERIA.md (#1062): missing values
// and the inedible share stay above the dock.

const _hint = Key('eat_missing_values_hint');
const _inedible = Key('eat_item_action_inedible');
const _inedibleField = Key('inventory_item_inedible_amount_dialog_field');

/// A food that has only its kcal: fat, carbs and protein are missing.
InventoryItem _incomplete() => InventoryItem.create(
  id: 'food',
  name: 'Haferflocken',
  entryDate: DateTime.utc(2026, 11),
  storeName: 'Aldi',
  quantity: 1,
  weight: '500 g',
  initialAmount: 500,
  currentAmount: 500,
  amountUnit: InventoryAmountUnit.gram,
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 372,
  ),
);

void main() {
  testWidgets(
    'K118: the line about missing values stands in the part above the '
    'dock, not in the dock',
    (tester) async {
      await openItemPage(tester, _incomplete());
      expectDock(tester);
      final hint = find.byKey(_hint);
      expect(hint, findsOneWidget, reason: 'the line about missing values');
      expect(
        find.descendant(of: find.byKey(eatDockKey), matching: hint),
        findsNothing,
      );
      expect(
        tester.getTopLeft(hint).dy,
        lessThan(tester.getTopLeft(find.byKey(eatDockKey)).dy),
      );
    },
  );

  testWidgets('K118: the card "Artikel" stands above the dock, not in it', (
    tester,
  ) async {
    await openItemPage(tester, magerquark());
    expectDock(tester);
    final card = find.byKey(_inedible);
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: find.byKey(eatDockKey), matching: card),
      findsNothing,
    );
  });

  testWidgets('K118: "Nicht essbaren Anteil abziehen", then its field: the '
      'keyboard serves that field, the number in the dock keeps its value', (
    tester,
  ) async {
    await openItemPage(tester, magerquark());
    expectOpensReady(tester, number: '1');
    await tester.ensureVisible(find.byKey(_inedible));
    await tester.tap(find.byKey(_inedible));
    await dockSettle(tester);
    final field = find.byKey(_inedibleField);
    expect(field, findsOneWidget, reason: 'the field of the inedible share');
    await tester.ensureVisible(field);
    await tester.tap(field);
    await dockSettle(tester);

    expect(keyboardOpen(tester), isTrue);
    final editable = find.descendant(
      of: field,
      matching: find.byType(EditableText),
    );
    expect(
      tester
          .widget<EditableText>(
            editable.evaluate().isNotEmpty ? editable.first : field,
          )
          .focusNode
          .hasFocus,
      isTrue,
      reason: 'the inedible field has the focus',
    );
    expect(numberText(tester), '1', reason: 'the number keeps its value');
  });

  testWidgets('K118: a food without kcal shows the main button without kcal', (
    tester,
  ) async {
    await openItemPage(
      tester,
      _incomplete().copyWith(
        nutrition: const GlobalFoodNutrition(
          qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        ),
      ),
    );
    expectDock(tester);
    expect(mainText(tester), isNot(contains('kcal')));
  });
}
