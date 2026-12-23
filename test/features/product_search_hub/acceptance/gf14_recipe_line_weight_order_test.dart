// GF14 (product_search_hub), the block "What 'the recipe gives' means, and
// the order for the weight of one piece": a SAVED recipe of the cookbook with
// the weight the AI estimated for each line (`recipeLineWeights`), cooked in
// the Kochmodus: "Hab ich", then "Egal, irgendeins". The result is read from
// the food that lands in the Vorrat and from the kcal the Kochmodus shows.
// Only the repositories (plain-food lookup, AI estimate) are faked; the
// cooking page, the run draft and the food pick run for real.

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/presentation/models/food_pick_route_args.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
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

import '../../../helpers/fake_connectivity.dart';
import '../../kochmodus/presentation/kochmodus_cooking_harness.dart';
import '../../kochmodus/presentation/kochmodus_page_harness.dart';
import 'recipe_plain_food_harness.dart';

/// What the cook sees and what lands in the Vorrat after the run of one line.
class _Result {
  new(this.item, this.estimates, this.foods);

  final InventoryItem item;
  final FakeEstimates estimates;
  final FakeGenericFoods foods;

  /// The count of pieces, null for a food in g or ml.
  double? get pieces => item.amountUnit == InventoryAmountUnit.piece
      ? inventoryAmountToDisplayValue(
          amount: item.initialAmount,
          unit: item.amountUnit!,
          scale: item.amountScale,
        )
      : null;

  /// The weight of one piece, null for a food in g or ml.
  double? get pieceGrams => pieces == null ? null : item.servingQuantity;

  /// What the line takes, in grams.
  double get grams => pieces == null
      ? inventoryAmountToDisplayValue(
          amount: item.initialAmount,
          unit: item.amountUnit!,
          scale: item.amountScale,
        )
      : pieces! * item.servingQuantity!;

  double get kcal => (item.nutrition!.per100Kcal ?? 0) * grams / 100;
}

RecipeLineWeight _ai(int grams) => RecipeLineWeight(
  amount: grams,
  unit: RecipeLineWeightUnit.gram,
  source: RecipeLineWeightSource.ai,
);

RecipeLineWeight _typed(int grams) => RecipeLineWeight(
  amount: grams,
  unit: RecipeLineWeightUnit.gram,
  source: RecipeLineWeightSource.user,
);

/// A saved recipe of [portions] portions with the one line [line] and the
/// weight [weight] the recipe holds for it.
PreparedMeal _recipe(
  String line,
  RecipeLineWeight weight, {
  int portions = 2,
}) => kochmodusRecipe(ingredients: [line]).copyWith(
  totalPortions: portions,
  recipeLineWeights: {line: weight},
);

/// Opens the Kochmodus of the saved [recipe] (for [portions] portions, the
/// recipe's own when null), taps "Hab ich" and "Egal, irgendeins".
Future<_Result> _cook(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  PreparedMeal recipe, {
  required ServerWord server,
  FoodEstimate? ai,
  int? portions,
}) async {
  final foods = FakeGenericFoods(server);
  final estimates = FakeEstimates(ai);
  addRecipe(harness, recipe);
  await harness.stock(tester, const []);
  await openPage(
    tester,
    harness,
    KochmodusAssignPage(recipeId: recipe.id, portions: portions),
    locale: const Locale('de'),
    overrides: [
      connectivityProvider.overrideWithValue(FakeConnectivity()),
      genericFoodRepositoryProvider.overrideWithValue(foods),
      foodEstimateRepositoryProvider.overrideWithValue(estimates),
    ],
    routes: [
      GoRoute(
        path: AppRoutes.homeCookRun,
        builder: (context, state) =>
            KochmodusPage.run(runId: state.pathParameters['runId']!),
      ),
      GoRoute(
        path: AppRoutes.homeFoodPick,
        builder: (context, state) {
          final args = state.extra! as FoodPickRouteArgs;
          return ProductSearchHubPage(
            args: ProductSearchHubRouteArgs(
              mode: ProductSearchHubMode.mealFood,
              initialQuery: args.query,
              autofocusSearchField: false,
              ingredient: args.ingredient,
              pieceWeight: args.pieceWeight,
              pieceWeightEstimated: args.pieceWeightEstimated,
              ingredientUnit: args.ingredientUnit,
              ingredientNeed: args.ingredientNeed,
              takesFromStock: args.takesFromStock,
              heldItemIds: args.heldItemIds,
            ),
            lookupProducts: ({
              required query,
              required limit,
              store,
              brand,
              weight,
            }) async => ProductSearchHubSearchLookupResult.success(const []),
          );
        },
      ),
    ],
  );
  await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
  await harness.idle(tester);
  await tester.tap(find.byKey(RecipeGuessButton.buttonKey));
  await harness.idle(tester);
  // A new food in pieces may ask how much of it is taken: leave it to the
  // cooking.
  if (find.byType(KochmodusTakeSheet).evaluate().isNotEmpty) {
    await tester.tap(
      find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.later)),
    );
    await harness.idle(tester);
  }
  return _Result(harness.cook.inventory.items.single, estimates, foods);
}

