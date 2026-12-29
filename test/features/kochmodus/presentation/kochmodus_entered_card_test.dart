import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_amount_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../acceptance/p13_pick_fixtures.dart' show BrandHit, PickSeams;
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import 'kochmodus_cooking_harness.dart';
import 'kochmodus_held_support.dart';
import 'kochmodus_page_harness.dart';
import 'kochmodus_pick_support.dart';

const _nbsp = '\u00A0';

CookRun _run(List<CookRunLine> lines) => buildCookRun(
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const [],
  lines: lines,
);

// "≈ 3 g", not the "≈ 4 kcal" of the line's row (ZR3).
final _guessedTake = RegExp(r'≈\s*[\d.,]+\s*g');

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(
    WidgetTester tester,
    CookRun run, {
    List<InventoryItem> items = const [],
    CookRun? other,
    Locale locale = const Locale('en'),
    PickSeams seams = const PickSeams(),
  }) async {
    usePickSeams(harness, seams);
    await harness.stock(tester, items);
    if (other != null) await harness.store(tester, other);
    await harness.store(tester, run);
    await openPage(
      tester,
      harness,
      const KochmodusAssignPage(recipeId: 't1'),
      locale: locale,
      routes: [
        GoRoute(
          path: AppRoutes.homeCookRun,
          builder: (context, state) =>
              KochmodusPage.run(runId: state.pathParameters['runId']!),
        ),
      ],
    );
  }

  Future<void> tap(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(key));
    await harness.idle(tester);
  }

  testWidgets('is shown for a line without a need', (tester) async {
    await open(
      tester,
      _run([textLine('a', 'Milch'), textLine('b', '300 g Mehl')]),
      items: [namedStock('milk', 'Milch', 800)],
    );

    await tap(tester, KochmodusCardAnswers.haveKey);
    await tap(tester, pickRowKey('milk'));
    // K18: a food kept by weight on a line without an amount asks how much.
    await tap(tester, KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.later));

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
  });

  // A food the window finds: a brand hit of the search, a new pack of the
  // Vorrat once it is taken (P17, "as the recipe search does with a product").
  Future<void> findPack(
    WidgetTester tester,
    String text,
    BrandHit hit, {
    CookRunLine? line,
    String word = 'Pack',
  }) async {
    await open(
      tester,
      _run([line ?? textLine('a', text), textLine('b', 'Milch')]),
      locale: const Locale('de'),
      seams: PickSeams(brandHits: [hit]),
    );
    await tap(tester, KochmodusCardAnswers.haveKey);
    await pickBrandHit(tester, harness, word, hit.id);
  }

  Finder inCard(Finder of) => find.descendant(
    of: find.byKey(KochmodusEnteredCard.cardKey),
    matching: of,
  );

  group('a pack from the search or a scan', () {
    Future<void> find400(WidgetTester tester, int pack, String text) =>
        findPack(
          tester,
          text,
          BrandHit('found', 'Hähnchen', size: '$pack g'),
          word: 'Hähnchen',
        );

    testWidgets('400 g in the recipe and a 500 g pack ask how much', (
      tester,
    ) async {
      await find400(tester, 500, '400 g Hähnchen');
      final l10n = harness.l10n(tester);

      expect(find.byType(KochmodusTakeSheet), findsOneWidget);
      for (final answer in [
        KochmodusTakeAnswer.recipe,
        KochmodusTakeAnswer.all,
        KochmodusTakeAnswer.other,
      ]) {
        expect(
          find.byKey(KochmodusTakeSheet.answerKey(answer)),
          findsOneWidget,
        );
      }
      expect(
        find.text(l10n.kochmodusTakeAskRecipe('400${_nbsp}g')),
        findsOneWidget,
      );
      // Nothing is stored before the answer.
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsNothing);
    });

    testWidgets('"Alles" takes the whole pack as the line\'s amount', (
      tester,
    ) async {
      await find400(tester, 500, '400 g Hähnchen');

      await tap(tester, KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.all));

      final run = await harness.storedRun(tester, 'recipe-t1');
      final line = run.lines.singleWhere((line) => line.id == 'a');
      expect(line.amount, 500);
      expect((line.settlement as LineAssigned).takes.single.amount, 500);
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    });

    testWidgets('K18: a pack in grams on "1 Zwiebel" asks by weight and '
        '"Alles" weighs the line at the pack', (tester) async {
      await find400(tester, 500, '1 Zwiebel');

      expect(find.byType(KochmodusTakeSheet), findsOneWidget);
      expect(
        find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe)),
        findsNothing,
      );
      await tap(tester, KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.all));

      final run = await harness.storedRun(tester, 'recipe-t1');
      final line = run.lines.singleWhere((line) => line.id == 'a');
      expect(line.weighed, 500);
      expect((line.settlement as LineAssigned).takes.single.amount, 500);
    });

    testWidgets('200 g in the recipe and a 1 kg pack ask nothing', (
      tester,
    ) async {
      await find400(tester, 1000, '200 g Hähnchen');

      expect(find.byType(KochmodusTakeSheet), findsNothing);
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      final run = await harness.storedRun(tester, 'recipe-t1');
      final line = run.lines.singleWhere((line) => line.id == 'a');
      expect(line.amount, isNull);
      expect((line.settlement as LineAssigned).takes.single.amount, 200);
    });

    testWidgets('after a full pack it names the food, the pack and what '
        'stays', (tester) async {
      await findPack(
        tester,
        '500 g Hack',
        const BrandHit('found', 'Hack frisch'),
        word: 'Hack',
      );
      // 500 g of a 1 kg pack: the cook is asked how much he takes first.
      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe),
      );
      final l10n = harness.l10n(tester);

      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      expect(inCard(find.text('Hack frisch')), findsOneWidget);
      // Always in the food's unit: a full pack reads "1.000 g", not "1 kg".
      expect(
        find.text(
          l10n.kochmodusEnteredPack(
            '1.000${_nbsp}g',
            '500${_nbsp}g',
            '500${_nbsp}g',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('"Ändern" of a new food opens the amount page', (tester) async {
      await findPack(
        tester,
        '500 g Hack',
        const BrandHit('found', 'Hack frisch'),
        word: 'Hack',
      );
      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe),
      );

      await tap(tester, KochmodusEnteredCard.changeKey);

      expect(find.byType(InventoryStockAmountPage), findsOneWidget);
    });
  });

  group('an estimated food of "Mit KI schätzen"', () {
    testWidgets('says the values are estimated and what the line takes', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('a', '500 g Hack'), textLine('b', 'Milch')]),
        locale: const Locale('de'),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await pickByEstimate(tester, harness);
      final l10n = harness.l10n(tester);

      expect(
        find.text(l10n.kochmodusEnteredEstimated('500${_nbsp}g')),
        findsOneWidget,
      );
    });

    testWidgets('an estimated lemon taken by half says "0,5 Stk."', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('a', '1/2 Zitrone'), textLine('b', 'Milch')]),
        locale: const Locale('de'),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await pickByEstimate(tester, harness);
      // Changed 2026-12-25 (P19): the whole estimated food at once, the cook
      // is not asked how much.
      expect(find.byType(KochmodusTakeSheet), findsNothing);
      final l10n = harness.l10n(tester);

      expect(
        find.text(l10n.kochmodusEnteredEstimated('0,5${_nbsp}Stk.')),
        findsOneWidget,
      );
      expect(l10n.localeName, 'de');
    });
  });

  group("in German, amounts in the food's unit", () {
    testWidgets('a pack of 1000 ml taken whole says "1.000 ml"', (
      tester,
    ) async {
      await findPack(
        tester,
        '1 l Milch',
        const BrandHit('milk', 'Milch frisch', size: '1 l', ml: true),
        word: 'Milch',
      );
      final l10n = harness.l10n(tester);

      expect(
        find.text(l10n.kochmodusEnteredPackAll('1.000${_nbsp}ml')),
        findsOneWidget,
      );
      expect(l10n.localeName, 'de');
    });

    testWidgets('a count in pieces of a new pack kept in pieces has no "≈"', (
      tester,
    ) async {
      await findPack(
        tester,
        '3 Eier',
        const BrandHit('eggs', 'Eier', size: '30 Stk.'),
        word: 'Eier',
      );

      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      expect(find.textContaining('≈'), findsNothing);
      expect(find.textContaining('3'), findsWidgets);
    });

    testWidgets('keeps amounts of a plain need on one line', (tester) async {
      await findPack(
        tester,
        '300 g Mehl',
        const BrandHit('flour', 'Mehl'),
        word: 'Mehl',
      );
      final l10n = harness.l10n(tester);

      expect(
        find.text(
          l10n.kochmodusEnteredPack(
            '1.000${_nbsp}g',
            '300${_nbsp}g',
            '700${_nbsp}g',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a rough line that waits for no weight says "≈" and keeps '
        'amount and unit together', (tester) async {
      await findPack(
        tester,
        'Prise Salz',
        const BrandHit('salt', 'Salz'),
        line: textLine(
          'a',
          'Prise Salz',
          roughWeight: const CookRoughWeight(
            amount: 1,
            unit: TemplateIngredientUnit.gram,
          ),
        ),
        word: 'Salz',
      );
      final l10n = harness.l10n(tester);

      expect(
        find.text(
          l10n.kochmodusEnteredPack(
            '1.000${_nbsp}g',
            '≈$_nbsp'
                '1${_nbsp}g',
            '999${_nbsp}g',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a rough need that waits for a weight says the pack and the '
        'weighing, not a guessed take', (tester) async {
      await findPack(
        tester,
        'etwas Zucker',
        const BrandHit('sugar', 'Zucker'),
        line: textLine(
          'a',
          'etwas Zucker',
          roughWeight: const CookRoughWeight(
            amount: 3,
            unit: TemplateIngredientUnit.gram,
          ),
        ),
        word: 'Zucker',
      );
      final l10n = harness.l10n(tester);

      expect(
        find.text(l10n.kochmodusEnteredPackWeigh('1.000${_nbsp}g')),
        findsOneWidget,
      );
      // The guess is no fact: no take is named.
      expect(find.textContaining(_guessedTake), findsNothing);
    });

    testWidgets('a spoon on a pack in g says the pack and the weighing, not a '
        'guessed take', (tester) async {
      await findPack(
        tester,
        '1 EL Honig',
        const BrandHit('honey', 'Honig'),
        word: 'Honig',
      );
      // K18: the pack is kept by weight, so the sheet asks how much first.
      expect(find.byType(KochmodusTakeSheet), findsOneWidget);
      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.later),
      );
      final l10n = harness.l10n(tester);

      expect(
        find.text(l10n.kochmodusEnteredPackWeigh('1.000${_nbsp}g')),
        findsOneWidget,
      );
      expect(find.textContaining(_guessedTake), findsNothing);
    });
  });

  testWidgets('a new food in pieces without a weight on a line in grams '
      'asks how heavy a pack is, and no card says the amount is missing', (
    tester,
  ) async {
    await findPack(
      tester,
      '500 g Reis',
      const BrandHit('eggs', 'Reis', size: '6 Stk.'),
      word: 'Reis',
    );

    expect(find.byType(InventoryStockAmountPage), findsOneWidget);
    expect(find.text('Wie schwer ist eine Packung?'), findsOneWidget);
    expect(find.byKey(KochmodusEnteredCard.cardKey), findsNothing);
    expect(
      find.text(harness.l10n(tester).kochmodusEnteredNothing),
      findsNothing,
    );
  });

  group('a Vorrat food that another cooking holds all of', () {
    final home = namedStock('home', 'Reis', 800);

    testWidgets('is picked, but the card is hidden: the line takes nothing '
        'of it', (tester) async {
      await open(
        tester,
        _run([textLine('a', '500 g Reis'), textLine('b', 'Milch')]),
        items: [home],
        other: otherRun({'home': 800}),
      );

      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('home'));

      expect(find.byKey(KochmodusEnteredCard.cardKey), findsNothing);
    });

    testWidgets('never says it is weighed while cooking', (tester) async {
      // "1 Zwiebel" would wait for a weight on a food kept in g, but another
      // cooking holds all of this one.
      await open(
        tester,
        _run([textLine('a', '1 Zwiebel'), textLine('b', 'Milch')]),
        items: [namedStock('home', 'Zwiebel', 800)],
        other: otherRun({'home': 800}),
      );

      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('home'));

      expect(find.textContaining('weigh it while cooking'), findsNothing);
      expect(find.textContaining('0${_nbsp}g'), findsNothing);
    });
  });

  group('K18: a weighed line from the Vorrat on "1 Zwiebel"', () {
    Future<void> openOnion(WidgetTester tester) async {
      await open(
        tester,
        _run([textLine('a', '1 Zwiebel'), textLine('b', 'Milch')]),
        items: [namedStock('onion', 'Zwiebel', 420)],
        locale: const Locale('de'),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('onion'));
    }

    testWidgets('"Andere Menge" with 80 g says "Wir nehmen 80 g von 420 g"', (
      tester,
    ) async {
      await openOnion(tester);
      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.other),
      );
      for (final digit in [8, 0]) {
        await tester.tap(find.byKey(KochmodusWeighSheet.digitKey(digit)));
        await tester.pump();
      }
      await tap(tester, KochmodusWeighSheet.confirmKey);

      expect(
        find.text('Aus dem Vorrat. Wir nehmen 80${_nbsp}g von 420${_nbsp}g.'),
        findsOneWidget,
      );
    });

    testWidgets('"Alles" says "Wir nehmen 420 g von 420 g"', (tester) async {
      await openOnion(tester);
      await tap(tester, KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.all));

      expect(
        find.text('Aus dem Vorrat. Wir nehmen 420${_nbsp}g von 420${_nbsp}g.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('for a food from the Vorrat is never empty', (tester) async {
    // The food has enough: the cook picks it, nothing more is asked.
    final home = namedStock('home', 'Reis', 800);
    await open(
      tester,
      _run([textLine('a', '300 g Reis'), textLine('b', 'Milch')]),
      items: [home],
    );

    await tap(tester, KochmodusCardAnswers.haveKey);
    await tap(tester, pickRowKey('home'));
    final l10n = harness.l10n(tester);

    expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    expect(
      find.text(
        l10n.kochmodusEnteredFromStockTake('300${_nbsp}g', '800${_nbsp}g'),
      ),
      findsOneWidget,
    );
  });
}
