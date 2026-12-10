import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_meal_actions_card.dart';

import 'acceptance_harness.dart' show settle;
import 'meal_edit_harness.dart';

// Source: K24 in lib/features/inventory/CRITERIA.md (issue #903). Common
// setup: "100 g Mehl" and "50 g Mehl" from the Vorrat item "Mehl"; the meal
// is weighed at 800 g, then edited.

Future<MealEditApp> _weighedMeal(WidgetTester tester) async {
  final app = await pumpMealEdit(
    tester,
    items: [
      flour('mehl', 200),
      flour('zucker', 500, name: 'Zucker'),
    ],
    rows: [
      (name: 'Mehl', grams: 100, from: ['mehl']),
      (name: 'Mehl', grams: 50, from: ['mehl']),
    ],
    netWeight: 800,
  );
  await openMeal(tester);
  expect(
    find.byKey(EatMealActionsCard.weightKey),
    findsOneWidget,
    reason: 'the weighed meal offers "Gewicht ändern"',
  );
  await tester.binding.handlePopRoute();
  await settle(tester);
  await openEditor(tester);
  return app;
}

Future<void> _expectWeightKept(WidgetTester tester, MealEditApp app) async {
  expect(app.meal.finalNetWeight, 800);
  await reopenMeal(tester);
  expect(
    find.byKey(EatMealActionsCard.weightKey),
    findsOneWidget,
    reason: '"Gewicht ändern" is still offered',
  );
}

void main() {
  testWidgets('K24: the 100 g "Mehl" to 120 g keeps 800 g', (tester) async {
    final app = await _weighedMeal(tester);
    await openRuler(tester, 0);
    await moveRuler(tester, 120);

    await saveEditor(tester);

    expect(storedIngredients(app), ['120 g Mehl', '50 g Mehl']);
    await _expectWeightKept(tester, app);
  });

  testWidgets('K24: the 50 g "Mehl" removed keeps 800 g', (tester) async {
    final app = await _weighedMeal(tester);
    await removeEditorRow(tester, 1);

    await saveEditor(tester);

    expect(storedIngredients(app), ['100 g Mehl']);
    await _expectWeightKept(tester, app);
  });

  testWidgets('K24: a Vorrat food added keeps 800 g', (tester) async {
    final app = await _weighedMeal(tester);
    await addFoodsInEditor(tester, ['zucker']);

    await saveEditor(tester);

    expect(app.meal.components.map((c) => c.name), contains('Zucker'));
    await _expectWeightKept(tester, app);
  });
}
