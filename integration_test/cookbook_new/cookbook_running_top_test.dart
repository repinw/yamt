import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/closed_day_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_card.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_running_section.dart';
import 'package:yamt/features/home/home_page.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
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
  FakeCookRunRepository? runRepository,
  List<CookRun> runs = const [],
  void Function(GoRouter router)? onRouter,
  String userId = 'uid-1',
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
  onRouter?.call(router);

  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 2, 20)),
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(FakeSignedInUser(userId)),
      ),
      cookRunRepositoryProvider.overrideWithValue(
        runRepository ?? FakeCookRunRepository(runs: runs),
      ),
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      plannedEntryRepositoryProvider.overrideWithValue(
        plans ?? FakePlannedEntryRepository(),
      ),
      closedDayRepositoryProvider.overrideWithValue(
        ClosedDayRepository(MemoryAppPreferences(), 'user-1'),
      ),
      inventoryItemRepositoryProvider.overrideWithValue(_Inventory([_pasta])),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(meals: meals),
      ),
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
  @override
  Stream<List<InventoryItem>> watchAll() => Stream.value(items);

  @override
  Future<List<InventoryItem>> readAll() async => items;

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> items) => replaceItems(items);
}

/// Cook runs that can be finished while the page watches them.
class _LiveRuns extends FakeCookRunRepository {
  new({required super.runs}) : _runs = runs;

  List<CookRun> _runs;
  final _controllers = <StreamController<List<CookRun>>>[];

  @override
  Stream<List<CookRun>> watchAll() {
    final controller = StreamController<List<CookRun>>();
    _controllers.add(controller);
    controller.add(_runs);
    return controller.stream;
  }

  /// A run that starts while the page watches.
  void add(CookRun run) => _set([..._runs, run]);

  /// A finished run is deleted, so it leaves every watcher.
  void finish(String id) {
    _set([
      for (final run in _runs)
        if (run.id != id) run,
    ]);
  }

  void _set(List<CookRun> next) {
    _runs = next;
    for (final controller in _controllers) {
      controller.add(_runs);
    }
  }
}

const _skipUntilDecided = 'wartet auf User-Entscheidung #980';

// The section titles as the German ARB writes them.
final Finder _runningTitle = find.text('Läuft');
final Finder _withoutRecipeTitle = find.text('Ohne Rezept');
final Finder _recipesTitle = find.text('Rezepte');

CookRun _run(String id, {String recipeId = 'pasta'}) => buildCookRun(
  id: id,
  recipeId: recipeId,
  lines: [cookLine('line-0', settlement: const LineIgnored())],
);

Finder _continue(String id) =>
    find.byKey(CookbookRunningSection.continueKey(id));

/// A small phone; the page scrolls once there are enough recipes.
void _smallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

List<PreparedMeal> _recipes(int count) => [
  for (var i = 0; i < count; i++)
    preparedMealTestData(
      id: 'recipe-$i',
      name: 'Recipe $i',
    ).copyWith(recipeIngredients: const ['200 g Pasta']),
];

ScrollableState _pageScroll(WidgetTester tester) =>
    Scrollable.of(tester.element(_withoutRecipeTitle));

