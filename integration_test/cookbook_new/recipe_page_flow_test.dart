import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/closed_day_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/'
    'cookbook_remove_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_editor_page.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_plan_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_entry_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_row.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_ingredient_tile.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_nutrition_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_version_summary.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/data/recipe_version_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_plan_days_sheet.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_plan_needs_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_planned_entry_repository.dart';
import '../../test/features/cookbook_new/acceptance/recipe_page_harness.dart'
    show textOf;
import '../../test/features/cookbook_new/acceptance/version_store.dart';
import '../../test/features/kochmodus/kochmodus_fixtures.dart';
import '../../test/features/recipes/cook_run_fixtures.dart';
import '../../test/features/shoppinglist/support/fake_shopping_list_repository.dart';
import '../../test/helpers/fake_cook_run_repository.dart';
import '../../test/helpers/fake_meal_stock_repository.dart';
import '../../test/helpers/fake_prepared_meal_template_repository.dart';
import '../../test/helpers/fake_recipe_assignment_client.dart';
import '../../test/helpers/fake_recipe_estimate_client.dart';
import '../../test/helpers/fake_signed_in_user.dart';
import '../../test/helpers/inventory_item_whole_list_writes.dart';
import '../../test/helpers/memory_app_preferences.dart';
import '../../test/helpers/rueckfrage_confirm_dialog_utils.dart';

const _cookPageKey = ValueKey<String>('cook-page');
const _runPageKey = ValueKey<String>('run-page');

/// The menu "⋯" in the head of the recipe page (R8) and its entries: the
/// keys of "Bearbeiten" and "Entfernen" are the ones the page has always had.
const _menuKey = ValueKey<String>('recipe-menu');
const _removeKey = ValueKey<String>('recipe-remove');

