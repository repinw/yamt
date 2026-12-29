import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/closed_day_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/'
    'cookbook_remove_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_plan_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_entry_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_open_meal_card.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_row.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_running_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_sort_button.dart';
import 'package:yamt/features/home/home_page.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_combine_pick_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_plan_days_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/'
    'prepared_meal_template_name_sheet.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_planned_entry_repository.dart';
import '../../test/features/recipes/cook_run_fixtures.dart';
import '../../test/helpers/fake_cook_run_repository.dart';
import '../../test/helpers/fake_prepared_meal_repository.dart';
import '../../test/helpers/fake_prepared_meal_template_repository.dart';
import '../../test/helpers/fake_signed_in_user.dart';
import '../../test/helpers/inventory_item_whole_list_writes.dart';
import '../../test/helpers/memory_app_preferences.dart';
import '../../test/helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../test/support/prepared_meal_test_data.dart';

GoRoute _placeholder(String path, String label) {
  return GoRoute(
    path: path,
    builder: (context, state) => Scaffold(
      key: ValueKey<String>(path),
      body: Center(child: Text(label)),
    ),
  );
}

Widget _app({
  required FakePreparedMealTemplateRepository templates,
  required List<PreparedMeal> meals,
  FakePlannedEntryRepository? plans,
  _Inventory? inventory,
  List<CookRun> runs = const [],
}) {
  final router = GoRouter(
    initialLocation: AppRoutes.homeInventoryTemplates,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomePage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [_placeholder(AppRoutes.homeInventory, 'Vorrat page')],
          ),
          StatefulShellBranch(
            routes: [_placeholder(AppRoutes.homeDiary, 'Diary page')],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homeInventoryTemplates,
                builder: (context, state) => const CookbookPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [_placeholder(AppRoutes.homeProgress, 'Progress page')],
          ),
        ],
      ),
      _placeholder(AppRoutes.homeRecipe, 'Recipe page'),
      _placeholder(AppRoutes.homeCookedMeal, 'Cooked page'),
      _placeholder(AppRoutes.homeCook, 'Cook page'),
      _placeholder(AppRoutes.homeCookRun, 'Cook run page'),
    ],
  );
  addTearDown(router.dispose);

  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 2, 20)),
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(FakeSignedInUser('uid-1')),
      ),
      cookRunRepositoryProvider.overrideWithValue(
        FakeCookRunRepository(runs: runs),
      ),
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      plannedEntryRepositoryProvider.overrideWithValue(
        plans ?? FakePlannedEntryRepository(),
      ),
      closedDayRepositoryProvider.overrideWithValue(
        ClosedDayRepository(MemoryAppPreferences(), 'user-1'),
      ),
      inventoryItemRepositoryProvider.overrideWithValue(
        inventory ?? _Inventory([_pasta]),
      ),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(meals: meals),
      ),
    ],
  );
  addTearDown(container.dispose);

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

final _pasta = InventoryItem.create(
  id: 'pasta',
  name: 'Pasta',
  entryDate: DateTime.utc(2026, 9, 29),
  storeName: 'Store',
  quantity: 1,
  initialAmount: 500,
  currentAmount: 500,
  amountUnit: InventoryAmountUnit.gram,
);

/// The stored Vorrat; counts its writes.
class _Inventory with InventoryItemWholeListWrites {
  new(this.items);

  final List<InventoryItem> items;
  int writes = 0;

  @override
  Stream<List<InventoryItem>> watchAll() => Stream.value(items);

  @override
  Future<List<InventoryItem>> readAll() async => items;

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    writes += 1;
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> items) => replaceItems(items);
}

// Keys of the Kochbuch page (cookbook_new CRITERIA B26, B27, B30): the switch
// button "Vorlagen", the tile "Neue Vorlage" and a card of the row.
const _templatesSwitch = ValueKey<String>('cookbook-switch-templates');
const _newTemplate = ValueKey<String>('cookbook-new-template');
Key _card(String id) => ValueKey<String>('cookbook-card-$id');

