// recipePlanValues: what one portion of a recipe plan counts (cookbook_new
// P2, diary RP1, RP3, RP7).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_values.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import 'recipe_plan_fixtures.dart';

void main() {
  test('P2: a cooked version counts its last cooking, not estimated', () {
    final values = recipePlanValues(recipeOf(), null, [
      cookOf(cookedAt: dec(20)),
    ]);

    expect(values!.estimated, isFalse);
    expect(values.facts.kcal, 351);
    expect(values.facts.fat, 22);
    expect(values.facts.carbs, 17);
    expect(values.facts.protein, 22);
  });

  test('P2: a version counts its own last cooking, not the original', () {
    final values = recipePlanValues(recipeOf(), 'scharf', [
      cookOf(cookedAt: dec(20)),
      cookOf(versionId: 'scharf', cookedAt: dec(19), kcal: 1640),
    ]);

    expect(values!.facts.kcal, 410);
    expect(values.estimated, isFalse);
  });

  test('P2: never cooked counts the estimate, estimated', () {
    final values = recipePlanValues(recipeOf(), null, const []);

    expect(values!.estimated, isTrue);
    expect(values.facts.kcal, 324);
    expect(
      (values.facts.fat, values.facts.carbs, values.facts.protein),
      (21, 16, 19),
    );
  });

  test('P2: the cooking of another recipe does not count', () {
    final values = recipePlanValues(recipeOf(), null, [
      cookOf(recipeId: 'other', cookedAt: dec(20)),
    ]);

    expect(values!.estimated, isTrue);
    expect(values.facts.kcal, 324);
  });

  test('a never cooked version has no values', () {
    expect(
      recipePlanValues(recipeOf(), 'scharf', [cookOf(cookedAt: dec(20))]),
      isNull,
    );
  });

  test('P3: no estimate and no cooking give no values', () {
    expect(recipePlanValues(recipeOf(estimate: false), null, const []), isNull);
  });

  test('P3: an estimate of other lines or portions gives no values', () {
    final stale = recipeOf().copyWith(
      recipeIngredients: ['1 Zwiebel', '4 Eier', '1 Chili'],
    );
    final otherPortions = recipeOf().copyWith(totalPortions: 6);

    expect(recipePlanValues(stale, null, const []), isNull);
    expect(recipePlanValues(otherPortions, null, const []), isNull);
  });

  test('a cooking without kcal gives no values', () {
    expect(
      recipePlanValues(recipeOf(), null, [
        cookOf(cookedAt: dec(20), kcal: null),
      ]),
      isNull,
    );
  });

  group('what a plan carries besides kcal and the macros (P2, LK3)', () {
    // Cooked for 4 portions: per portion 351 kcal, F 22, KH 17, E 22, saturated
    // fat 6, sugar 3, fibre 2.5, salt 0.5; no food gave polyunsaturated fat.
    RecipeLastCook cooking() => RecipeLastCook(
      recipeId: 'shakshuka',
      versionId: null,
      cookedAt: dec(20),
      cookingId: 'c1',
      runPortions: 4,
      meals: [RecipeLastCookMeal(mealId: 'm1', portions: 4, inPieces: false)],
      total: const NutritionFacts(
        kcal: 1404,
        fat: 88,
        saturatedFat: 24,
        carbs: 68,
        sugar: 12,
        fiber: 10,
        protein: 88,
        salt: 2,
      ),
      lines: const [],
    );

    CalorieEntry planOfValues(RecipePlanValues values) => newRecipePlan(
      id: 'plan',
      recipe: recipeOf(),
      versionId: null,
      values: values,
      mealType: MealType.dinner,
      loggedAt: dec(24),
      now: dec(20),
    );

    test('P2: a plan of a cooking keeps every value of one portion, an '
        'unknown one stays empty', () {
      final plan = planOfValues(
        recipePlanValues(recipeOf(), null, [cooking()])!,
      );

      // A recipe plan counts as 100 g, so its values per 100 are its totals.
      final details = plan.nutrientDetails!;
      expect(details.per100SaturatedFat, 6);
      expect(details.per100Sugar, 3);
      expect(details.per100Fiber, 2.5);
      expect(details.per100Salt, 0.5);
      expect(details.per100PolyunsaturatedFat, isNull);
      expect(plan.totalKcal, 351);
    });

    test('P2: a plan of the AI estimate has no other values than kcal, fat, '
        'carbs and protein', () {
      final plan = planOfValues(recipePlanValues(recipeOf(), null, const [])!);

      expect(plan.nutritionEstimated, isTrue);
      expect(plan.nutrientDetails, isNull);
      expect(plan.totalKcal, 324);
    });

    test('LK3: fat, carbs and protein that no food gave count as 0 in the '
        'plan, every other unknown value stays empty', () {
      final onlyKcal = RecipeLastCook(
        recipeId: 'shakshuka',
        versionId: null,
        cookedAt: dec(20),
        cookingId: 'c1',
        runPortions: 4,
        meals: [RecipeLastCookMeal(mealId: 'm1', portions: 4, inPieces: false)],
        total: const NutritionFacts(kcal: 1404, sugar: 12),
        lines: const [],
      );

      final plan = planOfValues(
        recipePlanValues(recipeOf(), null, [onlyKcal])!,
      );

      expect((plan.totalFat, plan.totalCarbs, plan.totalProtein), (0, 0, 0));
      expect(plan.nutrientDetails!.per100Sugar, 3);
      expect(plan.nutrientDetails!.per100Salt, isNull);
    });
  });
}
