import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/application/prepared_meal_from_vorlage.dart'
    show VorlageFood;
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'meal_edit_harness.dart';

// Source: K156 in the criteria of the inventory feature (#1062): an
// ingredient in pieces shows its count, and has no field. "Zwiebel" is kept
// in pieces (stored in thousandths, `amountScale` 1000).
//
// How the meal came about, traced in the code:
// - the cooking mode and the cookbook both build the finished meal with
//   `buildPreparedMealFromVorlage` (tests 1 to 3);
// - "In Vorrat" in Kombinieren and the meal editor's "+ Lebensmittel
//   hinzufügen" build with `buildPreparedMealCreationResult` (tests 4 and 6).
//   Both only offer foods counted in grams or milliliters today, so a food in
//   pieces never reaches them by the screen; the test hands the builder the
//   amount that the criterion names (question for criteria in the report);
// - "Zeile füllen" is driven through the screen (test 5).

VorlageFood _onions(double count) => (
  name: 'Zwiebel',
  unit: InventoryAmountUnit.piece,
  amount: count,
  itemIds: const ['zwiebel'],
);

/// What K156 expects on the editor and on the detail page.
Future<void> _expectCount(
  WidgetTester tester,
  MealEditApp app,
  String count,
) async {
  await openEditor(tester);
  expect(amountInRow(0, 'Zwiebel'), findsOneWidget);
  expect(amountInRow(0, count), findsOneWidget, reason: '"Zwiebel $count"');
  expect(find.textContaining('000 Stk'), findsNothing);
  expect(find.textContaining('500 Stk'), findsNothing);

  // A tap on the row or on the amount opens nothing.
  await tester.tap(
    find.descendant(of: editorRow(0), matching: find.text('Zwiebel')),
  );
  await tester.pump(const Duration(seconds: 1));
  expect(amountFieldOfRow(0), findsNothing, reason: 'tap on the row');
  await tester.tap(
    find.descendant(of: editorRow(0), matching: find.text(count)),
  );
  await tester.pump(const Duration(seconds: 1));
  expect(amountFieldOfRow(0), findsNothing, reason: 'tap on the amount');
  expect(find.byType(Slider), findsNothing);

  // Saved without a change: the amount stays exactly, the Vorrat too.
  final before = (
    app.meal.components.first.usedAmount,
    [for (final i in app.vorrat.items) (i.id, i.currentAmount)],
  );
  await saveEditor(tester);
  expect(app.meal.components.first.usedAmount, before.$1);
  expect([
    for (final i in app.vorrat.items) (i.id, i.currentAmount),
  ], before.$2);
  await reopenMeal(tester);
  expect(find.textContaining('000 Stk'), findsNothing);
  expect(find.textContaining('500 Stk'), findsNothing);
}

void main() {
  testWidgets('K156: 1 onion, cooked in the cooking mode: "Zwiebel 1 Stk"', (
    tester,
  ) async {
    final app = await pumpMealEditFromFoods(
      tester,
      items: [onion(5)],
      foods: [_onions(1)],
    );
    await _expectCount(tester, app, '1 Stk');
  });

  testWidgets('K156: half an onion, the same way: "Zwiebel 0,5 Stk"', (
    tester,
  ) async {
    final app = await pumpMealEditFromFoods(
      tester,
      items: [onion(5)],
      foods: [_onions(0.5)],
    );
    await _expectCount(tester, app, '0,5 Stk');
  });

  testWidgets('K156: 1 onion, cooked again from the recipe page of the '
      'cookbook: "Zwiebel 1 Stk"', (tester) async {
    final app = await pumpMealEditFromFoods(
      tester,
      items: [onion(5)],
      foods: [_onions(1)],
    );
    await _expectCount(tester, app, '1 Stk');
  });

  testWidgets('K156: 1 onion, combined and put in the Vorrat: "Zwiebel '
      '1 Stk"', (tester) async {
    final app = await pumpMealEditFromInputs(
      tester,
      items: [onion(5)],
      inputs: const [
        PreparedMealItemInput(itemId: 'zwiebel', usedAmount: 1000),
      ],
    );
    await _expectCount(tester, app, '1 Stk');
  });

  testWidgets('K156: 1 onion, filling an open row with "Zeile füllen": '
      '"Zwiebel 1 Stk"', (tester) async {
    final app = await pumpMealEdit(
      tester,
      items: [flour('mehl', 200), onion(5)],
      rows: [
        (name: 'Mehl', grams: 100, from: ['mehl']),
      ],
      openRows: ['1 Zwiebel'],
    );
    await openMeal(tester);
    await fillOpenRow(tester, '1 Zwiebel');
    await backToVorrat(tester);

    await openEditor(tester);

    expect(amountInRow(1, 'Zwiebel'), findsOneWidget);
    expect(amountInRow(1, '1 Stk'), findsOneWidget);
    expect(find.textContaining('000 Stk'), findsNothing);
    expect(amountFieldOfRow(1), findsNothing);
    await tester.tap(
      find.descendant(of: editorRow(1), matching: find.text('1 Stk')),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(amountFieldOfRow(1), findsNothing, reason: 'a tap opens nothing');
    await saveEditor(tester);
    expect(app.meal.components.last.usedAmount, 1000);
  });

  testWidgets('K156: 2 onions, added in the meal editor: "Zwiebel 2 Stk"', (
    tester,
  ) async {
    final app = await pumpMealEditFromInputs(
      tester,
      items: [onion(5)],
      inputs: const [
        PreparedMealItemInput(itemId: 'zwiebel', usedAmount: 2000),
      ],
    );
    await _expectCount(tester, app, '2 Stk');
  });

  testWidgets('K156: the x of an onion works as today', (tester) async {
    final app = await pumpMealEditFromFoods(
      tester,
      items: [onion(5)],
      foods: [_onions(1)],
    );
    await openEditor(tester);

    await removeEditorRow(tester, 0, itemId: 'zwiebel');
    await saveEditor(tester);

    expect(app.meal.components, isEmpty);
    expect(app.stock('zwiebel'), 5000, reason: 'all five pieces are back');
  });
}
