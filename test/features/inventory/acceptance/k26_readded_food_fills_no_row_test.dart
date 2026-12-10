import 'package:flutter_test/flutter_test.dart';

import 'meal_edit_harness.dart';

// Source: K26 in lib/features/inventory/CRITERIA.md (issue #903). Common
// setup: "100 g Mehl" and "50 g Mehl" from "Mehl" (200 g before, 50 g left).
// Both foods are taken out with their x, "Mehl" is added again with "+
// Lebensmittel hinzufügen", and the editor is saved.

void main() {
  testWidgets('K26: a removed food added again is a new ingredient and fills '
      'no row', (tester) async {
    final app = await pumpMealEdit(
      tester,
      items: [flour('mehl', 200)],
      rows: [
        (name: 'Mehl', grams: 100, from: ['mehl']),
        (name: 'Mehl', grams: 50, from: ['mehl']),
      ],
    );
    expect(app.stock('mehl'), 50);
    await openEditor(tester);

    await removeEditorRow(tester, 0);
    await removeEditorRow(tester, 0);
    await addFoodsInEditor(tester, ['mehl']);
    await saveEditor(tester);

    expect(app.meal.components, hasLength(1), reason: 'one ingredient Mehl');
    expect(
      app.meal.components.single.pendingRecipeIngredient,
      isNull,
      reason: 'the added Mehl fills no row',
    );
    expect(
      app.meal.pendingRecipeIngredients,
      unorderedEquals(['100 g Mehl', '50 g Mehl']),
      reason: 'both rows stay open',
    );
    final added = app.meal.components.single.usedAmount;
    // K26: the editor adds what the Vorrat shows before the save (50 g).
    expect(added, 50, reason: 'added with what the Vorrat holds');
    // Nothing lost, nothing taken twice: the Vorrat held 200 g in total.
    expect(app.stock('mehl'), 200 - added);

    await reopenMeal(tester);
    expect(openRow('100 g Mehl'), findsOneWidget);
    expect(openRow('50 g Mehl'), findsOneWidget);

    await fillOpenRow(tester, '50 g Mehl');

    expect(app.meal.pendingRecipeIngredients, ['100 g Mehl']);
    expect(openRow('50 g Mehl'), findsNothing);
  });

  testWidgets('K26: the only "Mehl" 100 g removed and added again with the '
      'same 100 g: the row "100 g Mehl" is open', (tester) async {
    final app = await pumpMealEdit(
      tester,
      items: [flour('mehl', 200)],
      rows: [
        (name: 'Mehl', grams: 100, from: ['mehl']),
      ],
    );
    expect(app.stock('mehl'), 100);
    await openEditor(tester);

    await removeEditorRow(tester, 0);
    await addFoodsInEditor(tester, ['mehl']);
    await saveEditor(tester);

    expect(storedIngredients(app), ['100 g Mehl']);
    expect(
      app.meal.components.single.pendingRecipeIngredient,
      isNull,
      reason: 'the added Mehl fills no row',
    );
    expect(app.meal.pendingRecipeIngredients, [
      '100 g Mehl',
    ], reason: 'the save is not "nothing changed": the row is open');
    expect(app.stock('mehl'), 100);

    await reopenMeal(tester);
    expect(openRow('100 g Mehl'), findsOneWidget);
  });
}
