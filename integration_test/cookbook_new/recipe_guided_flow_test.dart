import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_guided_page.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'free_cooking_discard_dialog.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_editor_header.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_guided_ingredients_step.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_guided_steps_step.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/helpers/fake_cook_run_repository.dart';
import '../../test/helpers/fake_prepared_meal_repository.dart';
import '../../test/helpers/fake_prepared_meal_template_repository.dart';
import '../../test/helpers/fake_recipe_assignment_client.dart';
import '../../test/helpers/fake_recipe_estimate_client.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('guides a new recipe through its three pages to its saved '
      'page', (tester) async {
    final templates = FakePreparedMealTemplateRepository();
    await _openGuided(tester, templates);
    expect(find.byType(RecipeGuidedPage), findsOneWidget);

    // Page 1: the main button waits for the name.
    expect(_nextButton(tester).onPressed, isNull);
    await tester.enterText(
      find.byKey(RecipeEditorHeader.nameKey),
      'Zwiebelsuppe',
    );
    await tester.pumpAndSettle();
    expect(_nextButton(tester).onPressed, isNotNull);
    await tester.tap(find.byKey(RecipeGuidedPage.nextKey));
    await tester.pumpAndSettle();

    // Page 2: the main button waits for an ingredient; a comma splits.
    expect(_nextButton(tester).onPressed, isNull);
    await tester.enterText(
      find.byKey(RecipeGuidedIngredientsStep.addKey),
      '200 g Mehl, 1 Zwiebel',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_nextButton(tester).onPressed, isNotNull);
    await tester.tap(find.byKey(RecipeGuidedPage.nextKey));
    await tester.pumpAndSettle();

    // Page 3: one step, then save.
    await tester.enterText(
      find.byKey(RecipeGuidedStepsStep.addKey),
      'Zwiebel anbraten',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RecipeGuidedPage.nextKey));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeGuidedPage), findsNothing);
    expect(find.byType(RecipePage), findsOneWidget);
    final saved = templates.templates.single;
    expect(saved.name, 'Zwiebelsuppe');
    expect(saved.recipeIngredients, ['200 g Mehl', '1 Zwiebel']);
    expect(saved.recipeInstructions, ['Zwiebel anbraten']);
  });

  testWidgets('goes back a page and keeps what was typed, and asks before '
      'it leaves with a typed name', (tester) async {
    final templates = FakePreparedMealTemplateRepository();
    await _openGuided(tester, templates);
    await tester.enterText(find.byKey(RecipeEditorHeader.nameKey), 'Brot');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RecipeGuidedPage.nextKey));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RecipeGuidedPage.leaveKey));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeGuidedPage), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(RecipeEditorHeader.nameKey))
          .controller!
          .text,
      'Brot',
    );

    await tester.tap(find.byKey(RecipeGuidedPage.leaveKey));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.byKey(cookingDiscardKey));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeGuidedPage), findsNothing);
    expect(find.byType(CookbookPage), findsOneWidget);
    expect(templates.templates, isEmpty);
  });
}

FilledButton _nextButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(RecipeGuidedPage.nextKey));

/// Opens the Kochbuch and pushes the guided page on top, as the entry
/// "Selbst tippen" of the menu "Neues Rezept" does.
Future<void> _openGuided(
  WidgetTester tester,
  FakePreparedMealTemplateRepository templates,
) async {
  await tester.pumpWidget(_app(templates));
  await tester.pumpAndSettle();
  unawaited(
    GoRouter.of(tester.element(find.byType(CookbookPage)))
        .push<void>(AppRoutes.homeRecipeGuided),
  );
  await tester.pumpAndSettle();
}

Widget _app(FakePreparedMealTemplateRepository templates) {
  final router = GoRouter(
    initialLocation: AppRoutes.homeInventoryTemplates,
    routes: [
      GoRoute(
        path: AppRoutes.homeInventoryTemplates,
        builder: (context, state) => const CookbookPage(),
      ),
      GoRoute(
        path: AppRoutes.homeRecipeGuided,
        builder: (context, state) => const RecipeGuidedPage(),
      ),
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
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
      inventoryItemRepositoryProvider.overrideWithValue(_EmptyVorrat()),
      shoppingListRepositoryProvider.overrideWithValue(_EmptyShoppingList()),
      recipeEstimateTemplateClientProvider.overrideWithValue(
        FakeRecipeEstimateClient().request,
      ),
      recipeAssignmentTemplateClientProvider.overrideWithValue(
        FakeRecipeAssignmentClient().request,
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

class _EmptyVorrat implements InventoryItemRepository {
  @override
  Stream<List<InventoryItem>> watchAll() async* {
    yield const <InventoryItem>[];
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyShoppingList implements ShoppingListRepository {
  @override
  Stream<List<ShoppingListItem>> watchAll() async* {
    yield const <ShoppingListItem>[];
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
