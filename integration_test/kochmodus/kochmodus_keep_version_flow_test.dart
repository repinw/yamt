// The way of "Als Fassung merken?": finish a changed cooking, the card on the
// end screen, "Merken", a name, then the recipe page lists the new Fassung.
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
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_save_sheet.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_version_button.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_done_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_version_card.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_planned_entry_repository.dart';
import '../../test/features/kochmodus/acceptance/kochen_harness.dart';
import '../../test/features/kochmodus/acceptance/p33_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_cooking_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_page_harness.dart';
import '../../test/features/shoppinglist/support/fake_shopping_list_repository.dart';
import '../../test/helpers/fake_prepared_meal_repository.dart';
import '../../test/helpers/fake_recipe_assignment_client.dart';
import '../../test/helpers/fake_recipe_estimate_client.dart';
import '../../test/helpers/memory_app_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a cooking with Hack 400 g and no Kümmel: "Merken" saves '
      '"Fassung 1", which the recipe page then offers', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    harness.utensils.utensils = [];
    addRecipe(harness, kochenRecipe());
    await harness.stock(tester, endStock());
    final run = changedRun();
    await harness.store(tester, run);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 3000);
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: AppRoutes.homeCookRunPath(run.id),
      routes: [
        GoRoute(
          path: AppRoutes.homeCookRun,
          builder: (context, state) =>
              KochmodusPage.run(runId: state.pathParameters['runId']!),
        ),
        GoRoute(
          path: AppRoutes.homeRecipe,
          builder: (context, state) =>
              RecipePage(recipeId: state.pathParameters['recipeId']!),
        ),
        GoRoute(
          path: AppRoutes.homeInventoryTemplates,
          builder: (context, state) => const Scaffold(),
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

    // The button has no key yet: its text is the only way in.
    await tester.tap(find.text('In den Vorrat legen'));
    await harness.idle(tester);
    expect(find.byKey(KochmodusVersionCard.cardKey), findsOneWidget);

    await tester.tap(find.byKey(KochmodusVersionCard.keepKey));
    await harness.idle(tester);
    expect(find.byKey(RecipeSaveSheet.sheetKey), findsOneWidget);
    await tester.tap(find.text('Als neue Fassung'));
    await harness.idle(tester);
    await tester.pumpAndSettle();

    expect(find.byKey(KochmodusVersionCard.savedKey), findsOneWidget);
    await tester.tap(find.byKey(KochmodusDoneView.cookbookKey));
    await harness.idle(tester);
    router.go(AppRoutes.homeRecipePath('t1'));
    await harness.idle(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RecipeVersionButton.buttonKey));
    await harness.idle(tester);
    await tester.pumpAndSettle();

    expect(find.text('Fassung 1'), findsWidgets);
  });
}
