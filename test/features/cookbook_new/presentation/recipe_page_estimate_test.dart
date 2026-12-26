import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_recipe_assignment_client.dart';
import '../../../helpers/fake_recipe_estimate_client.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';

const _lines = ['200 g Pasta', '100 g Tomaten'];

PreparedMeal _recipe({RecipeEstimate? estimate}) =>
    preparedMealTestData(id: 'pasta').copyWith(
      name: 'Tomatenpasta',
      totalPortions: 2,
      components: const [],
      recipeIngredients: _lines,
      recipeEstimate: estimate,
    );

class _Setup {
  new(PreparedMeal recipe, {FakeRecipeEstimateClient? client})
    : templates = FakePreparedMealTemplateRepository(templates: [recipe]),
      client = client ?? FakeRecipeEstimateClient();

  final FakePreparedMealTemplateRepository templates;
  final FakeRecipeEstimateClient client;

  Widget get app {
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
        preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
        recipeEstimateTemplateClientProvider.overrideWithValue(client.request),
        recipeAssignmentTemplateClientProvider.overrideWithValue(
          FakeRecipeAssignmentClient().request,
        ),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 13, 12)),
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
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }
}

Future<void> _pump(WidgetTester tester, _Setup setup) async {
  tester.view.physicalSize = const Size(400, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(setup.app);
}

/// Lets the page, the fake AI and the fake store run for [milliseconds].
Future<void> _run(WidgetTester tester, [int milliseconds = 200]) async {
  for (var i = 0; i < milliseconds ~/ 20; i += 1) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

void main() {
  final wait = find.text('Nährwerte werden geschätzt …');

  group('while the estimate is made', () {
    testWidgets('a Vorlage never shows it', (tester) async {
      final vorlage = preparedMealTestData(id: 'pasta');
      final setup = _Setup(vorlage);
      await _pump(tester, setup);
      await _run(tester);

      expect(wait, findsNothing);
      expect(setup.client.calls, 0);
    });

    testWidgets('a recipe without lines never shows it', (tester) async {
      final setup = _Setup(
        _recipe().copyWith(recipeIngredients: const <String>[]),
      );
      await _pump(tester, setup);
      await _run(tester);

      expect(wait, findsNothing);
      expect(setup.client.calls, 0);
    });
  });
}
