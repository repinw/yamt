import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import 'k159_harness.dart';
import 'meal_edit_harness.dart';

// Source: K159 in lib/features/inventory/CRITERIA.md (#1062), the rows "On the
// meal's page, without the meal editor": the x of "Butter" in the box
// "Zutaten", then the open row filled again with 60 g "Butter".

Future<MealEditApp> _open(
  WidgetTester tester, {
  PreparedMeal Function(PreparedMeal meal)? weighed,
}) async {
  final app = await pumpCombinedMeal(tester, weighed: weighed);
  await openMeal(tester);
  return app;
}

void main() {
  testWidgets('K159: the x of "Butter" on the meal page: 180 g', (
    tester,
  ) async {
    final app = await _open(tester);

    await unassignOnDetailPage(tester, 0, itemId: 'butter');

    expect(app.meal.pendingRecipeIngredients, ['60 g Butter']);
    expect(app.meal.finalNetWeight, 180);
  });

  testWidgets('K159: the open row filled again with 60 g "Butter": 240 g', (
    tester,
  ) async {
    final app = await _open(tester);
    await unassignOnDetailPage(tester, 0, itemId: 'butter');

    await fillOpenRow(tester, '60 g Butter');

    expect(app.meal.pendingRecipeIngredients, isEmpty);
    expect(app.meal.finalNetWeight, 240);
  });

  testWidgets('K159: weighed with a pot, 300 g: 300 g after the x and after '
      'the fill', (tester) async {
    final app = await _open(
      tester,
      weighed: (meal) => meal.copyWith(finalNetWeight: 300, potTareWeight: 500),
    );

    await unassignOnDetailPage(tester, 0, itemId: 'butter');
    expect(app.meal.finalNetWeight, 300, reason: 'after the x');
    await fillOpenRow(tester, '60 g Butter');

    expect(app.meal.finalNetWeight, 300, reason: 'after the fill');
  });
}
