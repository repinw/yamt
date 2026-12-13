import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart';
import 'plan_days_support.dart';

// Source: K32 in lib/features/inventory/CRITERIA.md (#942). Today is
// 2026-12-12, the top reads "Heute · Mittagessen". The row with a past day at
// the top is not covered here.
void main() {
  testWidgets('K32: Vorrat item: "Haferflocken für heute geplant"', (
    tester,
  ) async {
    final item = haferflocken();
    final app = await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: planToday12,
    );
    await openEatPage(tester, grams: 60);

    await tester.tap(planPart);
    await settle(tester);

    expect(app.plans.plans, hasLength(1));
    expect(app.plans.plans.single.mealType, MealType.lunch);
    expect(find.text('Haferflocken für heute geplant'), findsOneWidget);
  });

  testWidgets('K32: cooked meal: "Linsencurry für heute geplant"', (
    tester,
  ) async {
    final meal = preparedMealTestData(
      name: 'Linsencurry',
      totalPortions: 4,
      remainingPortions: 4,
    );
    final app = await pumpVorrat(
      tester,
      items: [haferflocken()],
      openItemId: 'hafer-1',
      now: planToday12,
      preparedMeals: [meal],
      openMealId: meal.id,
    );
    await openMealEatPage(tester);

    await tester.tap(planPart);
    await settle(tester);

    expect(app.plans.plans, hasLength(1));
    expect(find.text('Linsencurry für heute geplant'), findsOneWidget);
  });
}
