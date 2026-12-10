import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart' show settle;
import 'meal_edit_harness.dart';

// Source: K28 in lib/features/inventory/CRITERIA.md (issue #903). Raising an
// amount in the meal editor never fills an open row by itself; after the
// save the detail page shows the same open rows the editor showed before.

void main() {
  testWidgets('K28: the 50 g "Mehl" removed, the 100 g one to 200 g: "Mehl" '
      '200 g, the row "50 g Mehl" stays open, "Mehl" 0 g', (tester) async {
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
    await openRuler(tester, 0);
    await moveRuler(tester, 200);

    await saveEditor(tester);

    expect(storedIngredients(app), ['200 g Mehl']);
    expect(app.meal.pendingRecipeIngredients, [
      '50 g Mehl',
    ], reason: 'the open row does not disappear');
    expect(app.stock('mehl'), 0);

    await reopenMeal(tester);
    expect(openRow('50 g Mehl'), findsOneWidget);
  });

  testWidgets('K28: "Reis" raised to 500 g: "Reis" 500 g, the row "200 g '
      'Reis" stays open, "Reis" 100 g', (tester) async {
    final app = await pumpMealEdit(
      tester,
      items: [flour('reis', 600, name: 'Reis')],
      rows: [
        (name: 'Reis', grams: 300, from: ['reis']),
      ],
      openRows: ['200 g Reis'],
    );
    expect(app.stock('reis'), 300);
    expect(app.meal.pendingRecipeIngredients, ['200 g Reis']);
    await openEditor(tester);
    await tester.tap(
      find.descendant(of: editorRow(0), matching: find.text('Reis')),
    );
    await settle(tester);
    await moveRuler(tester, 500);

    await saveEditor(tester);

    expect(storedIngredients(app), ['500 g Reis']);
    expect(app.meal.pendingRecipeIngredients, [
      '200 g Reis',
    ], reason: 'the open row does not disappear');
    expect(app.stock('reis'), 100);

    await reopenMeal(tester);
    expect(openRow('200 g Reis'), findsOneWidget);
  });
}