/// The "Pro Portion" line of "Alles bereit" for [kcal] kcal.
Finder _perPortion(int kcal) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      RegExp('^Pro Portion · (≈ )?$kcal kcal\$').hasMatch(widget.data ?? ''),
  description: 'a Text "Pro Portion · [≈ ]$kcal kcal"',
);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('GF14: saved recipe "2 Eier" with the AI weight 100 g: 2 Stück '
      'of 55 g (the list), 110 g, 148,5 kcal', (tester) async {
    final result = await _cook(
      tester,
      harness,
      _recipe('2 Eier', _ai(100)),
      server: const ServerWord.knows({'Eier': serverEi}),
    );

    expect(result.pieces, 2);
    expect(result.pieceGrams, 55);
    expect(result.grams, closeTo(110, 0.001));
    expect(result.kcal, closeTo(148.5, 0.001));
    // 148,5 kcal over the 2 portions of the recipe: 74 per portion.
    expect(find.text('Alles bereit'), findsOneWidget);
    expect(_perPortion(74), findsOneWidget);
  });

  testWidgets('GF14: saved recipe "1 Zwiebel" with the AI weight 100 g: '
      '1 Stück of 160 g (the list), 54,4 kcal', (tester) async {
    final result = await _cook(
      tester,
      harness,
      _recipe('1 Zwiebel', _ai(100)),
      server: const ServerWord.knows({'Zwiebel': serverZwiebel}),
    );

    expect(result.pieces, 1);
    expect(result.pieceGrams, 160);
    expect(result.kcal, closeTo(54.4, 0.001));
    // 54,4 kcal over the 2 portions: 27 per portion.
    expect(_perPortion(27), findsOneWidget);
  });

  testWidgets('GF14: saved recipe "1 Zwiebel" with 80 g typed by the cook: '
      '1 Stück of 80 g, 27,2 kcal', (tester) async {
    final result = await _cook(
      tester,
      harness,
      _recipe('1 Zwiebel', _typed(80)),
      server: const ServerWord.knows({'Zwiebel': serverZwiebel}),
    );

    expect(result.pieces, 1);
    expect(result.pieceGrams, 80);
    expect(result.kcal, closeTo(27.2, 0.001));
    // 27,2 kcal over the 2 portions: 13,6, shown as 14.
    expect(_perPortion(14), findsOneWidget);
  });

  testWidgets('GF14: saved recipe "3 Zehen Knoblauch" with the AI weight '
      '15 g: 3 Stück of 5 g, 14,55 kcal, the AI is not asked', (tester) async {
    final result = await _cook(
      tester,
      harness,
      _recipe('3 Zehen Knoblauch', _ai(15)),
      server: const ServerWord.knows({'Knoblauch': serverKnoblauch}),
      // A wrong build that asks gets 4 g per portion, not 5 g per piece.
      ai: aiEstimate('Knoblauch', portionGrams: 4),
    );

    expect(result.estimates.descriptions, isEmpty);
    expect(result.pieces, 3);
    expect(result.pieceGrams, 5);
    expect(result.grams, closeTo(15, 0.001));
    expect(result.kcal, closeTo(14.55, 0.001));
  });

  testWidgets('GF14: saved recipe "2 Eier" for 2 portions, AI weight 100 g, '
      'cooked for 4 portions: 4 Stück of 55 g', (tester) async {
    final result = await _cook(
      tester,
      harness,
      _recipe('2 Eier', _ai(100)),
      server: const ServerWord.knows({'Eier': serverEi}),
      portions: 4,
    );

    expect(result.pieces, 4);
    expect(result.pieceGrams, 55);
    expect(result.grams, closeTo(220, 0.001));
    expect(result.kcal, closeTo(297, 0.001));
  });

  testWidgets('GF14: saved recipe "1 Pandanblatt" (not in the list) with an '
      'AI weight for the line: the AI estimate is asked as today', (
    tester,
  ) async {
    final result = await _cook(
      tester,
      harness,
      _recipe('1 Pandanblatt', _ai(10)),
      server: const ServerWord.knowsNothing(),
      ai: aiEstimate('Pandanblatt', portionGrams: 20),
    );

    expect(result.estimates.descriptions, isNotEmpty);
    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(KochmodusEnteredCard.cardKey),
        matching: find.textContaining('Werte geschätzt. Wir nehmen'),
      ),
      findsOneWidget,
    );
  });
}
