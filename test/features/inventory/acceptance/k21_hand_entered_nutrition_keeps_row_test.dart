import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meals_controller.dart';

import 'acceptance_harness.dart' show settle;
import 'meal_edit_harness.dart';

// Source: K21 in lib/features/inventory/CRITERIA.md (issue #903, bug 5).
// A meal cooked from the recipe row "150 g Nudeln", filled by the Vorrat
// food "Barilla Fusilli" (150 g).
//
// No screen of the app hands over hand-entered nutrition for an ingredient
// of an edited meal (the meal editor never does), so the save of the edit is
// made through the public controller call the editor's save runs
// (updatePreparedMealDetails) with the nutrition values entered by hand; the
// removal afterwards is the x of the detail page.
const _byHand = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
  per100Kcal: 350,
  per100Fat: 2,
  per100Carbs: 70,
  per100Sugar: 3,
  per100Protein: 12,
  per100Salt: 0.01,
);

void main() {
  testWidgets('K21: after an edit with hand-entered nutrition, removing '
      '"Barilla Fusilli" opens "150 g Nudeln", not "150 g Barilla Fusilli"', (
    tester,
  ) async {
    final app = await pumpMealEdit(
      tester,
      items: [
        flour('fusilli', 400, name: 'Barilla Fusilli'),
        flour('tomaten', 400, name: 'Tomaten'),
      ],
      rows: [
        (name: 'Nudeln', grams: 150, from: ['fusilli']),
        (name: 'Tomaten', grams: 200, from: ['tomaten']),
      ],
    );
    final saved = await app.container
        .read(preparedMealsControllerProvider.notifier)
        .updatePreparedMealDetails(
          mealId: 'meal-1',
          name: 'Nudelpfanne',
          totalPortions: 4,
          items: const [
            PreparedMealItemInput(
              itemId: 'fusilli',
              usedAmount: 150,
              manualNutrition: _byHand,
            ),
            PreparedMealItemInput(itemId: 'tomaten', usedAmount: 200),
          ],
        );
    expect(saved, isTrue, reason: 'the edit is saved');
    await settle(tester);

    await openMeal(tester);
    await unassignOnDetailPage(tester, 0, itemId: 'fusilli');

    expect(openRow('150 g Nudeln'), findsOneWidget);
    expect(openRow('150 g Barilla Fusilli'), findsNothing);
    expect(app.meal.pendingRecipeIngredients, ['150 g Nudeln']);
  });
}
