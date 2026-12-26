import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

import 'acceptance_harness.dart';
import 'k159_harness.dart';
import 'meal_edit_harness.dart';

// Source: K159 in lib/features/inventory/CRITERIA.md (#1062), the second
// table, same foods, "Butter" from 60 g to 90 g: a weighed meal keeps its
// weight (K24); these are guards and green today.

Future<void> _butterTo90(
  WidgetTester tester,
  PreparedMeal Function(PreparedMeal meal) weighed,
) async {
  final app = await pumpCombinedMeal(tester, weighed: weighed);
  await openEditor(tester);
  await butterTo(tester, 90);
  await saveEditor(tester);
  _app = app;
}

late MealEditApp _app;

void main() {
  testWidgets('K159: a pot weighed at "Gekocht", 300 g: 300 g', (tester) async {
    await _butterTo90(
      tester,
      (meal) => meal.copyWith(finalNetWeight: 300, potTareWeight: 500),
    );

    expect(_app.meal.finalNetWeight, 300);
  });

  testWidgets('K159: "Gewicht ändern" to 300 g: 300 g', (tester) async {
    await _butterTo90(
      tester,
      (meal) => meal.withWeightLeft(300, 1, acceptanceNow),
    );

    expect(_app.meal.finalNetWeight, 300);
  });

  testWidgets('K159: "Gewicht ändern" to 240 g, the same as the sum: 240 g '
      '(it was weighed)', (tester) async {
    await _butterTo90(
      tester,
      (meal) => meal.withWeightLeft(240, 1, acceptanceNow),
    );

    expect(_app.meal.finalNetWeight, 240);
  });

  testWidgets('K159: "Stück" picked at "Gekocht": no weight', (tester) async {
    await _butterTo90(
      tester,
      (meal) => meal.copyWith(servedInPieces: true, finalNetWeight: null),
    );

    expect(_app.meal.finalNetWeight, isNull);
  });

  testWidgets('K159: "Stück" with a food in ml, the ml food removed: still no '
      'weight', (tester) async {
    final app = await pumpCombinedMeal(
      tester,
      withMilk: true,
      weighed: (meal) =>
          meal.copyWith(servedInPieces: true, finalNetWeight: null),
    );
    await openEditor(tester);
    await removeEditorRow(tester, 3, itemId: 'milch');
    await saveEditor(tester);

    expect(app.meal.finalNetWeight, isNull);
  });
}
