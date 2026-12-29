import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_hero.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_ingredient.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/recipe_ingredient_harness.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';

const _lines = ['200 g Pasta', '100 g Tomaten'];

RecipeEstimate _estimate({List<RecipeLineNutrition>? lines}) => RecipeEstimate(
  kcal: 360,
  protein: 12,
  carbs: 72,
  fat: 2,
  portions: 2,
  linesKey: recipeLinesKey(_lines),
  createdAt: DateTime.utc(2026, 11, 13),
  lines: lines,
);

const _perLine = [
  RecipeLineNutrition(kcal: 700, protein: 24, carbs: 140, fat: 4),
  RecipeLineNutrition(kcal: 20, protein: 1, carbs: 4, fat: 1),
];

PreparedMeal _recipe({
  RecipeEstimate? estimate,
  List<String> steps = const ['Cook the pasta.'],
}) => preparedMealTestData(id: 'pasta').copyWith(
  name: 'Tomato pasta',
  totalPortions: 2,
  recipeIngredients: _lines,
  recipeInstructions: steps,
  recipeEstimate: estimate,
);

Widget _app(PreparedMeal recipe, {double statusBar = 0}) {
  final shopping = FakeShoppingListRepository();
  addTearDown(shopping.dispose);
  final router = GoRouter(
    initialLocation: AppRoutes.homeRecipePath('pasta'),
    routes: [
      GoRoute(
        path: AppRoutes.homeRecipe,
        builder: (context, state) =>
            RecipePage(recipeId: state.pathParameters['recipeId']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        FakePreparedMealTemplateRepository(templates: [recipe]),
      ),
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(FakeSignedInUser('uid-1')),
      ),
      cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
      inventoryItemRepositoryProvider.overrideWithValue(
        FakeInventoryItemRepository(const []),
      ),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
    ],
  );
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: EdgeInsets.only(top: statusBar),
          viewPadding: EdgeInsets.only(top: statusBar),
        ),
        child: child!,
      ),
      routerConfig: router,
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  PreparedMeal recipe, {
  double statusBar = 0,
}) async {
  tester.view.physicalSize = const Size(400, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(recipe, statusBar: statusBar));
  await tester.pumpAndSettle();
}

Finder _bar(int index, String kcal) => find.descendant(
  of: find.byKey(recipeIngredientKey(index)),
  matching: find.text(kcal),
);

void main() {
  testWidgets('R14: each row has its part of the estimate, for the portions '
      'the head names', (tester) async {
    await _pump(tester, _recipe(estimate: _estimate(lines: _perLine)));

    expect(find.text('for 2 servings'), findsOneWidget);
    expect(_bar(0, '≈ 700 kcal'), findsOneWidget);
    expect(_bar(1, '≈ 20 kcal'), findsOneWidget);

    // From 2 to 3 portions: 700 kcal become 1,050, and the head says so.
    await tester.tap(find.byKey(RecipePage.morePortionsKey));
    await tester.pumpAndSettle();

    expect(find.text('for 3 servings'), findsOneWidget);
    expect(_bar(0, '≈ 1,050 kcal'), findsOneWidget);
  });

  testWidgets('R15: without values per line a row has neither bar nor macros', (
    tester,
  ) async {
    await _pump(tester, _recipe(estimate: _estimate()));

    final row = find.byKey(recipeIngredientKey(0));
    expect(row, findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.byKey(AppKcalPicture.barKey)),
      findsNothing,
    );
    expect(
      find.byKey(const Key('ingredient_macro_fat_recipe-0')),
      findsNothing,
    );
  });

  testWidgets('R15: values that do not match the ingredients do not show', (
    tester,
  ) async {
    await _pump(tester, _recipe(estimate: _estimate(lines: [_perLine.first])));

    expect(
      find.descendant(
        of: find.byKey(recipeIngredientKey(0)),
        matching: find.byKey(AppKcalPicture.barKey),
      ),
      findsNothing,
    );
  });

  testWidgets('shows the preparation when the recipe has steps', (
    tester,
  ) async {
    await _pump(tester, _recipe(estimate: _estimate()));

    expect(find.text('Preparation'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Cook the pasta.'), 200);
    expect(find.text('Cook the pasta.'), findsOneWidget);
  });

  testWidgets('shows no "Preparation" without steps', (tester) async {
    await _pump(tester, _recipe(estimate: _estimate(), steps: const []));

    expect(find.text('Preparation'), findsNothing);
  });

  testWidgets('says a spoon amount exactly at scaled portions', (tester) async {
    final recipe = preparedMealTestData(id: 'pasta').copyWith(
      name: 'Tomato pasta',
      totalPortions: 2,
      recipeIngredients: const ['1 TL Salz', '1/2 Zitrone', '2 EL Öl'],
    );
    await _pump(tester, recipe);
    for (var i = 0; i < 3; i += 1) {
      await tester.tap(find.byKey(RecipePage.morePortionsKey));
      await tester.pumpAndSettle();
    }

    expect(recipeRowAmount(tester), '2,5 TL');
    expect(recipeRowAmount(tester, 1), '1,25');
    expect(recipeRowAmount(tester, 2), '5 EL');
  });

  testWidgets('starts the picture below the status bar', (tester) async {
    await _pump(tester, _recipe(estimate: _estimate()), statusBar: 40);

    expect(
      tester.getTopLeft(find.byType(RecipeHero)).dy,
      greaterThanOrEqualTo(40),
    );
  });

  testWidgets('starts the picture at the top without a status bar', (
    tester,
  ) async {
    await _pump(tester, _recipe(estimate: _estimate()));

    expect(tester.getTopLeft(find.byType(RecipeHero)).dy, 0);
  });
}
