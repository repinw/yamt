import 'package:flutter_test/flutter_test.dart';

import 'meal_edit_harness.dart';

// Source: K17 in lib/features/inventory/CRITERIA.md (issue #903, bug 1).
// Changed 2026-12-26 (#1062): the ruler is gone; the field of K158 takes
// its place.
// Common setup: the rows "100 g Mehl" and "50 g Mehl" of a recipe, cooked
// into a meal of 4 Portionen, both filled from the one Vorrat item "Mehl"
// that held 200 g.

Future<void> _expectTwoIngredients(WidgetTester tester) async {
  expect(editorRows, findsNWidgets(2), reason: 'one ingredient per row');
  expect(amountInRow(0, '100 g'), findsOneWidget);
  expect(amountInRow(1, '50 g'), findsOneWidget);
  expect(amountInRow(0, 'Mehl'), findsOneWidget);
  expect(amountInRow(1, 'Mehl'), findsOneWidget);
  expect(amountInRow(0, '150 g'), findsNothing, reason: 'not merged');
  for (final index in [0, 1]) {
    // Its own x ...
    expect(
      find.descendant(of: editorRow(index), matching: removeKeyOf('mehl')),
      findsOneWidget,
      reason: 'ingredient $index has its x',
    );
    // ... and its own amount (K158: the field under the row).
    await openAmountField(tester, index);
    expect(
      amountFieldOfRow(index),
      findsOneWidget,
      reason: 'ingredient $index has its own amount field',
    );
    expect(amountFieldText(tester, index), index == 0 ? '100' : '50');
  }
}

void main() {
  testWidgets('K17: both rows filled while cooking: two ingredients "Mehl", '
      '100 g and 50 g, each with its own amount and x', (tester) async {
    await pumpMealEdit(
      tester,
      items: [flour('mehl', 200)],
      rows: [
        (name: 'Mehl', grams: 100, from: ['mehl']),
        (name: 'Mehl', grams: 50, from: ['mehl']),
      ],
    );

    await openEditor(tester);

    await _expectTwoIngredients(tester);
  });

  testWidgets('K17: second row left open, later filled with "Zeile füllen" '
      'from "Mehl": the same two ingredients', (tester) async {
    await pumpMealEdit(
      tester,
      items: [flour('mehl', 200)],
      rows: [
        (name: 'Mehl', grams: 100, from: ['mehl']),
        (name: 'Mehl', grams: 50, from: <String>[]),
      ],
    );
    await openMeal(tester);
    await fillOpenRow(tester, '50 g Mehl');
    // Back to the Vorrat, then the meal again.
    await backToVorrat(tester);
    await openEditor(tester);

    await _expectTwoIngredients(tester);
  });
}
