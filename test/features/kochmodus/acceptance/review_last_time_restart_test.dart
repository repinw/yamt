// F22, P34: a cooking started from "Wie letztes Mal" after the answer "Bei
// 350 g bleiben" ("So lassen?") is cooked on after the app restarted: the
// answer is gone with the app, yet the lines, the step texts and the tiles of
// the steps must be those of the cooking, not those of the last time without
// the answer.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/application/last_time_answers.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/inventory/data/cooked_meal_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/kitchen_utensils/application/kitchen_utensil_list_provider.dart';
import 'package:yamt/features/kochmodus/application/cook_run_shopping_service.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';

import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../presentation/controllers/kochmodus_controller_harness.dart';
import 'version_cooking_harness.dart';

const _target = KochmodusTarget.recipe(
  recipeId: versionCookingRecipeId,
  versionId: lastCookVersionId,
  portions: 4,
);

// Last time: for 6, 350 g Reis (the Original makes 200 g for 4).
RecipeLastCook _record() => RecipeLastCook(
  recipeId: versionCookingRecipeId,
  versionId: lastCookVersionId,
  cookedAt: DateTime.utc(2026, 12, 22, 12),
  cookingId: 'cook-1',
  runPortions: 6,
  meals: [
    RecipeLastCookMeal(mealId: 'cook-1-pan', portions: 6, inPieces: false),
  ],
  total: const NutritionFacts(kcal: 3000, fat: 60, carbs: 400, protein: 120),
  lines: const [
    RecipeLastCookLine(
      text: '200 g Reis',
      index: 1,
      amount: 350,
      unit: TemplateIngredientUnit.gram,
      state: RecipeLastCookLineState.taken,
    ),
    RecipeLastCookLine(
      text: 'Salz',
      index: 2,
      state: RecipeLastCookLineState.taken,
    ),
  ],
  steps: const ['Kochen'],
  basePortions: 4,
);

// The app started anew over the household of [h]: nothing is kept in memory.
ProviderContainer _restarted(VersionCookingHarness h) {
  final shopping = FakeShoppingListRepository();
  addTearDown(shopping.dispose);
  final container = ProviderContainer(
    overrides: [
      cookRunRepositoryProvider.overrideWithValue(h.cook.runs),
      inventoryItemRepositoryProvider.overrideWithValue(h.cook.inventory),
      cookedMealRepositoryProvider.overrideWithValue(h.cook.meals),
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        h.cook.templates,
      ),
      recipeVersionRepositoryProvider.overrideWithValue(h.versions),
      recipeLastCookRepositoryProvider.overrideWithValue(h.lastCooks),
      kitchenUtensilListProvider.overrideWith(
        (ref) => Stream.fromFuture(Future.value([utensil('pot-a')])),
      ),
      firebaseAuthProvider.overrideWithValue(
        FakeSignedInAuth(FakeSignedInUser('uid-1', displayName: 'Ada')),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => kochmodusNow),
      cookRunShoppingServiceProvider.overrideWith(
        (ref) => CookRunShoppingService(
          runs: h.cook.runs,
          shopping: ShoppingListNamesService(
            shopping,
            ShoppingListWriter(shopping, iconOfItem: (_) => null),
            now: () => kochmodusNow,
          ),
          parser: const TemplateIngredientParser(),
          icons: ref.watch(itemIconsProvider.notifier),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<KochmodusView> _viewOf(
  ProviderContainer container,
  KochmodusTarget target,
) async {
  final provider = kochmodusControllerProvider(target);
  container.listen(provider, (_, _) {});
  await container.read(provider.future);
  await pumpEventQueue();
  return container.read(provider).requireValue!;
}

void main() {
  test('F22: after "So lassen?" and a restart of the app the cooking still '
      'has its lines, its step texts and the tiles of its steps', () async {
    final household = await VersionCookingHarness.open();
    await household.lastCooks.save(_record());
    // "Bei 350 g bleiben" for "200 g Reis" (the first line).
    household.container
        .read(lastTimeAnswersStateProvider('cook-1').notifier)
        .keep(0);
    final controller = await household.openPage(_target);
    // The first change stores the cooking; the app dies after it.
    await controller.change((run) => run);
    await household.settle();
    final before = household.view(_target)!;
    final runId = before.run.id;
    expect(before.run.lines.first.text, '350 g Reis');

    final after = await _viewOf(
      _restarted(household),
      KochmodusTarget.run(runId),
    );

    expect(
      [for (final line in after.run.lines) line.text],
      [for (final line in before.run.lines) line.text],
    );
    expect(after.textPortions, before.textPortions);
    expect(
      [
        for (final step in after.guide)
          [for (final line in step.uses) line.line.id],
      ],
      [
        for (final step in before.guide)
          [for (final line in step.uses) line.line.id],
      ],
    );
    expect(
      [for (final line in after.lines) (line.line.id, line.line.text)],
      [for (final line in before.lines) (line.line.id, line.line.text)],
    );
  });
}
