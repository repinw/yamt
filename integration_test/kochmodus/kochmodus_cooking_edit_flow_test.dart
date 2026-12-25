import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/data/closed_day_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_cooking_edit_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cooking_edit_row.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_planned_entry_repository.dart';
import '../../test/features/kochmodus/amount_keypad.dart';
import '../../test/features/kochmodus/kochmodus_fixtures.dart';
import '../../test/features/kochmodus/presentation/kochmodus_cooking_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_page_harness.dart';
import '../../test/features/recipes/cook_run_fixtures.dart';
import '../../test/features/shoppinglist/support/fake_shopping_list_repository.dart';
import '../../test/helpers/fake_prepared_meal_repository.dart';
import '../../test/helpers/fake_recipe_assignment_client.dart';
import '../../test/helpers/fake_recipe_estimate_client.dart';
import '../../test/helpers/memory_app_preferences.dart';

/// The menu "⋯" in the head of the recipe page; it holds "Bearbeiten".
const _menuKey = ValueKey<String>('recipe-menu');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('while a cooking runs, the menu entry "Bearbeiten" of the '
      'recipe page opens "Für dieses Kochen ändern"; a changed amount shows '
      'on the recipe '
      'page and leaves the recipe as it is', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    addRecipe(
      harness,
      kochmodusRecipe().copyWith(id: 'stew', name: 'Bauerntopf'),
    );
    await harness.store(
      tester,
      buildCookRun(
        id: 'recipe-stew',
        recipeId: 'stew',
        lines: [
          textLine('line-0', '500 g Hackfleisch'),
          textLine('line-1', '200 g Karotten'),
        ],
      ),
    );
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 1600);
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: AppRoutes.homeRecipePath('stew'),
      routes: [
        GoRoute(
          path: AppRoutes.homeRecipe,
          builder: (context, state) =>
              RecipePage(recipeId: state.pathParameters['recipeId']!),
        ),
        GoRoute(
          path: AppRoutes.homeCookRunEdit,
          builder: (context, state) =>
              KochmodusCookingEditPage(runId: state.pathParameters['runId']!),
        ),
      ],
    );
    addTearDown(router.dispose);
    harness
      ..router = router
      ..extraOverrides = [
        preparedMealRepositoryProvider.overrideWithValue(
          FakePreparedMealRepository(),
        ),
        recipeEstimateTemplateClientProvider.overrideWithValue(
          FakeRecipeEstimateClient(noAnswer: true).request,
        ),
        recipeAssignmentTemplateClientProvider.overrideWithValue(
          FakeRecipeAssignmentClient().request,
        ),
        shoppingListRepositoryProvider.overrideWithValue(
          FakeShoppingListRepository(),
        ),
        plannedEntryRepositoryProvider.overrideWithValue(
          FakePlannedEntryRepository(),
        ),
        closedDayRepositoryProvider.overrideWithValue(
          ClosedDayRepository(MemoryAppPreferences(), 'user-1'),
        ),
      ];
    final container = ProviderContainer(overrides: harness.overrides);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await harness.idle(tester);

    await tester.tap(find.byKey(_menuKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RecipePage.editKey));
    await harness.idle(tester);
    await tester.pumpAndSettle();

    expect(find.byType(KochmodusCookingEditPage), findsOneWidget);
    expect(find.text('Für dieses Kochen ändern'), findsOneWidget);

    await tester.tap(find.byKey(KochmodusCookingEditRow.amountKey('line-0')));
    await harness.idle(tester);
    await tapAmountDigits(tester, '400');
    await tester.tap(find.byKey(KochmodusAmountSheet.applyKey));
    await harness.idle(tester);
    await tester.tap(find.text('Für dieses Kochen übernehmen'));
    await harness.idle(tester);
    await tester.pumpAndSettle();

    expect(find.byType(RecipePage), findsOneWidget);
    expect(find.textContaining('Für dieses Kochen geändert:'), findsWidgets);
    final run = await harness.storedRun(tester, 'recipe-stew');
    expect(run.lineOf('line-0')!.amount, 400);
    // The recipe stays as it is.
    expect(harness.cook.templates.templates.single.recipeIngredients, [
      '500 g Hackfleisch',
      '200 g Karotten',
    ]);
  });
}
