// What an open plan of a Fassung takes (cookbook_new P2, P4; inventory K152):
// the plan counts the lines of its Fassung, swapped, added and left out
// included; a Fassung that is unknown or deleted falls back to the Original.
// Read through the public entry, openPlanDemandProvider, and through the
// shopping needs that are built from it (the names the offer and the
// shopping suggestions show).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/inventory_plan_demand_provider.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/application/recipe_versions.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_demand.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_shopping.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_values.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';

import '../../../helpers/fake_vorrat_lists.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../calories/support/fake_planned_entry_repository.dart';

final _today = DateTime(2026, 12, 23, 9);

PreparedMeal _stew() => preparedMealTestData(id: 'stew').copyWith(
  name: 'Eintopf',
  components: const [],
  recipeIngredients: const ['500 g Hackfleisch', '200 g Karotten', '1 Zwiebel'],
);

/// "Scharf": the Hackfleisch swapped for Putenhack, a Chili added, the
/// Zwiebel left out.
RecipeVersion _scharf() => RecipeVersion(
  id: 'scharf',
  recipeId: 'stew',
  name: 'Scharf',
  createdAt: DateTime.utc(2026, 12, 20),
  updatedAt: DateTime.utc(2026, 12, 20),
  portions: 3,
  ingredients: const [
    '500 g Putenhack',
    '200 g Karotten',
    '1 Zwiebel',
    '1 Chili',
  ],
  originals: const ['500 g Hackfleisch', '200 g Karotten', '1 Zwiebel', null],
  steps: const [],
  ignoredIngredients: const ['1 Zwiebel'],
  lineWeights: const {},
  amountConversions: const {},
);

CalorieEntry _plan({String? versionId}) => newRecipePlan(
  id: 'plan-1',
  recipe: _stew(),
  versionId: versionId,
  values: (
    facts: const NutritionFacts(kcal: 300),
    estimated: true,
    atLeast: const {},
  ),
  mealType: MealType.dinner,
  loggedAt: DateTime(2026, 12, 24, 12),
  now: _today,
).copyWith(userId: 'user-1');

ProviderContainer _container({
  required CalorieEntry plan,
  List<RecipeVersion> versions = const [],
}) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => _today),
      inventoryItemsProvider.overrideWith(
        () => FakeInventoryItems(Stream.value(const [])),
      ),
      preparedMealsProvider.overrideWith(
        () => FakePreparedMeals(Stream.value(const [])),
      ),
      preparedMealTemplatesProvider.overrideWith(
        (ref) => Stream.value([_stew()]),
      ),
      allRecipeVersionsProvider.overrideWith((ref) => Stream.value(versions)),
      cookRunReservationsProvider.overrideWith(
        (ref) => Stream.value(const <String, int>{}),
      ),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(plans: [plan]),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.listen(openPlanDemandProvider, (_, _) {});
  return container;
}

Future<Set<String>> _foodsOf(ProviderContainer container) async {
  final demand = await container.read(openPlanDemandProvider.future);
  return {
    for (final PlanUnstockedIngredient food
        in demand.unstockedIngredientsByPlanId['plan-1'] ??
            const <PlanUnstockedIngredient>[])
      food.name,
  };
}

void main() {
  test('P2: a plan of the Original takes the lines of the Original', () async {
    final container = _container(plan: _plan(), versions: [_scharf()]);

    expect(await _foodsOf(container), {'Hackfleisch', 'Karotten', 'Zwiebel'});
  });

  test('P2: a plan of "Scharf" takes its lines: swapped, added, and without '
      'what it leaves out', () async {
    final container = _container(
      plan: _plan(versionId: 'scharf'),
      versions: [_scharf()],
    );

    expect(await _foodsOf(container), {'Putenhack', 'Karotten', 'Chili'});
  });

  test('P2: a plan of a Fassung that is not there any more takes the lines '
      'of the Original', () async {
    final container = _container(plan: _plan(versionId: 'gone'));

    expect(await _foodsOf(container), {'Hackfleisch', 'Karotten', 'Zwiebel'});
  });

  test(
    'P2: a plan of a Fassung of another recipe takes the Original',
    () async {
      final other = RecipeVersion(
        id: 'scharf',
        recipeId: 'soup',
        name: 'Scharf',
        createdAt: DateTime.utc(2026, 12, 20),
        updatedAt: DateTime.utc(2026, 12, 20),
        portions: 2,
        ingredients: const ['1 Gurke'],
        originals: const [null],
        steps: const [],
        ignoredIngredients: const [],
        lineWeights: const {},
        amountConversions: const {},
      );
      final container = _container(
        plan: _plan(versionId: 'scharf'),
        versions: [other],
      );

      expect(await _foodsOf(container), {'Hackfleisch', 'Karotten', 'Zwiebel'});
    },
  );

  test('P2: the shopping needs of a plan of "Scharf" name the foods of '
      '"Scharf"', () async {
    final plan = _plan(versionId: 'scharf');
    final container = _container(plan: plan, versions: [_scharf()]);
    final demand = await container.read(openPlanDemandProvider.future);

    final needs = inventoryShoppingPlanNeeds([plan], demand, const []);

    expect(needs.map((need) => need.name).toSet(), {
      'Putenhack',
      'Karotten',
      'Chili',
    });
  });
}
