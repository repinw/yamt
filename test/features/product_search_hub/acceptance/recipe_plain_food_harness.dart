// Harness of the acceptance tests of "Egal, irgendeins" with plain foods
// (#967, GF14 to GF16). Only the data layer is faked: the plain-food lookup
// of the search server and the AI estimate. The real search page, its button
// and its controller run.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/application/template_ingredient_unit_mapper.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/application/cook_pick_need.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_search_lookup_result.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_recipe_view/product_search_hub_recipe_guess.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_voice_search_service.dart';

export '../../inventory/support/generic_food_server_examples.dart';

/// What the search server does when the app asks for plain foods by names.
class ServerWord {
  /// Knows exactly the names of [foods] (name to food as the server sends
  /// it) and answers null for every other name, like the real list.
  const new knows(this.foods) : fails = false;

  /// Knows none of the names.
  const new knowsNothing() : foods = const {}, fails = false;

  /// Does not answer, or answers with something unreadable.
  const new fails() : foods = const {}, fails = true;

  /// The foods it knows by name.
  final Map<String, Map<String, Object?>> foods;

  /// Whether it does not answer.
  final bool fails;
}

/// The plain-food lookup of the search server; records every request.
class FakeGenericFoods implements GenericFoodRepository {
  /// Answers by [word].
  new(this.word);

  /// What the server does.
  final ServerWord word;

  /// The names of every request, in order of the requests and of the names.
  final requests = <List<String>>[];

  @override
  Future<GenericFood?> loadFood(List<String> names) async {
    requests.add([...names]);
    // A real answer takes a turn.
    await Future<void>.delayed(Duration.zero);
    if (word.fails) throw StateError('the search server does not answer');
    for (final name in names) {
      final food = word.foods[name];
      if (food != null) return GenericFood.fromJson(food);
    }
    return null;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The AI estimate; records every description asked.
class FakeEstimates implements FoodEstimateRepository {
  /// Answers with [answer], or fails when it is null.
  new(this.answer);

  /// The estimate that comes back; null makes the AI fail.
  final FoodEstimate? answer;

  /// Every description the AI was asked for, in order.
  final descriptions = <String>[];

  @override
  Future<FoodEstimate> loadEstimate({
    required String description,
    required List<FoodEstimatePhoto> photos,
  }) async {
    descriptions.add(description);
    await Future<void>.delayed(Duration.zero);
    final estimate = answer;
    if (estimate == null) throw StateError('the AI does not answer');
    return estimate;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// An AI estimate of [name] that weighs [portionGrams] for one portion and
/// whose values are far from any plain food of the list (999 kcal, so that a
/// value taken from it shows).
FoodEstimate aiEstimate(String name, {required double portionGrams}) =>
    FoodEstimate(
      name: name,
      portionGrams: portionGrams,
      kcalLean: 900,
      kcalRich: 1100,
      per100: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
        per100Kcal: 999,
        per100Protein: 77,
        per100Carbs: 66,
        per100Fat: 55,
      ),
      ingredients: const [],
    );

/// What the Kochmodus hands to the food pick of "Egal, irgendeins" for the
/// recipe line [text] whose recipe gives one piece or spoon the weight
/// [conversion]: read and turned into the pick's need by the Kochmodus'
/// own functions (`readCookLineText`, `cookPickNeed`), so that a line in
/// spoons or in a measure arrives as the Kochmodus sends it.
ProductSearchHubRouteArgs recipeLineArgs(
  String text, {
  CookLineConversion? conversion,
  bool takesFromStock = false,
}) {
  final pick = cookPickNeed(
    readCookLineText(const TemplateIngredientParser(), text),
    conversion,
  );
  return ProductSearchHubRouteArgs(
    mode: ProductSearchHubMode.mealFood,
    ingredient: text,
    initialQuery: cookLineFoodName(text),
    ingredientUnit: pick.need?.unit.toInventoryAmountUnit(),
    ingredientNeed: pick.need?.amount,
    pieceWeight: pick.pieceWeight,
    takesFromStock: takesFromStock,
    autofocusSearchField: false,
  );
}

/// A run of the food pick page.
class PickRun {
  /// What the page popped.
  Object? popped;

  /// Whether the page was left.
  bool closed = false;

  /// The plain-food lookup.
  late FakeGenericFoods foods;

  /// The AI.
  late FakeEstimates estimates;

  /// The picked food, when the page popped a new one.
  InventoryItem get item => (popped! as RecipeFoodNew).food.result.item;

  /// The amount that goes into the Vorrat, in stored units.
  int get amount => (popped! as RecipeFoodNew).food.request.inventoryAmount;

  /// What the line takes, in grams or ml: a count of pieces times the weight
  /// of one.
  double get grams {
    final unit = item.amountUnit!;
    final shown = inventoryAmountToDisplayValue(
      amount: amount,
      unit: unit,
      scale: item.amountScale,
    );
    return unit == InventoryAmountUnit.piece
        ? shown * item.servingQuantity!
        : shown;
  }

  /// The count of pieces; null for a food in grams or ml.
  double? get pieces {
    final unit = item.amountUnit!;
    return unit == InventoryAmountUnit.piece
        ? inventoryAmountToDisplayValue(
            amount: amount,
            unit: unit,
            scale: item.amountScale,
          )
        : null;
  }

  /// Energy of what the line takes.
  double get kcal => (item.nutrition!.per100Kcal ?? 0) * grams / 100;

  /// Fat of what the line takes.
  double get fat => (item.nutrition!.per100Fat ?? 0) * grams / 100;

  /// Carbs of what the line takes.
  double get carbs => (item.nutrition!.per100Carbs ?? 0) * grams / 100;

  /// Protein of what the line takes.
  double get protein => (item.nutrition!.per100Protein ?? 0) * grams / 100;
}

const _openKey = ValueKey<String>('open');

/// Opens the food pick page of [args] in German on a phone, the way the
/// Kochmodus does for a recipe line, with the search server answering by
/// [server] and the AI by [ai] (null: it fails).
Future<PickRun> openRecipePick(
  WidgetTester tester, {
  required ProductSearchHubRouteArgs args,
  required ServerWord server,
  FoodEstimate? ai,
  List<InventoryItem> stock = const [],
}) async {
  final run = PickRun()
    ..foods = FakeGenericFoods(server)
    ..estimates = FakeEstimates(ai);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(800, 1600);
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: TextButton(
            key: _openKey,
            onPressed: () async {
              final result = await context.push<Object?>(
                AppRoutes.homeProductSearchHub,
              );
              run
                ..popped = result
                ..closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.homeProductSearchHub,
        builder: (context, state) => ProductSearchHubPage(
          args: args,
          lookupProducts: ({
            required query,
            required limit,
            store,
            brand,
            weight,
          }) async => ProductSearchHubSearchLookupResult.success(const []),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        voiceSearchServiceProvider.overrideWithValue(FakeVoiceSearchService()),
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository(stock),
        ),
        genericFoodRepositoryProvider.overrideWithValue(run.foods),
        foodEstimateRepositoryProvider.overrideWithValue(run.estimates),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.tap(find.byKey(_openKey));
  await tester.pumpAndSettle();
  return run;
}

/// Taps "Egal, irgendeins" once and waits until the page has answered.
Future<void> tapAnything(WidgetTester tester) async {
  await tester.tap(find.byKey(RecipeGuessButton.buttonKey));
  await tester.pumpAndSettle();
}
