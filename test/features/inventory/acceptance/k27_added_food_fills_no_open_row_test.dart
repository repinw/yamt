import 'package:flutter_test/flutter_test.dart';

import 'meal_edit_harness.dart';

// Source: K27 in lib/features/inventory/CRITERIA.md (issue #903). A food added
// in the meal editor with "+ Lebensmittel hinzufügen" never fills an open row
// by itself, not even one that was open before the editor was opened.

void main() {
  testWidgets('K27: an added "Test Zwiebeln" fills neither "450 g Test '
      'Zwiebeln" nor "50 g Test Mais"', (tester) async {
    final app = await pumpMealEdit(
      tester,
      items: [flour('zwiebeln', 500, name: 'Test Zwiebeln')],
      // Rows cooked without a Vorrat item stay open.
      rows: [
        (name: 'Test Zwiebeln', grams: 450, from: <String>[]),
        (name: 'Test Mais', grams: 50, from: <String>[]),
      ],
    );
    await openEditor(tester);

    await addFoodsInEditor(tester, ['zwiebeln']);
    await saveEditor(tester);

    expect(app.meal.components, hasLength(1));
    expect(app.meal.components.single.name, 'Test Zwiebeln');
    expect(app.meal.components.single.usedAmount, 100);
    expect(
      app.meal.pendingRecipeIngredients,
      unorderedEquals(['450 g Test Zwiebeln', '50 g Test Mais']),
      reason: 'both rows stay open',
    );
    expect(app.stock('zwiebeln'), 400);

    await reopenMeal(tester);
    expect(openRow('450 g Test Zwiebeln'), findsOneWidget);
    expect(openRow('50 g Test Mais'), findsOneWidget);
  });

  testWidgets('K27: an added "Zwiebeln" leaves the row "50 g Zwiebeln" open, '
      'and "Zeile füllen" fills it', (tester) async {
    final app = await pumpMealEdit(
      tester,
      items: [flour('zwiebeln', 500, name: 'Zwiebeln')],
      rows: [(name: 'Zwiebeln', grams: 50, from: <String>[])],
    );
    await openEditor(tester);

    await addFoodsInEditor(tester, ['zwiebeln']);
    await saveEditor(tester);

    expect(app.meal.components, hasLength(1));
    expect(app.meal.components.single.name, 'Zwiebeln');
    expect(app.meal.components.single.usedAmount, 100);
    expect(app.meal.pendingRecipeIngredients, [
      '50 g Zwiebeln',
    ], reason: 'the row stays open although the name matches exactly');

    await reopenMeal(tester);
    expect(openRow('50 g Zwiebeln'), findsOneWidget);

    await fillOpenRow(tester, '50 g Zwiebeln');

    expect(app.meal.pendingRecipeIngredients, isEmpty);
    expect(openRow('50 g Zwiebeln'), findsNothing);
  });
}
