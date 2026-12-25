import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/product_search_hub/application/product_search_row.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_row_tile.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../test/features/kochmodus/kochmodus_fixtures.dart';
import '../../test/features/kochmodus/pick_window_keys.dart';
import '../../test/features/kochmodus/presentation/kochmodus_cooking_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_page_harness.dart';
import '../../test/features/kochmodus/presentation/kochmodus_pick_support.dart';
import '../../test/features/product_search_hub/acceptance/recipe_plain_food_harness.dart';
import '../../test/features/product_search_hub/support/fake_product_search_sources.dart';
import '../../test/features/recipes/cook_run_fixtures.dart';

CookRun _run(List<CookRunLine> lines) => buildCookRun(
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const [],
  lines: lines,
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // The assign page of recipe `t1`, with the fakes of the window.
  Future<void> openAssign(
    WidgetTester tester,
    KochmodusCookingHarness harness,
  ) => openPage(
    tester,
    harness,
    const KochmodusAssignPage(recipeId: 't1'),
    locale: const Locale('de'),
    routes: [
      GoRoute(
        path: AppRoutes.homeCookRun,
        builder: (context, state) =>
            KochmodusPage.run(runId: state.pathParameters['runId']!),
      ),
    ],
  );

  testWidgets('"5 EL Olivenöl" asks the food pick by weight, and "Mit KI '
      'schätzen" gives a food the line takes 50 ml of', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    await harness.store(
      tester,
      _run([
        textLine(
          'a',
          '5 EL Olivenöl',
          conversion: const CookLineConversion(
            amountPerPiece: 10,
            unit: TemplateIngredientUnit.milliliter,
          ),
        ),
        textLine('b', 'Milch'),
      ]),
    );
    await openAssign(tester, harness);

    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await harness.idle(tester);
    expect(find.byKey(pickWindowKey), findsOneWidget);
    await pickByEstimate(tester, harness);
    // P19: a one-tap "Mit KI schätzen" takes the whole food at once.
    expect(find.byType(KochmodusTakeSheet), findsNothing);

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    final stored = await harness.storedRun(tester, 'recipe-t1');
    final takes =
        (stored.lines.singleWhere((line) => line.id == 'a').settlement
                as LineAssigned)
            .takes;
    expect(takes.single.amount, 50);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('"2 EL Honig" takes a standard spoon from the jar the cook '
      'taps', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    await harness.stock(tester, [
      stockItem('jar', 250).copyWith(name: 'Honig'),
    ]);
    await harness.store(
      tester,
      _run([textLine('a', '2 EL Honig'), textLine('b', 'Milch')]),
    );
    await openAssign(tester, harness);

    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await harness.idle(tester);
    // The app takes nothing by itself: the cook taps the jar.
    expect(find.byKey(KochmodusEnteredCard.cardKey), findsNothing);
    await tester.tap(find.byKey(pickRowKey('jar')));
    await harness.idle(tester);
    // K18: a food kept by weight on a line in spoons or pieces asks how much;
    // "Beim Kochen wiegen" leaves the weight to the cooking.
    await tester.tap(
      find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.later)),
    );
    await harness.idle(tester);

    expect(find.byKey(pickWindowKey), findsNothing);
    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    final stored = await harness.storedRun(tester, 'recipe-t1');
    final takes =
        (stored.lines.singleWhere((line) => line.id == 'a').settlement
                as LineAssigned)
            .takes;
    expect(takes.single.itemId, 'jar');
    expect(takes.single.amount, 30);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('"1 TL Zimt" takes the 4 g that are left and asks for nothing '
      'more', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    await harness.stock(tester, [stockItem('z', 4).copyWith(name: 'Zimt')]);
    await harness.store(
      tester,
      _run([textLine('a', '1 TL Zimt'), textLine('b', 'Milch')]),
    );
    await openAssign(tester, harness);

    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await harness.idle(tester);
    await tester.tap(find.byKey(pickRowKey('z')));
    await harness.idle(tester);
    // K18: a food kept by weight on a line in spoons or pieces asks how much;
    // "Beim Kochen wiegen" leaves the weight to the cooking.
    await tester.tap(
      find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.later)),
    );
    await harness.idle(tester);

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(find.byKey(KochmodusCardAnswers.buyRestKey), findsNothing);
    final stored = await harness.storedRun(tester, 'recipe-t1');
    final takes =
        (stored.lines.singleWhere((line) => line.id == 'a').settlement
                as LineAssigned)
            .takes;
    expect(takes.single.itemId, 'z');
    expect(takes.single.amount, 4);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('"1 Zwiebel" on a food kept in g is weighed while cooking', (
    tester,
  ) async {
    final harness = await KochmodusCookingHarness.open();
    await harness.stock(tester, [
      stockItem('onion', 800).copyWith(name: 'Zwiebel'),
    ]);
    await harness.store(
      tester,
      _run([textLine('a', '1 Zwiebel'), textLine('b', 'Milch')]),
    );
    await openAssign(tester, harness);

    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await harness.idle(tester);
    await tester.tap(find.byKey(pickRowKey('onion')));
    await harness.idle(tester);
    // K18: a food kept by weight on a line in spoons or pieces asks how much;
    // "Beim Kochen wiegen" leaves the weight to the cooking.
    await tester.tap(
      find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.later)),
    );
    await harness.idle(tester);
    // The weight comes while cooking: the tapped food covers the line and the
    // picker closes at once.

    // No guess is passed off as a weight: the cook weighs it while cooking.
    final l10n = harness.l10n(tester);
    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(
      find.text(l10n.kochmodusEnteredFromStockWeigh('800\u00A0g')),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('"240 g Reis" with the plain-food card: the server knows the '
      'plain food, so the line takes it and the AI is not asked', (
    tester,
  ) async {
    final harness = await KochmodusCookingHarness.open();
    // This test brings its own fakes of the search.
    harness.extraOverrides = const [];
    final foods = FakeGenericFoods(
      const ServerWord.knows({'Reis': serverReisRoh}),
    );
    final estimates = FakeEstimates(null);
    await harness.stock(tester, const []);
    await harness.store(
      tester,
      _run([textLine('a', '240 g Reis'), textLine('b', 'Milch')]),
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
        genericFoodRepositoryProvider.overrideWithValue(foods),
        foodEstimateRepositoryProvider.overrideWithValue(estimates),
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
    // The card of the plain food (P14): a tap on it is the pick (P18).
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is ProductSearchRowTile &&
            widget.row.source is ProductSearchGenericSource,
      ),
    );
    await harness.idle(tester);
    if (find.byType(KochmodusTakeSheet).evaluate().isNotEmpty) {
      await tester.tap(
        find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.later)),
      );
      await harness.idle(tester);
    }

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(foods.requests, isNotEmpty, reason: 'the list was asked');
    expect(estimates.descriptions, isEmpty, reason: 'the AI is not asked');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
