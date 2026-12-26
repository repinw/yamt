import 'package:flutter_test/flutter_test.dart';

import 'meal_edit_harness.dart';

// Source: K18 in lib/features/inventory/CRITERIA.md (issue #903, bug 1).
// Changed 2026-12-26 (#1062): a typed amount in place of the ruler.
// Common setup: "100 g Mehl" and "50 g Mehl" cooked into 4 Portionen from
// the one Vorrat item "Mehl" (200 g before, 50 g left).

Future<MealEditApp> _pump(WidgetTester tester) => pumpMealEdit(
  tester,
  items: [flour('mehl', 200)],
  rows: [
    (name: 'Mehl', grams: 100, from: ['mehl']),
    (name: 'Mehl', grams: 50, from: ['mehl']),
  ],
);

void main() {
  testWidgets('K18: typing 120 into the field of the 100 g one: 120 g and '
      '50 g, no open row, 30 g left in "Mehl"', (tester) async {
    final app = await _pump(tester);
    await openEditor(tester);

    await openAmountField(tester, 0);
    await typeAmount(tester, 0, '120');

    expect(amountInRow(0, '120 g'), findsOneWidget);
    expect(amountInRow(1, '50 g'), findsOneWidget, reason: 'unchanged');
    await saveEditor(tester);
    expect(storedIngredients(app), ['120 g Mehl', '50 g Mehl']);
    expect(app.meal.pendingRecipeIngredients, isEmpty);
    expect(app.stock('mehl'), 30);
  });

  testWidgets('K18: the x of the 50 g one: 100 g stays, "50 g Mehl" is open, '
      '100 g left in "Mehl"', (tester) async {
    final app = await _pump(tester);
    await openEditor(tester);

    await removeEditorRow(tester, 1);

    expect(editorRows, findsOneWidget);
    expect(amountInRow(0, '100 g'), findsOneWidget, reason: 'unchanged');
    await saveEditor(tester);
    expect(storedIngredients(app), ['100 g Mehl']);
    expect(app.meal.pendingRecipeIngredients, ['50 g Mehl']);
    expect(app.stock('mehl'), 100);
    await reopenMeal(tester);
    expect(openRow('50 g Mehl'), findsOneWidget);
    expect(openRow('100 g Mehl'), findsNothing);
  });

  testWidgets('K18: the x of the 100 g one: 50 g stays, "100 g Mehl" is open, '
      '150 g left in "Mehl"', (tester) async {
    final app = await _pump(tester);
    await openEditor(tester);

    await removeEditorRow(tester, 0);

    expect(editorRows, findsOneWidget);
    expect(amountInRow(0, '50 g'), findsOneWidget, reason: 'unchanged');
    await saveEditor(tester);
    expect(storedIngredients(app), ['50 g Mehl']);
    expect(app.meal.pendingRecipeIngredients, ['100 g Mehl']);
    expect(app.stock('mehl'), 150);
    await reopenMeal(tester);
    expect(openRow('100 g Mehl'), findsOneWidget);
    expect(openRow('50 g Mehl'), findsNothing);
  });

  testWidgets('K18: the x of the 100 g one on the detail page opens "100 g '
      'Mehl" and gives back 100 g only', (tester) async {
    final app = await _pump(tester);
    await openMeal(tester);

    await unassignOnDetailPage(tester, 0);

    expect(storedIngredients(app), ['50 g Mehl']);
    expect(app.meal.pendingRecipeIngredients, ['100 g Mehl']);
    expect(app.stock('mehl'), 150);
    expect(openRow('100 g Mehl'), findsOneWidget);
    expect(openRow('50 g Mehl'), findsNothing);
  });

  testWidgets('K18: the x of the 50 g one on the detail page opens "50 g '
      'Mehl" and gives back 50 g only', (tester) async {
    final app = await _pump(tester);
    await openMeal(tester);

    await unassignOnDetailPage(tester, 1);

    expect(storedIngredients(app), ['100 g Mehl']);
    expect(app.meal.pendingRecipeIngredients, ['50 g Mehl']);
    expect(app.stock('mehl'), 100);
    expect(openRow('50 g Mehl'), findsOneWidget);
    expect(openRow('100 g Mehl'), findsNothing);
  });
}
