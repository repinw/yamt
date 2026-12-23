// GF16 (product_search_hub): the card of the Kochmodus after "Egal,
// irgendeins". The real food pick page runs inside the real cooking page;
// only the plain-food lookup of the search server and the AI are faked.

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/presentation/models/food_pick_route_args.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_search_lookup_result.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_recipe_view/product_search_hub_recipe_guess.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/fake_connectivity.dart';
import '../../product_search_hub/acceptance/recipe_plain_food_harness.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';

CookRun _run(List<CookRunLine> lines) => buildCookRun(
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const [],
  lines: lines,
);

/// Opens the cooking page with the line [text] and a second line, taps
/// "Hab ich" and then "Egal, irgendeins" on the real food pick, with the
/// search server answering by [server] and the AI by [ai].
Future<void> _egalIrgendeins(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String text, {
  required ServerWord server,
  FoodEstimate? ai,
  bool onlyLine = false,
}) async {
  await harness.stock(tester, const []);
  await harness.store(
    tester,
    _run([textLine('a', text), if (!onlyLine) textLine('b', 'Milch')]),
  );
  await openPage(
    tester,
    harness,
    const KochmodusAssignPage(recipeId: 't1'),
    locale: const Locale('de'),
    overrides: [
      connectivityProvider.overrideWithValue(FakeConnectivity()),
      genericFoodRepositoryProvider.overrideWithValue(FakeGenericFoods(server)),
      foodEstimateRepositoryProvider.overrideWithValue(FakeEstimates(ai)),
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
}

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Finder inCard(Finder what) => find.descendant(
    of: find.byKey(KochmodusEnteredCard.cardKey),
    matching: what,
  );

  testWidgets('GF16: "240 g Reis" taken from the list: the food is named '
      '"Reis" and the card reads "240\u00A0g eingetragen. Wir nehmen alles."', (
    tester,
  ) async {
    await _egalIrgendeins(
      tester,
      harness,
      '240 g Reis',
      server: const ServerWord.knows({'Reis': serverReisRoh}),
    );

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(inCard(find.text('Reis')), findsOneWidget);
    expect(
      inCard(find.text('240\u00A0g eingetragen. Wir nehmen alles.')),
      findsOneWidget,
    );
    // Must not: "Werte geschätzt" for a plain food.
    expect(inCard(find.textContaining('Werte geschätzt')), findsNothing);
  });

  testWidgets('GF16: with "240 g Reis" as the only line, "Alles bereit" counts '
      'the line without an estimate mark (842,4 kcal over 4 portions)', (
    tester,
  ) async {
    await _egalIrgendeins(
      tester,
      harness,
      '240 g Reis',
      server: const ServerWord.knows({'Reis': serverReisRoh}),
      onlyLine: true,
    );

    expect(find.text('Alles bereit'), findsOneWidget);
    // 842,4 kcal over the 4 portions of the recipe: 211 per portion.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            RegExp(r'^Pro Portion · 211 kcal$').hasMatch(widget.data ?? ''),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('≈'), findsNothing);
  });

  testWidgets('GF16: the line "240 g Reis, gekocht" reaches the list with '
      'its comma: the cooked rice, 240 g, 280,8 kcal for 4 portions', (
    tester,
  ) async {
    await _egalIrgendeins(
      tester,
      harness,
      '240 g Reis, gekocht',
      server: const ServerWord.knows({
        'Reis, gekocht': serverReisGekocht,
        'Reis': serverReisRoh,
      }),
      onlyLine: true,
    );

    expect(
      inCard(find.text('240\u00A0g eingetragen. Wir nehmen alles.')),
      findsOneWidget,
    );
    // 280,8 kcal over the 4 portions: 70 per portion, not the 211 of raw rice.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            RegExp(r'^Pro Portion · 70 kcal$').hasMatch(widget.data ?? ''),
      ),
      findsOneWidget,
    );
  });

  testWidgets('GF16: "2 Eier" taken from the list: no "Werte geschätzt"', (
    tester,
  ) async {
    await _egalIrgendeins(
      tester,
      harness,
      '2 Eier',
      server: const ServerWord.knows({'Eier': serverEi}),
    );

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(inCard(find.textContaining('Werte geschätzt')), findsNothing);
  });

  testWidgets('GF16: "3 Zehen Knoblauch" from the list, the weight of one '
      'Zehe estimated: no "Werte geschätzt" (the values come from the list)', (
    tester,
  ) async {
    await _egalIrgendeins(
      tester,
      harness,
      '3 Zehen Knoblauch',
      server: const ServerWord.knows({'Knoblauch': serverKnoblauch}),
      ai: aiEstimate('Knoblauch', portionGrams: 4),
    );

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(inCard(find.textContaining('Werte geschätzt')), findsNothing);
  });

  testWidgets('GF16: the AI estimate for "1 Pandanblatt" still reads '
      '"Werte geschätzt. Wir nehmen …" as today', (tester) async {
    await _egalIrgendeins(
      tester,
      harness,
      '1 Pandanblatt',
      server: const ServerWord.knowsNothing(),
      ai: aiEstimate('Pandanblatt', portionGrams: 20),
    );

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(
      inCard(find.textContaining('Werte geschätzt. Wir nehmen')),
      findsOneWidget,
    );
  });
}
