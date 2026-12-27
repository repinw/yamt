import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

import 'acceptance_harness.dart';
import 'k159_harness.dart';
import 'meal_edit_harness.dart';

// Source: K159 in lib/features/inventory/CRITERIA.md (#1062), the rows of
// the weighed table with "Gewicht ändern" to 240 g, exactly the sum: a first
// edit changes only the portions to 2, a second change follows. The meal was
// weighed, so it keeps 240 g after both.

Future<MealEditApp> _weighedThenTwoPortions(WidgetTester tester) async {
  final app = await pumpCombinedMeal(
    tester,
    weighed: (meal) => meal.withWeightLeft(240, 1, acceptanceNow),
  );
  await openEditor(tester);
  await portionsTo(tester, 2);
  await saveEditor(tester);
  expect(app.meal.finalNetWeight, 240, reason: 'after the first save');
  expect(app.meal.totalPortions, 2);
  return app;
}

void main() {
  testWidgets('K159: weighed to 240 g, portions to 2, then "Butter" to 90 g: '
      '240 g after both saves, "Portion (120 g)"', (tester) async {
    final app = await _weighedThenTwoPortions(tester);
    await backToVorrat(tester);

    await openEditor(tester);
    await butterTo(tester, 90);
    await saveEditor(tester);

    expect(app.meal.finalNetWeight, 240, reason: 'after the second save');
    expect(await portionFieldAfterReopen(tester), 'Portion (120 g)');
  });

  testWidgets('K159: weighed to 240 g, portions to 2, then the x of "Butter" '
      'on the meal page: 240 g', (tester) async {
    final app = await _weighedThenTwoPortions(tester);
    await reopenMeal(tester);

    await unassignOnDetailPage(tester, 0, itemId: 'butter');

    expect(app.meal.finalNetWeight, 240);
  });

  testWidgets('K159: weighed to 240 g, portions to 2, then "Zeile füllen" '
      'with 60 g "Butter": 240 g', (tester) async {
    final app = await _weighedThenTwoPortions(tester);
    await reopenMeal(tester);
    await unassignOnDetailPage(tester, 0, itemId: 'butter');
    expect(app.meal.finalNetWeight, 240, reason: 'after the x');

    await fillOpenRow(tester, '60 g Butter');

    expect(app.meal.finalNetWeight, 240);
  });
}
