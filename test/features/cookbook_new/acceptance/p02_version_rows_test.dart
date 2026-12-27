// P2 (versions and minimums): what a plan carries when the recipe has a
// Fassung. Today is Wednesday 2026-12-23. The plan is made through the sheet
// "Für welche Tage?" (P1); the plans are read in the data layer of the
// account.
//
// Rows of the P2 table covered here:
//   version "Scharf" selected, never cooked, its estimate 380: 380 kcal,
//     estimated, the plan keeps "Scharf";
//   version "Scharf" selected, cooked, 410 kcal: 410 kcal, the plan keeps
//     "Scharf";
//   "Wie letztes Mal" selected: the values of the last cooking;
//   the long press on the Kochbuch row plans the version the row shows (B39:
//     the version cooked last);
//   a value the last cooking keeps as a minimum stays a minimum on the plan.
//
// No window about missing ingredients comes after planning (P5, own file).
//
// Red for the right reason today: a plan takes the values of the Original
// whichever Fassung the page shows (324 kcal, no version id), and a plan
// keeps no minimum mark.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/inventory/data/recipe_version_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_plan_needs_dialog.dart';

import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'recipe_plan_harness.dart';
import 'version_harness.dart' show versionOf;

const _withFiber = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 100,
  per100Fat: 1,
  per100Carbs: 10,
  per100Protein: 5,
  per100Fiber: 6,
);
const _withoutFiber = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 100,
  per100Fat: 1,
  per100Carbs: 10,
  per100Protein: 5,
);

final _d20 = DateTime.utc(2026, 12, 20, 18);
final _d22 = DateTime.utc(2026, 12, 22, 18);

/// The household scope of the world's kitchen.
HouseholdDataScope _scope(PlanWorld world) => (
  householdId: 'h1',
  firestore: world.app.kitchen.firestore,
  cipher: world.app.kitchen.cipher,
);

/// The world of "Shakshuka" (estimate 324) with the Fassung "Scharf" (its own
/// estimate 380).
Future<PlanWorld> _open(
  WidgetTester tester, {
  List<RecipeLastCook> lastCooks = const [],
  List<String>? scharfLines,
}) async {
  final world = await PlanWorld.open(tester, lastCooks: lastCooks);
  final scharf = versionOf(
    withEstimate(
      scharfLines == null
          ? shakshuka()
          : listRecipe('shakshuka', 'Shakshuka', lines: scharfLines),
      kcal: 380,
      protein: 20,
      carbs: 18,
      fat: 24,
    ),
    id: 'scharf',
    name: 'Scharf',
  );
  await world.real(
    () => RecipeVersionRepository(scope: _scope(world)).save(scharf),
  );
  return world;
}

Future<List<CalorieEntry>> _entries(PlanWorld world) => world.real(
  () => world.app.container
      .read(plannedEntryRepositoryProvider)
      .loadPlannedEntries(dec(1), dec(31)),
);

/// Opens the recipe page, shows the Fassung [versionKey] and plans
/// Thursday through the sheet.
Future<void> _planVersion(
  WidgetTester tester,
  PlanWorld world,
  String versionKey,
) async {
  await world.start(tester);
  await world.app.openRecipe(tester, 'shakshuka');
  await tester.tap(find.byKey(const ValueKey<String>('recipe-version')));
  await world.app.settle(tester);
  await tester.tap(find.byKey(ValueKey<String>('recipe-version-$versionKey')));
  await world.app.settle(tester);
  await world.openSheet(tester);
  await tester.tap(find.byKey(PlanKeys.day(24)));
  await world.app.settle(tester);
  await tester.tap(find.byKey(PlanKeys.submit));
  await world.app.settle(tester);
}

Future<void> _recordFibreMinimum(PlanWorld world) => world.real(() async {
  final service = RecipeLastCookService(
    repository: RecipeLastCookRepository(scope: _scope(world)),
    clock: () => DateTime.utc(2026, 12, 22, 18),
  );
  await service.recordSavedMeal(
    recipe: shakshuka(),
    meal: labeledMealTestData(
      ingredients: [
        labeledIngredientTestData(
          labeledFoodTestData(
            id: 'linsen',
            name: 'Linsen',
            grams: 500,
            label: _withFiber,
          ),
          100,
        ),
        labeledIngredientTestData(
          labeledFoodTestData(
            id: 'zwiebel',
            name: 'Zwiebel',
            grams: 500,
            label: _withoutFiber,
          ),
          100,
        ),
      ],
    ),
  );
});

