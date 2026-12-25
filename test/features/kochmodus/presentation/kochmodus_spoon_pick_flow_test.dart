import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_amount_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/stock_amount/stock_amount_parts.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../acceptance/p13_pick_fixtures.dart'
    show PickQueries, PickSeams, PlainFood;
import '../acceptance/p13_pick_harness.dart' show pickPlain;
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import 'kochmodus_cooking_harness.dart';
import 'kochmodus_page_harness.dart';
import 'kochmodus_pick_support.dart';

// P13 to P19, K18: a line in spoons or pieces asks the window "Welches nimmst
// du?" for the food by weight, and the window searches by the whole name of
// the food.

const _tenMl = CookLineConversion(
  amountPerPiece: 10,
  unit: TemplateIngredientUnit.milliliter,
);

CookRun _run(List<CookRunLine> lines) => buildCookRun(
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const [],
  lines: lines,
);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(
    WidgetTester tester,
    CookRun run, {
    List<InventoryItem> items = const [],
    PickSeams seams = const PickSeams(),
  }) async {
    usePickSeams(harness, seams);
    await harness.stock(tester, items);
    await harness.store(tester, run);
    await openPage(
      tester,
      harness,
      const KochmodusAssignPage(recipeId: 't1'),
      locale: const Locale('de'),
    );
  }

  Future<void> tap(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(key));
    await harness.idle(tester);
  }

  // K18: a food kept by weight on a line in spoons asks how much; the answer
  // leaves the weight to the cooking.
  Future<void> weighWhileCooking(WidgetTester tester) async {
    expect(find.byType(KochmodusTakeSheet), findsOneWidget);
    await tap(tester, KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.later));
  }

  Future<Map<String, int>> takesOf(WidgetTester tester, String lineId) async {
    final run = await harness.storedRun(tester, 'recipe-t1');
    final line = run.lines.singleWhere((line) => line.id == lineId);
    return {
      for (final take in (line.settlement as LineAssigned).takes)
        take.itemId: take.amount,
    };
  }

  group('"Hab ich" on a line in spoons asks the food pick by weight', () {
    testWidgets('"Mit KI schätzen" gives a food that the line takes 50 ml '
        'of, in the weight of a spoon the recipe gives', (tester) async {
      await open(
        tester,
        _run([
          textLine('a', '5 EL Olivenöl', conversion: _tenMl),
          textLine('b', 'Milch'),
        ]),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await pickByEstimate(tester, harness);

      // Changed 2026-12-25 (P19): the whole estimated food at once, "Wie viel
      // nimmst du?" never opens after a one-tap "Mit KI schätzen".
      expect(find.byType(KochmodusTakeSheet), findsNothing);
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      expect((await takesOf(tester, 'a')).values.single, 50);
    });

    testWidgets('a plain food on "2 EL Honig" is taken by a standard '
        'spoon: 30 g', (tester) async {
      await open(
        tester,
        _run([textLine('a', '2 EL Honig'), textLine('b', 'Milch')]),
        seams: const PickSeams(plainFoods: [PlainFood('honig', 'Honig')]),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);

      await tester.tap(pickPlain('honig').first);
      await harness.idle(tester);
      await weighWhileCooking(tester);

      expect((await takesOf(tester, 'a')).values.single, 30);
    });

    testWidgets('"3 Eier" with 60 g a piece take 3 pieces of a plain food, '
        'each of 60 g', (tester) async {
      await open(
        tester,
        _run([
          textLine(
            'a',
            '3 Eier',
            conversion: const CookLineConversion(
              amountPerPiece: 60,
              unit: TemplateIngredientUnit.gram,
            ),
          ),
          textLine('b', 'Milch'),
        ]),
        seams: const PickSeams(plainFoods: [PlainFood('ei', 'Ei')]),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);

      await tester.tap(pickPlain('ei').first);
      await harness.idle(tester);

      // Pieces are counted in thousandths.
      expect((await takesOf(tester, 'a')).values.single, 3000);
      final egg = harness.cook.inventory.items.singleWhere(
        (item) => item.name == 'Ei',
      );
      expect(egg.servingQuantity, 60);
    });
  });

  group('the food pick asks for the whole name of the food', () {
    testWidgets('"1/2 TL Schwarzer Pfeffer" searches "Schwarzer Pfeffer"', (
      tester,
    ) async {
      final queries = PickQueries();
      await open(
        tester,
        _run([
          textLine('a', '1/2 TL Schwarzer Pfeffer'),
          textLine('b', 'Milch'),
        ]),
        seams: PickSeams(queries: queries),
      );

      await tap(tester, KochmodusCardAnswers.haveKey);

      expect(queries.names, contains('Schwarzer Pfeffer'));
      expect(queries.names, isNot(contains('Pfeffer')));
      expect(textRead('Für 1/2 TL Schwarzer Pfeffer'), findsOneWidget);
    });

    testWidgets('a bracket addition is a reading of the plain food (GF14): '
        'the whole text and the main noun go to the server, the line keeps '
        'its text', (tester) async {
      final queries = PickQueries();
      await open(
        tester,
        _run([
          textLine('a', '100 g Frischkäse (Doppelrahmstufe)'),
          textLine('b', 'Milch'),
        ]),
        seams: PickSeams(queries: queries),
      );

      await tap(tester, KochmodusCardAnswers.haveKey);

      expect(
        queries.names,
        containsAll(['Frischkäse (Doppelrahmstufe)', 'Frischkäse']),
      );
      expect(textRead('Für 100 g Frischkäse (Doppelrahmstufe)'), findsOne);
    });
  });

  group('a line in spoons takes a standard spoon', () {
    testWidgets('"Hab ich" and a tap on the one jar in grams takes it', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('a', '2 EL Honig'), textLine('b', 'Milch')]),
        items: [stockItem('jar', 250).copyWith(name: 'Honig')],
      );

      await tap(tester, KochmodusCardAnswers.haveKey);
      // Not by itself: the window waits for the cook.
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsNothing);
      await tap(tester, pickRowKey('jar'));
      // K18: the jar is kept by weight on a line in spoons, so the sheet asks
      // how much; the answer leaves the weight to the cooking.
      expect(find.byType(KochmodusTakeSheet), findsOneWidget);
      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.later),
      );

      expect(find.byKey(pickWindowKey), findsNothing);
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      expect(await takesOf(tester, 'a'), {'jar': 30});
    });

    testWidgets('"Ändern" of a new food shows the need by weight', (
      tester,
    ) async {
      await open(
        tester,
        _run([
          textLine('a', '5 EL Olivenöl', conversion: _tenMl),
          textLine('b', 'Milch'),
        ]),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await pickByEstimate(tester, harness);
      // Changed 2026-12-25 (P19): no "Wie viel nimmst du?" after the one-tap.
      expect(find.byType(KochmodusTakeSheet), findsNothing);

      await tap(tester, KochmodusEnteredCard.changeKey);

      expect(find.byType(InventoryStockAmountPage), findsOneWidget);
      expect(find.byKey(StockAmountNeedLine.lineKey), findsOneWidget);
    });
  });
}
