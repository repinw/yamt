// GF16 (product_search_hub): the card of the Kochmodus after "Egal,
// irgendeins". The real food pick page runs inside the real cooking page;
// only the plain-food lookup of the search server and the AI are faked.

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/presentation/widgets/stock_amount/stock_amount_inputs.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/product_search_hub/application/product_search_row.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_row_tile.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../product_search_hub/acceptance/recipe_plain_food_harness.dart';
import '../../product_search_hub/support/fake_product_search_sources.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'p13_pick_harness.dart' show pickAiKey;

CookRun _run(List<CookRunLine> lines) => buildCookRun(
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const [],
  lines: lines,
);

/// Opens the cooking page with the line [text] and a second line, taps
/// "Hab ich" and then the plain food card (or "Mit KI schätzen") of the
/// real window, with the search server answering by [server] and the AI by
/// [ai].
Future<void> _egalIrgendeins(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String text, {
  required ServerWord server,
  FoodEstimate? ai,
  bool onlyLine = false,
}) async {
  // This test brings its own fakes of the search.
  harness.extraOverrides = const [];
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
      deviceOfflineProvider.overrideWith((ref) => Stream.value(false)),
      offProductSearchRepositoryProvider.overrideWithValue(
        FakeOffProductSearchRepository(),
      ),
      globalFoodItemRepositoryProvider.overrideWithValue(
        FakeGlobalFoodItemRepository(),
      ),
      genericFoodRepositoryProvider.overrideWithValue(FakeGenericFoods(server)),
      foodEstimateRepositoryProvider.overrideWithValue(FakeEstimates(ai)),
    ],
    routes: [
      GoRoute(
        path: AppRoutes.homeCookRun,
        builder: (context, state) =>
            KochmodusPage.run(runId: state.pathParameters['runId']!),
      ),
    ],
  );
  await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
  await harness.idle(tester);
  // The card of the plain food, or "Mit KI schätzen" when the server knows
  // nothing (P14, P19).
  final card = find.byWidgetPredicate(
    (widget) =>
        widget is ProductSearchRowTile &&
        widget.row.source is ProductSearchGenericSource,
  );
  await tester.tap(
    card.evaluate().isNotEmpty ? card.first : find.byKey(pickAiKey),
  );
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
      '"Reis, roh" (P18) and the card reads '
      '"240\u00A0g eingetragen. Wir nehmen alles."', (tester) async {
    await _egalIrgendeins(
      tester,
      harness,
      '240 g Reis',
      server: const ServerWord.knows({'Reis': serverReisRoh}),
    );

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(inCard(find.text('Reis, roh')), findsOneWidget);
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
            RegExp(r'^211\skcal ')
                .hasMatch(widget.textSpan?.toPlainText() ?? ''),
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
            RegExp(r'^70\skcal ')
                .hasMatch(widget.textSpan?.toPlainText() ?? ''),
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

  testWidgets('GF16: "3 Zehen Knoblauch" from the list: the weight of one '
      'Zehe is asked of the cook, not of the AI (P18, K44); after it no '
      '"Werte geschätzt" (the values come from the list)', (tester) async {
    await _egalIrgendeins(
      tester,
      harness,
      '3 Zehen Knoblauch',
      server: const ServerWord.knows({'Knoblauch': serverKnoblauch}),
      ai: aiEstimate('Knoblauch', portionGrams: 4),
    );

    // The page asks how much; the AI's 4 g are not put in.
    expect(find.text('Gewicht, falls du es weißt'), findsOneWidget);
    expect(find.byKey(KochmodusEnteredCard.cardKey), findsNothing);
    await tester.enterText(find.byKey(StockAmountPieceWeight.fieldKey), '4');
    await tester.pump();
    await tester.tap(find.text('Übernehmen'));
    await harness.idle(tester);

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