void main() {
  testWidgets('P2: "Scharf" shown, never cooked: its estimate 380, estimated, '
      'the plan keeps "Scharf"', (tester) async {
    final world = await _open(tester);

    await _planVersion(tester, world, 'scharf');

    final plan = (await _entries(world)).single;
    expect(plan.totalKcal, 380);
    expect(plan.nutritionEstimated, isTrue);
    expect(plan.bundleSourceTemplateId, 'shakshuka');
    expect(plan.bundleSourceVersionId, 'scharf');
  });

  testWidgets('P2: "Scharf" shown, cooked with 410 kcal: 410 kcal, not '
      'estimated, the plan keeps "Scharf"', (tester) async {
    final world = await _open(
      tester,
      lastCooks: [
        lastCookOf('shakshuka', cookedAt: _d22, versionId: 'scharf', kcal: 410),
      ],
    );

    await _planVersion(tester, world, 'scharf');

    final plan = (await _entries(world)).single;
    expect(plan.totalKcal, 410);
    expect(plan.nutritionEstimated, isFalse);
    expect(plan.bundleSourceVersionId, 'scharf');
  });

  testWidgets('P2: "Wie letztes Mal" shown: the values of the last cooking '
      '(351 kcal), not estimated', (tester) async {
    final world = await _open(
      tester,
      lastCooks: [
        lastCookOf(
          'shakshuka',
          cookedAt: _d22,
          kcal: 351,
          fat: 22,
          carbs: 17,
          protein: 22,
        ),
      ],
    );

    await _planVersion(tester, world, 'last-cook');

    final plan = (await _entries(world)).single;
    expect(plan.totalKcal, 351);
    expect(plan.totalFat, 22);
    expect(plan.nutritionEstimated, isFalse);
  });

  testWidgets('P2, P4: the long press on its row plans the version the row '
      'shows: "Scharf" cooked last, 410 kcal', (tester) async {
    final world = await _open(
      tester,
      lastCooks: [
        lastCookOf('shakshuka', cookedAt: _d20, kcal: 351),
        lastCookOf(
          'shakshuka',
          cookedAt: _d22,
          versionId: 'scharf',
          kcal: 410,
          cookingId: 'c2',
        ),
      ],
    );
    await world.start(tester);
    expect(valuesOfRow(tester, 'shakshuka').kcalText, '410 kcal');

    await tester.longPress(find.byKey(ListKeys.row('shakshuka')));
    await world.app.settle(tester);
    await world.app.tapText(tester, 'Planen');
    await tester.tap(find.byKey(PlanKeys.day(24)));
    await world.app.settle(tester);
    await tester.tap(find.byKey(PlanKeys.submit));
    await world.app.settle(tester);

    final plan = (await _entries(world)).single;
    expect(plan.totalKcal, 410);
    expect(plan.nutritionEstimated, isFalse);
    expect(plan.bundleSourceVersionId, 'scharf');
  });

  testWidgets('P2, LK3: a fibre value the last cooking keeps as a minimum '
      'stays a minimum on the plan', (tester) async {
    final world = await _open(tester);
    await _recordFibreMinimum(world);
    await world.start(tester);
    await world.planOnPage(tester, [24]);

    final details = (await _entries(world)).single.nutrientDetails;
    expect(details?.per100Fiber, isNotNull);
    expect(details?.atLeast, contains(Nutrient.fiber));
  });

  testWidgets('P2, P4: the long press on a row whose Fassung was cooked '
      'last plans that Fassung and asks nothing about ingredients (P5)', (
    tester,
  ) async {
    final world = await _open(
      tester,
      scharfLines: const ['300 g Reis', '1 Dose Mais'],
      lastCooks: [
        lastCookOf('shakshuka', cookedAt: _d22, versionId: 'scharf', kcal: 410),
      ],
    );
    await world.start(tester);

    await tester.longPress(find.byKey(ListKeys.row('shakshuka')));
    await world.app.settle(tester);
    await world.app.tapText(tester, 'Planen');
    await tester.tap(find.byKey(PlanKeys.day(24)));
    await world.app.settle(tester);
    await tester.tap(find.byKey(PlanKeys.submit));
    await world.app.settle(tester);

    expect(find.byType(ShoppingPlanNeedsDialog), findsNothing);
    expect(find.textContaining('fehlt'), findsNothing);
    final plan = (await _entries(world)).single;
    expect(plan.bundleSourceVersionId, 'scharf');
  });

  testWidgets('P2, LK3, inventory K152: a minimum of the last cooking stays '
      'a minimum on the plan when it is eaten as planned', (tester) async {
    final world = await _open(tester);
    await _recordFibreMinimum(world);
    await world.start(tester);
    final ids = await world.planOnPage(tester, [24]);

    await world.openDiaryOn(tester, 24);
    await world.tickOff(tester, ids.single);

    final eaten = await world.eaten(24);
    final details = eaten.single.nutrientDetails;
    expect(details?.per100Fiber, isNotNull);
    expect(details?.atLeast, contains(Nutrient.fiber));
  });

  testWidgets('P4 (Vorlage page): a Vorlage planned from its page on two '
      'days with a meal makes one Vorlage plan per day in that meal', (
    tester,
  ) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [listVorlage('bowl', 'Linsen-Bowl', kcal: 412)],
    );
    await world.start(tester);

    final ids = await world.planOnPage(
      tester,
      [24, 26],
      recipeId: 'bowl',
      meal: MealType.lunch,
    );

    expect(ids, hasLength(2));
    final plans = await world.plans();
    expect(plans.map((plan) => plan.day.day), [24, 26]);
    expect(plans.every((plan) => plan.meal == MealType.lunch), isTrue);
    expect(plans.every((plan) => plan.kcal == 412), isTrue);
    final entries = await _entries(world);
    expect(entries.every((e) => e.bundleSourceTemplateId == 'bowl'), isTrue);
  });

  testWidgets('RP11, RP3: "Scharf" planned while only the Original is in the '
      'Vorrat: not linked, it shows its own estimate with "≈"', (tester) async {
    final world = await _open(tester);
    await world.start(tester);
    await world.cook(tester);
    // Planned in the evening, after the cooking of the afternoon.
    world.now = DateTime(2026, 12, 23, 20);

    await _planVersion(tester, world, 'scharf');

    final plan = (await world.plans()).single;
    expect(plan.linkedMealId, isNull, reason: 'another version');
    expect((plan.kcal, plan.estimated), (380.0, true));
    expect((await _entries(world)).single.bundleSourceVersionId, 'scharf');
  });

  testWidgets('RP3, RP7: a plan of "Scharf" that is not linked follows its '
      'Fassung: when "Scharf" is cooked, it shows that cooking, no "≈"', (
    tester,
  ) async {
    final world = await _open(tester);
    await world.start(tester);
    await world.cook(tester);
    world.now = DateTime(2026, 12, 23, 20);
    await _planVersion(tester, world, 'scharf');
    expect((await world.plans()).single.estimated, isTrue);

    await world.real(
      () => RecipeLastCookRepository(scope: _scope(world)).save(
        lastCookOf(
          'shakshuka',
          cookedAt: DateTime.utc(2026, 12, 23, 21),
          versionId: 'scharf',
          kcal: 410,
          cookingId: 'c-scharf',
        ),
      ),
    );
    await world.app.settle(tester);
    await tester.pump(const Duration(seconds: 2));
    await world.app.settle(tester);

    final plan = (await world.plans()).single;
    expect((plan.kcal, plan.estimated), (410.0, false));
  });

  testWidgets('RP3: a plan of "Scharf" that is not linked follows the Fassung '
      'when its estimate changes', (tester) async {
    final world = await _open(tester);
    await world.start(tester);
    await _planVersion(tester, world, 'scharf');
    expect((await world.plans()).single.kcal, 380);

    await world.real(
      () => RecipeVersionRepository(scope: _scope(world)).save(
        versionOf(
          withEstimate(shakshuka(), kcal: 450, protein: 20, carbs: 18, fat: 24),
          id: 'scharf',
          name: 'Scharf',
        ),
      ),
    );
    await world.app.settle(tester);
    await tester.pump(const Duration(seconds: 2));
    await world.app.settle(tester);

    final plan = (await world.plans()).single;
    expect((plan.kcal, plan.estimated), (450.0, true));
  });
}
