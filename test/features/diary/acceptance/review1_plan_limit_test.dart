import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

import 'am_harness.dart';

// Review 1 of #1062, finding 6: a plan has taken nothing from the Vorrat yet,
// so a food plan has no stock limit; only the Vorrat entry that is eaten does.

CalorieEntry _skyrPlan() {
  final at = DateTime(2026, 12, 13, 8);
  return CalorieEntry.create(
    id: entryId,
    userId: 'user-1',
    name: 'Skyr Natur',
    mealType: MealType.breakfast,
    consumedAmount: 150,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 62,
    per100Protein: 12,
    per100Carbs: 4,
    per100Fat: 0.2,
    sourceInventoryItemId: 'skyr',
    sourceInventoryAmountToRestore: 150,
    loggedAt: at,
    createdAt: at,
    updatedAt: at,
  );
}

void main() {
  testWidgets('6: plan Skyr 150 g for tomorrow, 0 g left in the Vorrat: 200 g '
      'keeps "Plan speichern" open', (tester) async {
    await openPlan(tester, _skyrPlan(), vorrat: [skyr(left: 0)]);
    expectDock(tester);
    await tapNumber(tester);
    await typeNumber(tester, '200');
    expect(numberText(tester), '200');
    expect(mainText(tester), contains('Plan speichern'));
    expect(
      mainEnabled(tester),
      isTrue,
      reason: 'a plan takes nothing from the Vorrat today',
    );
  });
}