/// Chooses the row "Vorlagen" of the page.
Future<void> _showVorlagen(WidgetTester tester) async {
  await tester.tap(find.byKey(_templatesSwitch));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final recipe = preparedMealTestData(
    id: 'pasta',
    name: 'One-pan pasta',
  ).copyWith(recipeIngredients: const ['200 g Pasta', '150 g Tomato sauce']);
  final template = preparedMealTestData(id: 'bowl');
  final openMeal = preparedMealTestData(
    id: 'free',
    name: 'Chicken with rice',
  ).copyWith(pendingRecipeIngredients: const ['40 g Butter', '200 g Rice']);

  testWidgets('shows pot, templates, recipes and opens a recipe', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        templates: FakePreparedMealTemplateRepository(
          templates: [recipe, template],
        ),
        meals: [openMeal],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(CookbookSortButton.buttonKey), findsOneWidget);
    // The old open meal sits under "In progress" now.
    expect(find.text('In progress'), findsOneWidget);
    expect(find.byType(CookbookOpenMealCard), findsOneWidget);
    expect(find.text('Chicken with rice'), findsOneWidget);
    expect(find.text('In stock · 2 rows open'), findsOneWidget);
    expect(find.text('One-pan pasta'), findsOneWidget);
    // A card claims nothing about the Vorrat (B6, B27).
    expect(find.text('1 missing'), findsNothing);
    await _showVorlagen(tester);
    expect(find.text('Rice bowl'), findsOneWidget);
    expect(find.text('1 missing'), findsNothing);

    // Center the card, so the dock does not cover it.
    await Scrollable.ensureVisible(
      tester.element(find.text('One-pan pasta')),
      alignment: 0.3,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('One-pan pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Recipe page'), findsOneWidget);

    // A Vorlage opens the recipe page too.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await _showVorlagen(tester);
    final vorlage = find.byKey(_card('bowl'));
    await Scrollable.ensureVisible(tester.element(vorlage), alignment: 0.3);
    await tester.pumpAndSettle();
    await tester.tap(vorlage);
    await tester.pumpAndSettle();
    expect(find.text('Recipe page'), findsOneWidget);
  });

  testWidgets('the heart marks a favourite at once, and its card joins and '
      'leaves "Favoriten"', (tester) async {
    final templates = FakePreparedMealTemplateRepository(
      templates: [recipe, template],
    );
    await tester.pumpWidget(_app(templates: templates, meals: const []));
    await tester.pumpAndSettle();
    const heart = ValueKey<String>('cookbook-recipe-heart-pasta');
    const favourites = ValueKey<String>('cookbook-switch-favourites');

    expect(
      find.byKey(const ValueKey<String>('cookbook-free-cooking')),
      findsOneWidget,
    );
    expect(find.byKey(favourites), findsOneWidget);
    await Scrollable.ensureVisible(tester.element(find.byKey(heart)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(heart));
    await tester.pumpAndSettle();
    expect(
      templates.templates.firstWhere((t) => t.id == 'pasta').isPinned,
      isTrue,
    );

    await tester.tap(find.byKey(favourites));
    await tester.pumpAndSettle();
    expect(find.byKey(_card('pasta')), findsOneWidget);

    await tester.tap(find.byKey(heart));
    await tester.pumpAndSettle();
    expect(find.byKey(_card('pasta')), findsNothing);
  });

  testWidgets('removes a recipe and a Vorlage by long press and brings the '
      'recipe back', (tester) async {
    final templates = FakePreparedMealTemplateRepository(
      templates: [recipe, template],
    );
    await tester.pumpWidget(_app(templates: templates, meals: [openMeal]));
    await tester.pumpAndSettle();
    final recipeCard = find.byKey(CookbookRecipeRow.rowKey('pasta'));
    final templateTile = find.byKey(_card('bowl'));
    final snackBar = find.byKey(CookbookRemoveFlow.snackBarKey);

    // Center the card, so the dock does not cover it.
    await Scrollable.ensureVisible(tester.element(recipeCard), alignment: 0.3);
    await tester.pumpAndSettle();
    await tester.longPress(recipeCard);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CookbookEntryInkWell.removeKey));
    await tester.pumpAndSettle();
    await tapDeed(tester);
    await tester.pumpAndSettle();

    expect(recipeCard, findsNothing);
    expect(templates.templates, [template]);
    expect(snackBar, findsOneWidget);
    // The meal under "Offen" stays.
    expect(find.byType(CookbookOpenMealCard), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: snackBar,
        matching: find.byKey(AppSnackBarCard.actionKey),
      ),
    );
    await tester.pumpAndSettle();

    expect(recipeCard, findsOneWidget);
    expect(templates.templates, unorderedEquals([recipe, template]));

    await _showVorlagen(tester);
    await Scrollable.ensureVisible(
      tester.element(templateTile),
      alignment: 0.3,
    );
    await tester.pumpAndSettle();
    await tester.longPress(templateTile);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CookbookEntryInkWell.removeKey));
    await tester.pumpAndSettle();
    await tapDeed(tester);
    await tester.pumpAndSettle();

    expect(templateTile, findsNothing);
    expect(templates.templates, [recipe]);
    expect(snackBar, findsOneWidget);
  });

  testWidgets(
    'plans a Vorlage by its day picker and a recipe by the sheet of the '
    'eat page',
    (tester) async {
      final plans = FakePlannedEntryRepository();
      final estimated = recipe.copyWith(
        recipeEstimate: RecipeEstimate(
          kcal: 520,
          protein: 18,
          carbs: 70,
          fat: 16,
          portions: recipe.totalPortions,
          linesKey: recipeLinesKey(recipe.recipeIngredients),
          createdAt: DateTime.utc(2026, 10),
        ),
      );
      await tester.pumpWidget(
        _app(
          templates: FakePreparedMealTemplateRepository(
            templates: [estimated, template],
          ),
          meals: const [],
          plans: plans,
        ),
      );
      await tester.pumpAndSettle();

      Future<void> openPlan(Finder card) async {
        // Center the card, so the dock does not cover it.
        await Scrollable.ensureVisible(tester.element(card), alignment: 0.3);
        await tester.pumpAndSettle();
        await tester.longPress(card);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(CookbookEntryInkWell.planKey));
        await tester.pumpAndSettle();
      }

      await _showVorlagen(tester);
      await openPlan(find.byKey(_card('bowl')));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byKey(RecipePlanFlow.snackBarKey), findsOneWidget);

      await openPlan(find.byKey(CookbookRecipeRow.rowKey('pasta')));
      expect(find.byType(EatPlanDaysSheet), findsOneWidget);
      // The clock stands on 2026-10-02.
      await tester.tap(
        find.byKey(EatPlanDaysSheet.dayKey(DateTime(2026, 10, 2))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(EatPlanDaysSheet.confirmKey));
      await tester.pumpAndSettle();
      expect(find.byKey(RecipePlanFlow.snackBarKey), findsOneWidget);

      final [vorlage, pasta] = plans.plans;
      // The Vorlage keeps its own values; the recipe counts its estimate, not
      // Vorrat foods found by name.
      expect(vorlage.bundleSourceTemplateId, 'bowl');
      expect(vorlage.nutritionPending, isFalse);
      expect(vorlage.totalKcal, greaterThan(0));
      expect(pasta.bundleSourceTemplateId, 'pasta');
      expect(pasta.nutritionPending, isFalse);
      expect(pasta.nutritionEstimated, isTrue);
      expect(pasta.totalKcal, 520);
      expect(pasta.bundleConsumedPortions, 1);
    },
  );

  testWidgets('saves foods picked from the Vorrat as a new template and '
      'leaves the Vorrat as it is', (tester) async {
    final templates = FakePreparedMealTemplateRepository();
    final inventory = _Inventory([
      labeledFoodTestData(
        id: 'rice',
        name: 'Rice',
        grams: 500,
        label: riceLabelTestData,
      ),
      labeledFoodTestData(
        id: 'sauce',
        name: 'Sauce',
        grams: 300,
        label: sauceLabelTestData,
      ),
      labeledFoodTestData(
        id: 'apple',
        name: 'Apple',
        grams: 200,
        label: const GlobalFoodNutrition(
          qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
          per100Kcal: 52,
        ),
      ),
    ]);
    await tester.pumpWidget(
      _app(templates: templates, meals: [openMeal], inventory: inventory),
    );
    await tester.pumpAndSettle();

    await _showVorlagen(tester);
    await tester.tap(find.byKey(_newTemplate));
    await tester.pumpAndSettle();
    // A food without a full label cannot be added up into a template.
    expect(find.byKey(const ValueKey('combine_pick_row_apple')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('combine_pick_row_rice')));
    await tester.tap(find.byKey(const ValueKey('combine_pick_row_sauce')));
    await tester.pump();
    await tester.tap(find.byKey(InventoryCombinePickPage.confirmKey));
    await tester.pumpAndSettle();

    final field = find.byKey(PreparedMealTemplateNameSheet.fieldKey);
    expect(tester.widget<TextField>(field).controller?.text, 'Rice, Sauce');
    await tester.enterText(field, 'Rice bowl');
    await tester.tap(find.byKey(PreparedMealTemplateNameSheet.saveKey));
    await tester.pumpAndSettle();

    final saved = templates.templates.single;
    expect(saved.name, 'Rice bowl');
    expect(
      saved.components.map((food) => (food.inventoryItemId, food.usedAmount)),
      [('rice', 500), ('sauce', 300)],
    );
    expect(inventory.writes, 0);
    expect(find.byType(CookbookPage), findsOneWidget);
    expect(find.text('Template saved.'), findsOneWidget);
  });

  testWidgets('sorts the recipe list by the menu and opens a row', (
    tester,
  ) async {
    final bravo = preparedMealTestData(
      id: 'bravo',
      name: 'Bravo',
    ).copyWith(recipeIngredients: const ['200 g Pasta']);
    final alpha = preparedMealTestData(
      id: 'alpha',
      name: 'Alpha',
    ).copyWith(recipeIngredients: const ['200 g Pasta']);
    await tester.pumpWidget(
      _app(
        templates: FakePreparedMealTemplateRepository(
          templates: [bravo, alpha],
        ),
        meals: const [],
      ),
    );
    await tester.pumpAndSettle();

    final sort = find.byKey(CookbookSortButton.buttonKey);
    await Scrollable.ensureVisible(tester.element(sort), alignment: 0.3);
    await tester.pumpAndSettle();
    await tester.tap(sort);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(CookbookSortButton.entryKey(CookbookSortOrder.name)),
    );
    await tester.pumpAndSettle();

    final first = find.byKey(CookbookRecipeRow.rowKey('alpha'));
    final second = find.byKey(CookbookRecipeRow.rowKey('bravo'));
    expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(second).dy));

    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(find.byType(CookbookPage), findsNothing);
  });

  testWidgets('without a fitting food the Vorrat says so', (tester) async {
    await tester.pumpWidget(
      _app(templates: FakePreparedMealTemplateRepository(), meals: [openMeal]),
    );
    await tester.pumpAndSettle();

    await _showVorlagen(tester);
    await tester.tap(find.byKey(_newTemplate));
    await tester.pumpAndSettle();

    final hint = tester.widget<Text>(
      find.byKey(InventoryCombinePickPage.emptyKey),
    );
    expect(
      hint.data,
      'No food in your stock has an amount left and full nutrition values.',
    );
  });

  testWidgets('closing the Vorrat saves no template', (tester) async {
    final templates = FakePreparedMealTemplateRepository();
    await tester.pumpWidget(
      _app(
        templates: templates,
        meals: [openMeal],
        inventory: _Inventory([
          labeledFoodTestData(
            id: 'rice',
            name: 'Rice',
            grams: 500,
            label: riceLabelTestData,
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    await _showVorlagen(tester);
    await tester.tap(find.byKey(_newTemplate));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();

    expect(templates.templates, isEmpty);
    expect(find.byType(CookbookPage), findsOneWidget);
  });

  testWidgets('continues a meal in the pot on the cooked page', (tester) async {
    final potMeal = preparedMealTestData(
      id: 'pot',
      name: 'Lentil soup',
    ).copyWith(inPot: true);
    await tester.pumpWidget(
      _app(templates: FakePreparedMealTemplateRepository(), meals: [potMeal]),
    );
    await tester.pumpAndSettle();

    // Without open rows the meal is in the pot until it is marked cooked.
    expect(find.byType(CookbookOpenMealCard), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(CookbookOpenMealCard),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>(AppRoutes.homeCookedMeal)),
      findsOneWidget,
    );
  });

  testWidgets('lists a running cook run and goes on with it', (tester) async {
    // Nothing is left to assign, so "Weiter" opens the cooking page.
    final run = buildCookRun(
      id: 'recipe-pasta',
      recipeId: 'pasta',
      lines: [cookLine('line-0', settlement: const LineIgnored())],
    );
    await tester.pumpWidget(
      _app(
        templates: FakePreparedMealTemplateRepository(templates: [recipe]),
        meals: [openMeal],
        runs: [run],
      ),
    );
    await tester.pumpAndSettle();

    // The old open meal sits below the run, not instead of it.
    expect(find.byType(CookbookOpenMealCard), findsOneWidget);
    final continueRun = find.byKey(
      CookbookRunningSection.continueKey('recipe-pasta'),
    );
    expect(continueRun, findsOneWidget);

    await Scrollable.ensureVisible(tester.element(continueRun), alignment: 0.3);
    await tester.pumpAndSettle();
    await tester.tap(continueRun);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>(AppRoutes.homeCookRun)),
      findsOneWidget,
    );
  });
}