Future<void> _scrollToEnd(WidgetTester tester) async {
  final position = _pageScroll(tester).position;
  position.jumpTo(position.maxScrollExtent);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final manyRecipes = _recipes(14);

  testWidgets('L1: Läuft stands above Ohne Rezept and the recipes', (
    tester,
  ) async {
    _smallPhone(tester);
    await tester.pumpWidget(
      _app(
        templates: FakePreparedMealTemplateRepository(templates: manyRecipes),
        meals: const [],
        runs: [_run('recipe-pasta')],
      ),
    );
    await tester.pumpAndSettle();

    expect(_runningTitle, findsOneWidget);
    final title = tester.getTopLeft(_runningTitle).dy;
    final card = tester.getTopLeft(_continue('recipe-pasta')).dy;
    final withoutRecipe = tester.getTopLeft(_withoutRecipeTitle).dy;
    final recipes = tester.getTopLeft(_recipesTitle).dy;
    expect(title, lessThan(card));
    expect(card, lessThan(withoutRecipe));
    expect(withoutRecipe, lessThan(recipes));
  });

  testWidgets('L1: a run another household member started stands first too', (
    tester,
  ) async {
    _smallPhone(tester);
    await tester.pumpWidget(
      _app(
        templates: FakePreparedMealTemplateRepository(templates: manyRecipes),
        meals: const [],
        runs: [_run('recipe-pasta')],
        // The run is started by uid-1, so for uid-2 it is someone else's.
        userId: 'uid-2',
      ),
    );
    await tester.pumpAndSettle();

    expect(_runningTitle, findsOneWidget);
    expect(
      tester.getTopLeft(_continue('recipe-pasta')).dy,
      lessThan(tester.getTopLeft(_withoutRecipeTitle).dy),
    );
  });

  testWidgets('L1: at offset 0 on a small phone Weiter is inside the view', (
    tester,
  ) async {
    _smallPhone(tester);
    await tester.pumpWidget(
      _app(
        templates: FakePreparedMealTemplateRepository(templates: manyRecipes),
        meals: const [],
        runs: [_run('recipe-pasta')],
      ),
    );
    await tester.pumpAndSettle();

    // The page really scrolls, and it stands at its top.
    final position = _pageScroll(tester).position;
    expect(position.maxScrollExtent, greaterThan(0));
    expect(position.pixels, 0);
    final rect = tester.getRect(_continue('recipe-pasta'));
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(640));
  });

  testWidgets('L2: a finished run leaves Läuft', (tester) async {
    _smallPhone(tester);
    final runs = _LiveRuns(runs: [_run('recipe-pasta')]);
    await tester.pumpWidget(
      _app(
        templates: FakePreparedMealTemplateRepository(templates: manyRecipes),
        meals: const [],
        runRepository: runs,
      ),
    );
    await tester.pumpAndSettle();
    expect(_continue('recipe-pasta'), findsOneWidget);

    runs.finish('recipe-pasta');
    await tester.pumpAndSettle();

    expect(_continue('recipe-pasta'), findsNothing);
  });

  testWidgets('L3: without running runs there is no Läuft', (tester) async {
    _smallPhone(tester);
    await tester.pumpWidget(
      _app(
        templates: FakePreparedMealTemplateRepository(templates: manyRecipes),
        meals: const [],
      ),
    );
    await tester.pumpAndSettle();

    expect(_runningTitle, findsNothing);
    expect(_withoutRecipeTitle, findsOneWidget);
    // Ohne Rezept is the first section: nothing stands above it.
    expect(
      tester.getTopLeft(_withoutRecipeTitle).dy,
      lessThan(tester.getTopLeft(_recipesTitle).dy),
    );
  });

  group('Variante A (Annahme, #980)', () {
    testWidgets('LA1: Läuft stays visible at the top while scrolling', (
      tester,
    ) async {
      _smallPhone(tester);
      await tester.pumpWidget(
        _app(
          templates: FakePreparedMealTemplateRepository(templates: manyRecipes),
          meals: const [],
          runs: [_run('recipe-pasta')],
        ),
      );
      await tester.pumpAndSettle();

      await _scrollToEnd(tester);

      expect(_pageScroll(tester).position.pixels, greaterThan(0));
      expect(_runningTitle, findsOneWidget);
      final card = tester.getRect(_continue('recipe-pasta'));
      // Directly under the top bar: inside the upper part of the view.
      expect(card.top, greaterThanOrEqualTo(0));
      expect(card.bottom, lessThan(240));
      // While the recipes scroll beneath it.
      expect(
        tester.getTopLeft(find.byType(CookbookRecipeCard).last).dy,
        greaterThan(card.bottom),
      );
    });
  }, skip: _skipUntilDecided);

  group('Variante B (Annahme, #980)', () {
    testWidgets('LB1: coming back to the tab shows Läuft at the top', (
      tester,
    ) async {
      _smallPhone(tester);
      late GoRouter router;
      await tester.pumpWidget(
        _app(
          templates: FakePreparedMealTemplateRepository(templates: manyRecipes),
          meals: const [],
          runs: [_run('recipe-pasta')],
          onRouter: (value) => router = value,
        ),
      );
      await tester.pumpAndSettle();
      await _scrollToEnd(tester);
      expect(_pageScroll(tester).position.pixels, greaterThan(0));

      router.go(AppRoutes.homeDiary);
      await tester.pumpAndSettle();
      router.go(AppRoutes.homeInventoryTemplates);
      await tester.pumpAndSettle();

      expect(_pageScroll(tester).position.pixels, 0);
      expect(_runningTitle, findsOneWidget);
      expect(tester.getRect(_continue('recipe-pasta')).top, greaterThan(0));
    });

    testWidgets('LB2: back from the cooking the new run is visible at once', (
      tester,
    ) async {
      _smallPhone(tester);
      late GoRouter router;
      final runs = _LiveRuns(runs: const []);
      await tester.pumpWidget(
        _app(
          templates: FakePreparedMealTemplateRepository(templates: manyRecipes),
          meals: const [],
          runRepository: runs,
          onRouter: (value) => router = value,
        ),
      );
      await tester.pumpAndSettle();
      await _scrollToEnd(tester);

      // Start cooking a recipe from far down, then come back.
      unawaited(router.push(AppRoutes.homeCookRun));
      await tester.pumpAndSettle();
      runs.add(_run('recipe-pasta'));
      router.pop();
      await tester.pumpAndSettle();

      expect(_pageScroll(tester).position.pixels, 0);
      expect(_runningTitle, findsOneWidget);
      expect(tester.getRect(_continue('recipe-pasta')).top, greaterThan(0));

      // While I scroll myself, Läuft scrolls away with the page.
      await _scrollToEnd(tester);
      expect(
        tester.getRect(_continue('recipe-pasta')).bottom,
        lessThanOrEqualTo(0),
      );
    });
  }, skip: _skipUntilDecided);
}
