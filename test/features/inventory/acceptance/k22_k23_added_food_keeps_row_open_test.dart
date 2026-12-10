import 'package:flutter_test/flutter_test.dart';

import 'meal_edit_harness.dart';

// Source: K22 and K23 in lib/features/inventory/CRITERIA.md (issue #903).
// A meal of "100 g Mehl" with one more open recipe row; the Vorrat holds the
// food of that row. The editor adds the food with "+ Lebensmittel
// hinzufügen"; the open row must stay open.

List<String> _names(MealEditApp app) => [
  for (final component in app.meal.components) component.name,
];

void main() {
  testWidgets('K22: an added "Salz" is an ingredient of its own, the row '
      '"Salz" stays open, and "Zeile füllen" fills it', (tester) async {
    final app = await pumpMealEdit(
      tester,
      items: [
        flour('mehl', 500),
        flour('salz', 500, name: 'Salz'),
      ],
      rows: [
        (name: 'Mehl', grams: 100, from: ['mehl']),
      ],
      openRows: ['Salz'],
    );
    await openEditor(tester);

    await addFoodsInEditor(tester, ['salz']);
    await saveEditor(tester);

    expect(_names(app), contains('Salz'), reason: 'Salz is an ingredient');
    expect(app.meal.pendingRecipeIngredients, [
      'Salz',
    ], reason: 'the row "Salz" is still open');
    await reopenMeal(tester);
    expect(openRow('Salz'), findsOneWidget);

    await fillOpenRow(tester, 'Salz');

    expect(app.meal.pendingRecipeIngredients, isEmpty);
    expect(openRow('Salz'), findsNothing);
  });

  testWidgets('K23: an added "Zwiebeln" in grams is an ingredient of its '
      'own, the row "2 Zwiebeln" stays open', (tester) async {
    final app = await pumpMealEdit(
      tester,
      items: [
        flour('mehl', 500),
        flour('zwiebeln', 500, name: 'Zwiebeln'),
      ],
      rows: [
        (name: 'Mehl', grams: 100, from: ['mehl']),
      ],
      openRows: ['2 Zwiebeln'],
    );
    await openEditor(tester);

    await addFoodsInEditor(tester, ['zwiebeln']);
    await saveEditor(tester);

    expect(_names(app), contains('Zwiebeln'));
    expect(app.meal.pendingRecipeIngredients, ['2 Zwiebeln']);
    await reopenMeal(tester);
    expect(openRow('2 Zwiebeln'), findsOneWidget);
  });
}
