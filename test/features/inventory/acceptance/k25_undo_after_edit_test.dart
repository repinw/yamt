import 'package:flutter_test/flutter_test.dart';

import 'meal_edit_harness.dart';

// Source: K25 in lib/features/inventory/CRITERIA.md (issue #903). Common
// setup: "100 g Mehl" and "50 g Mehl" from "Mehl" (200 g before, 50 g left).
// The x of the 50 g "Mehl" is saved; then "Rückgängig" restores the meal, or,
// once a row of the meal is filled, is no longer offered.

Future<MealEditApp> _editedMeal(WidgetTester tester) async {
  final app = await pumpMealEdit(
    tester,
    items: [flour('mehl', 200)],
    rows: [
      (name: 'Mehl', grams: 100, from: ['mehl']),
      (name: 'Mehl', grams: 50, from: ['mehl']),
    ],
  );
  await openEditor(tester);
  await removeEditorRow(tester, 1);
  await saveEditor(tester);
  expect(app.meal.pendingRecipeIngredients, ['50 g Mehl']);
  expect(app.stock('mehl'), 100);
  return app;
}

void _expectAsBefore(MealEditApp app) {
  expect(storedIngredients(app), ['100 g Mehl', '50 g Mehl']);
  expect(app.meal.pendingRecipeIngredients, isEmpty);
  expect(app.stock('mehl'), 50);
}

void main() {
  testWidgets('K25: "Rückgängig" right after the edit restores the meal', (
    tester,
  ) async {
    final app = await _editedMeal(tester);

    await tapUndo(tester);

    _expectAsBefore(app);
  });

  testWidgets('K25: once "50 g Mehl" is filled, "Rückgängig" is no longer '
      'offered', (tester) async {
    final app = await _editedMeal(tester);
    expect(find.text('Rückgängig'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await fillOpenRow(tester, '50 g Mehl');

    expect(app.meal.pendingRecipeIngredients, isEmpty);
    expect(find.text('Rückgängig'), findsNothing);
  });
}