/// Opens the menu "⋯" and taps the entry with [entry].
Future<void> _tapMenuEntry(WidgetTester tester, Key entry) async {
  await tester.tap(find.byKey(_menuKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(entry));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('"Vorbereiten" opens "Zuweisen" with the chosen portions', (
    tester,
  ) async {
    final meals = _FakeMealRepository();
    await tester.pumpWidget(
      _app(
        meals: meals,
        inventory: _FakeInventoryRepository([
          _item('mince', 'Hackfleisch'),
          _item('carrots', 'Karotten'),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    expect(find.byType(RecipePage), findsOneWidget);

    // Two portions in the recipe, three to cook.
    await tester.tap(find.byKey(RecipePage.morePortionsKey));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(RecipePage.portionsKey)).data,
      '3 portions',
    );

    await tester.tap(find.byKey(RecipePage.cookKey));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(_cookPageKey)).data,
      AppRoutes.homeCookPath('stew', portions: 3),
    );
    expect(find.byKey(_runPageKey), findsNothing);
    // Nothing goes into the pot from the recipe page.
    expect(meals.saved, isEmpty);
  });

  testWidgets('while a cooking runs, a tap on an ingredient opens '
      '"Vorbereiten" at that line', (tester) async {
    final meals = _FakeMealRepository();
    await tester.pumpWidget(
      _app(
        meals: meals,
        inventory: _FakeInventoryRepository([
          _item('mince', 'Hackfleisch'),
          _item('carrots', 'Karotten'),
        ]),
        runs: [
          buildCookRun(
            id: 'recipe-stew',
            recipeId: 'stew',
            portions: 2,
            lines: [
              textLine('line-0', '500 g Hackfleisch'),
              textLine('line-1', '200 g Karotten'),
              textLine('line-2', 'Salz'),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    final row = find.byKey(RecipeIngredientTile.tileKey(1));
    await tester.scrollUntilVisible(row, 100);
    // The row may lie under the bottom bar after the scroll.
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();

    final opened = Uri.parse(
      tester.widget<Text>(find.byKey(_cookPageKey)).data!,
    );
    expect(opened.path, '/home/cook/stew');
    expect(opened.queryParameters[AppRoutes.homeCookLineParam], '1');
    // Nothing is chosen by the tap itself.
    expect(meals.saved, isEmpty);
  });

  testWidgets('"Weiter" opens "Zuweisen" while a line of the run is open', (
    tester,
  ) async {
    final meals = _FakeMealRepository();
    await tester.pumpWidget(
      _app(
        meals: meals,
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        runs: [buildCookRun(id: 'recipe-stew', recipeId: 'stew')],
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    await tester.tap(find.byKey(RecipePage.cookKey));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(_cookPageKey)).data,
      startsWith(AppRoutes.homeCookPath('stew')),
    );
    expect(find.byKey(_runPageKey), findsNothing);
    expect(meals.saved, isEmpty);
  });

  testWidgets('"Kochen" opens the cook run once nothing is left to assign', (
    tester,
  ) async {
    final meals = _FakeMealRepository();
    await tester.pumpWidget(
      _app(
        meals: meals,
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        runs: [
          buildCookRun(
            id: 'recipe-stew',
            recipeId: 'stew',
            lines: [
              textLine('line-0', 'Salz', settlement: const LineIgnored()),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    await tester.tap(find.byKey(RecipePage.cookKey));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(_runPageKey)).data,
      AppRoutes.homeCookRunPath('recipe-stew'),
    );
    expect(find.byKey(_cookPageKey), findsNothing);
    expect(meals.saved, isEmpty);
  });

  testWidgets('shows where each ingredient stands in the cook run', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        runs: [
          buildCookRun(
            id: 'recipe-stew',
            recipeId: 'stew',
            portions: 3,
            lines: [
              textLine(
                'line-0',
                '500 g Hackfleisch',
                settlement: LineAssigned(const [
                  ItemTake(itemId: 'mince', amount: 750),
                ]),
              ),
              textLine(
                'line-1',
                '200 g Karotten',
                settlement: const LineIgnored(),
              ),
              textLine('line-2', 'Salz'),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    // The portions are the run's and cannot be changed (F1).
    expect(
      tester.widget<Text>(find.byKey(RecipePage.portionsKey)).data,
      '3 portions',
    );
    expect(find.byKey(RecipePage.morePortionsKey), findsNothing);

    // Ready: what the Vorrat food holds; left out; open.
    await tester.scrollUntilVisible(
      find.byKey(RecipeIngredientTile.tileKey(2)),
      100,
    );
    Finder inTile(int index, String text) => find.descendant(
      of: find.byKey(RecipeIngredientTile.tileKey(index)),
      matching: find.text(text),
    );
    expect(inTile(0, 'ready'), findsOneWidget);
    expect(inTile(1, 'left out'), findsOneWidget);
    expect(inTile(2, 'open'), findsOneWidget);

    // A run goes on instead of starting over.
    expect(
      find.descendant(
        of: find.byKey(RecipePage.cookKey),
        matching: find.text('Continue preparing'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a cook run sizes the recipe page for its portions', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        runs: [
          buildCookRun(
            id: 'recipe-stew',
            recipeId: 'stew',
            portions: 6,
            lines: [
              // The run was made for 4 portions: 1 kg become 1.5 kg for 6.
              textLine('line-0', '1 kg Hackfleisch'),
              textLine('line-1', '200 g Karotten'),
              textLine('line-2', 'Salz'),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    // Two portions in the recipe, six in the run: the row shows what this
    // cooking takes (R1).
    expect(
      tester.widget<Text>(find.byKey(RecipePage.portionsKey)).data,
      '6 portions',
    );
    await tester.scrollUntilVisible(
      find.byKey(RecipeIngredientTile.tileKey(0)),
      100,
    );
    expect(
      find.descendant(
        of: find.byKey(RecipeIngredientTile.tileKey(0)),
        matching: find.textContaining('1.5 kg', findRichText: true),
      ),
      findsOneWidget,
    );
  });

  testWidgets('reads the lines like the Kochmodus: a half, a number in words '
      'and a scale reading', (tester) async {
    final recipe = _recipe.copyWith(
      recipeIngredients: const [
        '½ Zitrone',
        'eine halbe Zitrone',
        'zwei Zwiebeln',
        '1,250 kg Mehl',
      ],
      ignoredRecipeIngredients: const <String>[],
    );
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository(const []),
        templates: FakePreparedMealTemplateRepository(templates: [recipe]),
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    Finder inTile(int index, String text) => find.descendant(
      of: find.byKey(RecipeIngredientTile.tileKey(index)),
      matching: find.text(text, findRichText: true),
    );
    expect(inTile(0, '1/2 Zitrone'), findsOneWidget);
    expect(inTile(1, '1/2 Zitrone'), findsOneWidget);
    expect(inTile(2, '2 Zwiebeln'), findsOneWidget);
    expect(inTile(3, '1.25 kg Mehl'), findsOneWidget);
  });

  testWidgets('cooks a Vorlage from its foods', (tester) async {
    final meals = _FakeMealRepository();
    final mince = _item('mince', 'Hackfleisch');
    final vorlage = _recipe.copyWith(
      totalPortions: 1,
      recipeIngredients: const <String>[],
      ignoredRecipeIngredients: const <String>[],
      recipeInstructions: const <String>[],
      components: [
        PreparedMealComponent(
          inventoryItemId: mince.id,
          name: mince.name,
          brand: null,
          imageUrl: null,
          usedAmount: 300,
          usedUnit: InventoryAmountUnit.gram,
          totalKcal: 0,
          totalProtein: 0,
          totalCarbs: 0,
          totalFat: 0,
          sourceItemSnapshot: mince,
        ),
      ],
    );
    await tester.pumpWidget(
      _app(
        meals: meals,
        inventory: _FakeInventoryRepository([mince]),
        templates: FakePreparedMealTemplateRepository(templates: [vorlage]),
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester, vorlage: true);

    expect(find.byKey(RecipeIngredientTile.tileKey(0)), findsOneWidget);
    // A Vorlage is combined from Vorrat foods, so the menu has no entry.
    await tester.tap(find.byKey(_menuKey));
    await tester.pumpAndSettle();
    expect(find.byKey(RecipePage.editKey), findsNothing);
    await tester.tapAt(const Offset(1, 1));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RecipePage.cookKey));
    await tester.pumpAndSettle();

    expect(find.byType(CookedMealPage), findsOneWidget);
    final meal = meals.saved.single;
    expect(meal.isInPot, isTrue);
    expect(meal.components.single.inventoryItemId, 'mince');
    expect(meal.components.single.usedAmount, 300);
  });

  testWidgets('"Bearbeiten" opens the recipe editor with the saved lines', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    await _tapMenuEntry(tester, RecipePage.editKey);

    expect(find.byType(RecipeEditorPage), findsOneWidget);
  });

  testWidgets('removes the recipe from its page and brings it back', (
    tester,
  ) async {
    final meals = _FakeMealRepository();
    final templates = FakePreparedMealTemplateRepository(templates: [_recipe]);
    await tester.pumpWidget(
      _app(
        meals: meals,
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        templates: templates,
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    await _tapMenuEntry(tester, _removeKey);
    await tapDeed(tester);
    await tester.pumpAndSettle();

    // The page closes; the snack bar shows where the recipe was opened. It
    // comes once the removal is saved, which on a device may be after the
    // page settled.
    final snackBar = find.byKey(CookbookRemoveFlow.snackBarKey);
    await _pumpUntilFound(tester, snackBar);
    // Lets the snack bar slide in, so the tap below reaches its button.
    await tester.pumpAndSettle();
    expect(find.byType(RecipePage), findsNothing);
    expect(find.byType(CookbookPage), findsOneWidget);
    expect(templates.templates, isEmpty);

    await tester.tap(
      find.descendant(
        of: snackBar,
        matching: find.byKey(AppSnackBarCard.actionKey),
      ),
    );
    await _pumpUntilFound(tester, find.byKey(CookbookRecipeRow.rowKey('stew')));
    await tester.pumpAndSettle();

    expect(templates.templates, [_recipe]);
    expect(meals.saved, isEmpty);
    await _openRecipe(tester);
    expect(find.byKey(RecipePage.cookKey), findsOneWidget);
  });

  testWidgets(
    'plans a portion of the recipe from the Kochbuch with its estimate '
    'and takes it back',
    (tester) async {
      final plans = FakePlannedEntryRepository();
      final meals = _FakeMealRepository();
      await tester.pumpWidget(
        _app(
          meals: meals,
          inventory: _FakeInventoryRepository([
            _item('mince', 'Hackfleisch'),
            _item('carrots', 'Karotten'),
          ]),
          templates: FakePreparedMealTemplateRepository(
            templates: [_plannable],
          ),
          plans: plans,
        ),
      );
      await tester.pumpAndSettle();

      await _planFromCookbook(tester);

      // Planned for today with the estimate, not with the Vorrat foods found by
      // name; nothing is cooked.
      final plan = plans.plans.single;
      expect(plan.bundleSourceTemplateId, 'stew');
      expect(plan.nutritionPending, isFalse);
      expect(plan.nutritionEstimated, isTrue);
      expect(plan.totalKcal, 450);
      expect(plan.bundleConsumedPortions, 1);
      expect(meals.saved, isEmpty);

      await tester.tap(
        find.descendant(
          of: find.byKey(RecipePlanFlow.snackBarKey),
          matching: find.byKey(AppSnackBarCard.actionKey),
        ),
      );
      await tester.pumpAndSettle();
      expect(plans.plans, isEmpty);
    },
  );

  testWidgets('plans two days in the sheet and takes both back', (
    tester,
  ) async {
    final plans = FakePlannedEntryRepository();
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        templates: FakePreparedMealTemplateRepository(templates: [_plannable]),
        plans: plans,
      ),
    );
    await tester.pumpAndSettle();

    await _planFromCookbook(tester, more: 1);

    expect(plans.plans, hasLength(2));
    final days = plans.plans.map((plan) => DateUtils.dateOnly(plan.loggedAt));
    expect(days.toSet(), hasLength(2));
    for (final plan in plans.plans) {
      expect(plan.bundleSourceTemplateId, 'stew');
      expect(plan.totalKcal, 450);
      expect(plan.bundleConsumedPortions, 1);
    }

    await tester.tap(
      find.descendant(
        of: find.byKey(RecipePlanFlow.snackBarKey),
        matching: find.byKey(AppSnackBarCard.actionKey),
      ),
    );
    await tester.pumpAndSettle();
    expect(plans.plans, isEmpty);
  });

  testWidgets('plans a recipe with its estimate while an ingredient has no '
      'Vorrat item', (tester) async {
    final plans = FakePlannedEntryRepository();
    final lines = _recipe.recipeIngredients;
    final estimated = _recipe.copyWith(
      recipeEstimate: RecipeEstimate(
        kcal: 450,
        protein: 30,
        carbs: 40,
        fat: 12,
        portions: _recipe.totalPortions,
        linesKey: recipeLinesKey(lines),
        createdAt: DateTime.utc(2026, 10, 9),
      ),
    );
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        // No carrots in the Vorrat at all.
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        templates: FakePreparedMealTemplateRepository(templates: [estimated]),
        plans: plans,
      ),
    );
    await tester.pumpAndSettle();

    await _planFromCookbook(tester);

    final plan = plans.plans.single;
    expect(plan.bundleSourceTemplateId, 'stew');
    expect(plan.nutritionEstimated, isTrue);
    expect(plan.nutritionPending, isFalse);
    expect(plan.totalKcal, 450);
    // The mince has an item, but the estimate is the plan's only values.
    expect(plan.isCombined, isFalse);
    expect(plan.bundleComponents, isEmpty);
  });

  testWidgets('asks nothing about ingredients the Vorrat lacks after '
      'planning (P5)', (tester) async {
    final shopping = FakeShoppingListRepository();
    final plans = FakePlannedEntryRepository();
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([
          _item('mince', 'Hackfleisch'),
          // One portion of two needs 100 g of the carrots.
          _item('carrots', 'Karotten', currentAmount: 40),
        ]),
        templates: FakePreparedMealTemplateRepository(templates: [_plannable]),
        shopping: shopping,
        plans: plans,
      ),
    );
    await tester.pumpAndSettle();

    await _planFromCookbook(tester);

    expect(find.byType(ShoppingPlanNeedsDialog), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(shopping.savedItems, isEmpty);
    expect(plans.plans, hasLength(1));
    await tester.tap(
      find.descendant(
        of: find.byKey(RecipePlanFlow.snackBarKey),
        matching: find.byKey(AppSnackBarCard.actionKey),
      ),
    );
    await tester.pumpAndSettle();
    expect(plans.plans, isEmpty);
  });

  testWidgets('"Bearbeiten" stays on while the recipe has a cook run (F16)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        runs: [buildCookRun(id: 'recipe-stew', recipeId: 'stew')],
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    expect(find.byType(RecipePage), findsOneWidget);
    // The menu "⋯" holds "Bearbeiten"; it opens "Für dieses Kochen ändern"
    // then, a page of its own.
    await _tapMenuEntry(tester, RecipePage.editKey);
    expect(find.byType(RecipePage), findsNothing);
  });

  testWidgets('a recipe without a fitting estimate costs one AI call across '
      'the Kochbuch and its page, not another when the Kochbuch changes', (
    tester,
  ) async {
    final client = FakeRecipeEstimateClient()..hold();
    final templates = FakePreparedMealTemplateRepository(templates: [_recipe]);
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        templates: templates,
        estimates: client,
      ),
    );
    await _pumpWhileEstimating(tester);

    // The Kochbuch estimates the recipe and shows that its value is coming.
    expect(client.calls, 1);
    expect(
      find.descendant(
        of: find.byKey(CookbookRecipeRow.rowKey('stew')),
        matching: find.text(
          AppLocalizations.of(tester.element(find.byType(CookbookPage)))!
              .diaryPlanNutritionPending,
        ),
      ),
      findsOneWidget,
    );

    // The page finds the recipe still without an estimate and joins the call.
    await _openRecipe(tester, estimating: true);
    expect(find.byType(RecipePage), findsOneWidget);
    expect(client.calls, 1);

    client.release();
    await _pumpWhileEstimating(tester);
    await tester.pumpAndSettle();
    expect(client.calls, 1);
    expect(templates.templates.single.recipeEstimate?.kcal, 420);

    // A later change of the recipe, such as the estimate's own save,
    // leaves it at that.
    await templates.save(
      templates.templates.single.copyWith(name: 'Bauerntopf II'),
    );
    await tester.pumpAndSettle();
    expect(client.calls, 1);
  });

  testWidgets('the page alone estimates a recipe when the Kochbuch was never '
      'open', (tester) async {
    final client = FakeRecipeEstimateClient()..hold();
    final templates = FakePreparedMealTemplateRepository(templates: [_recipe]);
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        templates: templates,
        openRecipeId: 'stew',
        estimates: client,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(RecipePage), findsOneWidget);
    expect(client.calls, 1);
    // The values line keeps its place with a waiting text while the AI works
    // (F17).
    expect(find.text('Nutrition is being estimated …'), findsOneWidget);
    expect(find.byKey(RecipeVersionSummary.valuesKey), findsNothing);

    client.release();
    await _pumpWhileEstimating(tester);
    await tester.pumpAndSettle();
    expect(client.calls, 1);
    expect(templates.templates.single.recipeEstimate?.kcal, 420);
    // The values replace the waiting text, and the table below the steps
    // stands open with them (R3, R4).
    expect(find.text('Nutrition is being estimated …'), findsNothing);
    expect(find.byKey(RecipeVersionSummary.valuesKey), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(EatLabelTable), 200);
    expect(find.byType(EatLabelTable), findsOneWidget);
  });

  testWidgets('opening a recipe whose estimate fits, or a Vorlage, starts no '
      'estimate', (tester) async {
    final fitting = _recipe.copyWith(
      recipeEstimate: RecipeEstimate(
        kcal: 450,
        protein: 30,
        carbs: 40,
        fat: 12,
        portions: _recipe.totalPortions,
        linesKey: recipeLinesKey(_recipe.recipeIngredients),
        createdAt: DateTime.utc(2026, 10, 9),
      ),
    );
    final client = FakeRecipeEstimateClient();
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        templates: FakePreparedMealTemplateRepository(templates: [fitting]),
        estimates: client,
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);
    expect(find.byType(RecipePage), findsOneWidget);
    expect(client.calls, 0);

    final mince = _item('mince', 'Hackfleisch');
    final vorlage = _recipe.copyWith(
      totalPortions: 1,
      recipeIngredients: const <String>[],
      ignoredRecipeIngredients: const <String>[],
      recipeInstructions: const <String>[],
      components: [
        PreparedMealComponent(
          inventoryItemId: mince.id,
          name: mince.name,
          brand: null,
          imageUrl: null,
          usedAmount: 300,
          usedUnit: InventoryAmountUnit.gram,
          totalKcal: 0,
          totalProtein: 0,
          totalCarbs: 0,
          totalFat: 0,
          sourceItemSnapshot: mince,
        ),
      ],
    );
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([mince]),
        templates: FakePreparedMealTemplateRepository(templates: [vorlage]),
        estimates: client,
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester, vorlage: true);
    expect(find.byType(RecipePage), findsOneWidget);
    expect(client.calls, 0);
  });

  testWidgets('shows the nutrition per ingredient folded when the estimate '
      'has values per line, and none without them', (tester) async {
    RecipeEstimate estimate({List<RecipeLineNutrition>? lines}) =>
        RecipeEstimate(
          kcal: 450,
          protein: 30,
          carbs: 40,
          fat: 12,
          portions: _recipe.totalPortions,
          linesKey: recipeLinesKey(_recipe.recipeIngredients),
          createdAt: DateTime.utc(2026, 10, 9),
          lines: lines,
        );
    final withLines = _recipe.copyWith(
      recipeEstimate: estimate(
        lines: const [
          RecipeLineNutrition(kcal: 800, protein: 60, carbs: 0, fat: 50),
          RecipeLineNutrition(kcal: 80, protein: 2, carbs: 16, fat: 0),
          RecipeLineNutrition(kcal: 0, protein: 0, carbs: 0, fat: 0),
        ],
      ),
    );
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        templates: FakePreparedMealTemplateRepository(templates: [withLines]),
        estimates: FakeRecipeEstimateClient(),
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    // The table of one portion stands open above the nutrition per
    // ingredient (R4).
    final label = find.byType(EatLabelTable);
    await tester.scrollUntilVisible(label, 200);
    expect(label, findsOneWidget);
    final toggle = find.byKey(RecipeLineNutritionSection.toggleKey);
    await tester.scrollUntilVisible(toggle, 200);
    // Clear of the lower edge, so the tap hits it.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(toggle, findsOneWidget);
    expect(find.byKey(RecipeLineNutritionSection.tableKey), findsNothing);

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    final table = find.byKey(RecipeLineNutritionSection.tableKey);
    await tester.scrollUntilVisible(table, 200);
    expect(table, findsOneWidget);
    // The head names the portions of the recipe, and the stepper moves it.
    expect(
      find.descendant(of: table, matching: find.text('For 2 portions')),
      findsOneWidget,
    );
    // The portions stand at the top of the page.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 5000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RecipePage.morePortionsKey));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: table, matching: find.text('For 3 portions')),
      findsOneWidget,
    );

    final plain = _recipe.copyWith(recipeEstimate: estimate());
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository([_item('mince', 'Hackfleisch')]),
        templates: FakePreparedMealTemplateRepository(templates: [plain]),
        estimates: FakeRecipeEstimateClient(),
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);

    expect(find.byType(RecipePage), findsOneWidget);
    expect(find.byKey(RecipeLineNutritionSection.toggleKey), findsNothing);
    // The table stands alone then, open.
    await tester.scrollUntilVisible(label, 200);
    expect(label, findsOneWidget);
  });

  testWidgets('a cooking that changed a line stands under "Wie letztes Mal", '
      '"Als Fassung merken" keeps it, and the Fassung shows its values', (
    tester,
  ) async {
    final store = await tester.runAsync(VersionStore.open);
    await tester.runAsync(
      () => RecipeLastCookRepository(scope: store!.scope).save(
        RecipeLastCook(
          recipeId: 'stew',
          versionId: null,
          cookedAt: DateTime.utc(2026, 12, 22, 12),
          cookingId: 'cook-1',
          runPortions: 2,
          meals: [
            RecipeLastCookMeal(
              mealId: 'cook-1-pan',
              portions: 2,
              inPieces: false,
            ),
          ],
          total: const NutritionFacts(
            kcal: 1200,
            fat: 40,
            carbs: 100,
            protein: 90,
          ),
          lines: const [
            RecipeLastCookLine(
              text: '500 g Hackfleisch',
              index: 1,
              amount: 400,
              unit: TemplateIngredientUnit.gram,
              state: RecipeLastCookLineState.taken,
            ),
            RecipeLastCookLine(
              text: '200 g Karotten',
              index: 2,
              state: RecipeLastCookLineState.taken,
            ),
            RecipeLastCookLine(
              text: 'Salz',
              index: 3,
              state: RecipeLastCookLineState.notWeighed,
            ),
          ],
          steps: const ['Anbraten.', 'Köcheln lassen.'],
          basePortions: 2,
        ),
      ),
    );
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository(const []),
        store: store,
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();
    await _openRecipe(tester);
    const key = ValueKey<String>.new;
    expect(find.byKey(key('recipe-keep-version')), findsNothing);

    await tester.tap(find.byKey(key('recipe-version')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key('recipe-version-last-cook')));
    await tester.pumpAndSettle();
    expect(find.byKey(key('recipe-keep-version')), findsOneWidget);

    await tester.tap(find.byKey(key('recipe-keep-version')));
    await tester.pumpAndSettle();
    expect(find.byKey(key('recipe-save-sheet')), findsOneWidget);
    // The sheet's buttons carry no key yet (reported for the builder).
    await tester.tap(find.text('Als neue Fassung'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(key('recipe-version')),
        matching: find.textContaining('Fassung 1', findRichText: true),
      ),
      findsOneWidget,
    );
    final values = find.byKey(key('recipe-values'));
    expect(textOf(values), startsWith('600 kcal'));
    expect(
      find.descendant(
        of: values,
        matching: find.textContaining('≈', findRichText: true),
      ),
      findsNothing,
    );
    expect(find.byKey(key('recipe-keep-version')), findsNothing);
  });

  testWidgets('a recipe that is gone says so', (tester) async {
    await tester.pumpWidget(
      _app(
        meals: _FakeMealRepository(),
        inventory: _FakeInventoryRepository(const []),
        templates: FakePreparedMealTemplateRepository(),
        openRecipeId: 'stew',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(RecipePage.cookKey), findsNothing);
    expect(find.byKey(RecipePage.notFoundKey), findsOneWidget);
  });
}

/// Pumps until [finder] finds a widget; fails after eight seconds.
/// On a device async work may end after pumpAndSettle returned.
Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  final end = tester.binding.clock.fromNowBy(const Duration(seconds: 8));
  while (finder.evaluate().isEmpty) {
    if (tester.binding.clock.now().isAfter(end)) {
      throw TestFailure('Timed out waiting for $finder.');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Pumps for a second, while the AI has not answered: pumpAndSettle would
/// not end reliably while an estimate is running.
Future<void> _pumpWhileEstimating(WidgetTester tester) async {
  for (var i = 0; i < 20; i += 1) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Opens the recipe `stew` from its row in the Kochbuch, or from its tile
/// when it is a [vorlage]. While [estimating], its row says the kcal are open.
Future<void> _openRecipe(
  WidgetTester tester, {
  bool vorlage = false,
  bool estimating = false,
}) async {
  Future<void> settle() async => estimating
      ? await _pumpWhileEstimating(tester)
      : await tester.pumpAndSettle();
  if (vorlage) {
    // The Vorlagen stand as cards in the row "Vorlagen" (B26, B30).
    await tester.tap(
      find.byKey(const ValueKey<String>('cookbook-switch-templates')),
    );
    await settle();
  }
  final entry = find.byKey(
    vorlage
        ? const ValueKey<String>('cookbook-card-stew')
        : CookbookRecipeRow.rowKey('stew'),
  );
  // Center the entry, so the dock does not cover it.
  await Scrollable.ensureVisible(tester.element(entry), alignment: 0.3);
  await settle();
  await tester.tap(entry);
  await settle();
}

/// Plans `stew` from its Kochbuch row through the sheet "Für welche Tage?" of
/// the eat page (P1, P4): one portion
/// for today and for each of the [more] days after it.
Future<void> _planFromCookbook(WidgetTester tester, {int more = 0}) async {
  final card = find.byKey(CookbookRecipeRow.rowKey('stew'));
  await Scrollable.ensureVisible(tester.element(card), alignment: 0.3);
  await tester.pumpAndSettle();
  await tester.longPress(card);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(CookbookEntryInkWell.planKey));
  await tester.pumpAndSettle();
  expect(find.byType(EatPlanDaysSheet), findsOneWidget);
  final now = DateTime.now();
  for (var day = 0; day <= more; day++) {
    await tester.tap(
      find.byKey(
        EatPlanDaysSheet.dayKey(DateTime(now.year, now.month, now.day + day)),
      ),
    );
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byKey(EatPlanDaysSheet.confirmKey));
  await tester.pumpAndSettle();
}

InventoryItem _item(String id, String name, {int currentAmount = 2000}) =>
    InventoryItem.create(
      id: id,
      name: name,
      entryDate: DateTime.utc(2026, 10, 9),
      storeName: 'Store',
      quantity: 1,
      initialAmount: 2000,
      currentAmount: currentAmount,
      amountUnit: InventoryAmountUnit.gram,
    );

final _recipe = PreparedMeal(
  id: 'stew',
  name: 'Bauerntopf',
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: DateTime.utc(2026, 10, 9),
  updatedAt: DateTime.utc(2026, 10, 9),
  components: const <PreparedMealComponent>[],
  recipeIngredients: const ['500 g Hackfleisch', '200 g Karotten', 'Salz'],
  ignoredRecipeIngredients: const ['Salz'],
  recipeInstructions: const ['Anbraten.', 'Köcheln lassen.'],
);

/// [_recipe] with the estimate that a plan counts before it is cooked.
final PreparedMeal _plannable = _recipe.copyWith(
  recipeEstimate: RecipeEstimate(
    kcal: 450,
    protein: 30,
    carbs: 40,
    fat: 12,
    portions: _recipe.totalPortions,
    linesKey: recipeLinesKey(_recipe.recipeIngredients),
    createdAt: DateTime.utc(2026, 10, 9),
  ),
);

Widget _app({
  required _FakeMealRepository meals,
  required _FakeInventoryRepository inventory,
  FakePreparedMealTemplateRepository? templates,
  FakePlannedEntryRepository? plans,
  ShoppingListRepository? shopping,
  String? openRecipeId,
  FakeRecipeEstimateClient? estimates,
  List<CookRun> runs = const [],
  VersionStore? store,
  Locale locale = const Locale('en'),
}) {
  final router = GoRouter(
    initialLocation: openRecipeId == null
        ? AppRoutes.homeInventoryTemplates
        : AppRoutes.homeRecipePath(openRecipeId),
    routes: [
      GoRoute(
        path: AppRoutes.homeInventoryTemplates,
        builder: (context, state) => const CookbookPage(),
      ),
      GoRoute(
        path: AppRoutes.homeRecipe,
        builder: (context, state) =>
            RecipePage(recipeId: state.pathParameters['recipeId']!),
      ),
      GoRoute(
        path: AppRoutes.homeRecipeEdit,
        builder: (context, state) =>
            RecipeEditorPage(recipeId: state.pathParameters['recipeId']),
      ),
      GoRoute(
        path: AppRoutes.homeCook,
        builder: (context, state) =>
            Text(state.uri.toString(), key: _cookPageKey),
      ),
      GoRoute(
        path: AppRoutes.homeCookRun,
        builder: (context, state) =>
            Text(state.uri.toString(), key: _runPageKey),
      ),
      GoRoute(
        path: AppRoutes.homeCookedMeal,
        builder: (context, state) =>
            CookedMealPage(mealId: state.pathParameters['mealId']!),
      ),
    ],
  );
  addTearDown(router.dispose);

  final container = ProviderContainer(
    overrides: [
      if (store != null) ...[
        recipeVersionRepositoryProvider.overrideWithValue(
          RecipeVersionRepository(scope: store.scope),
        ),
        recipeLastCookRepositoryProvider.overrideWithValue(
          RecipeLastCookRepository(scope: store.scope),
        ),
      ],
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(FakeSignedInUser('uid-1')),
      ),
      cookRunRepositoryProvider.overrideWithValue(
        FakeCookRunRepository(runs: runs),
      ),
      preparedMealRepositoryProvider.overrideWithValue(meals),
      // Without an answer the estimate fails quietly, so the recipe stays as
      // the test wrote it.
      recipeEstimateTemplateClientProvider.overrideWithValue(
        (estimates ?? FakeRecipeEstimateClient(noAnswer: true)).request,
      ),
      recipeAssignmentTemplateClientProvider.overrideWithValue(
        FakeRecipeAssignmentClient().request,
      ),
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        templates ?? FakePreparedMealTemplateRepository(templates: [_recipe]),
      ),
      inventoryItemRepositoryProvider.overrideWithValue(inventory),
      mealStockRepositoryProvider.overrideWithValue(
        FakeMealStockRepository(items: inventory, meals: meals),
      ),
      inventoryActivityEventRepositoryProvider.overrideWithValue(
        _FakeActivityRepository(),
      ),
      inventoryActivityActorProvider.overrideWithValue(null),
      shoppingListRepositoryProvider.overrideWithValue(
        shopping ?? _FakeShoppingListRepository(),
      ),
      kitchenUtensilRepositoryProvider.overrideWithValue(
        _FakeUtensilRepository(),
      ),
      plannedEntryRepositoryProvider.overrideWithValue(
        plans ?? FakePlannedEntryRepository(),
      ),
      closedDayRepositoryProvider.overrideWithValue(
        ClosedDayRepository(MemoryAppPreferences(), 'user-1'),
      ),
    ],
  );
  addTearDown(container.dispose);

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

class _FakeMealRepository implements PreparedMealRepository {
  final _changes = StreamController<List<PreparedMeal>>.broadcast();
  List<PreparedMeal> saved = const [];

  @override
  Stream<List<PreparedMeal>> watchAll() async* {
    yield saved;
    yield* _changes.stream;
  }

  @override
  Future<List<PreparedMeal>> readAll() async => saved;

  @override
  Future<bool> save(PreparedMeal meal) => _saveAll([
    for (final stored in saved)
      if (stored.id != meal.id) stored,
    meal,
  ]);

  @override
  Future<bool> delete(String mealId) => _saveAll([
    for (final stored in saved)
      if (stored.id != mealId) stored,
  ]);

  Future<bool> _saveAll(List<PreparedMeal> meals) async {
    saved = meals;
    _changes.add(meals);
    return true;
  }

  @override
  Future<List<PreparedMeal>> readAllForChange() => readAll();
}

class _FakeUtensilRepository implements KitchenUtensilRepository {
  @override
  Stream<List<KitchenUtensil>> watchAll() async* {
    yield const <KitchenUtensil>[];
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeInventoryRepository with InventoryItemWholeListWrites {
  new(this.items);

  List<InventoryItem> items;

  @override
  Stream<List<InventoryItem>> watchAll() => Stream.value(items);

  @override
  Future<List<InventoryItem>> readAll() async => items;

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    this.items = items;
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> items) async {
    this.items = [...this.items, ...items];
    return true;
  }
}

class _FakeActivityRepository implements InventoryActivityEventRepository {
  @override
  Stream<List<InventoryActivityEvent>> watchRecent({int limit = 100}) {
    return const Stream.empty();
  }

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> events) async => true;
}

class _FakeShoppingListRepository implements ShoppingListRepository {
  @override
  bool holdsUnmigratedItems = false;

  @override
  Stream<List<ShoppingListItem>> watchAll() async* {
    yield const <ShoppingListItem>[];
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
