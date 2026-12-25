import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_portion_line.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'p13_pick_harness.dart' show PickSeams, pickOwn, pickSearchOverrides;
import 'recipe_step_acceptance_harness.dart';

// K52: a swapped line carries its new name everywhere while cooking. The
// run is stored swapped (`withSwap`), as "Austauschen" of package 1 leaves
// it: "800 g Spitzkohl" for "Chinakohl", the pick as the item it takes.
enum _How { say, type }

const _steps = [
  'Spitzkohl in Streifen schneiden.',
  'Spitzkohl und Zwiebel dazu.',
];
const _swapped = {'line-0': 'Chinakohl'};

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    // The window "Welches nimmst du?" needs the fakes of the search. The
    // estimate of "Nicht wiegen" fails here (P43), so such a line stays as
    // stored before the estimate: left out and marked.
    harness = await KochmodusCookingHarness.open()
      ..extraOverrides = pickSearchOverrides(
        const PickSeams(estimateFails: true),
      );
  });

  final stock = <InventoryItem>[
    stockItem('kohl', 5000).copyWith(name: 'Chinakohl'),
    stockItem(
      'onion',
      6000,
      unit: InventoryAmountUnit.piece,
      scale: 1000,
      servingQuantity: 80,
      servingQuantityUnit: 'g',
    ).copyWith(name: 'Zwiebel'),
  ];

  Future<void> open(
    WidgetTester tester, {
    List<String> lines = const ['800 g Spitzkohl', '1 Zwiebel'],
    List<String> foods = const ['Spitzkohl', 'Zwiebel'],
    List<LineSettlement>? settlements,
    List<StepLines>? stepLines,
    Map<String, String> swaps = _swapped,
    Map<int, CookRunLine Function(CookRunLine)> edits = const {},
    List<InventoryItem>? items,
    bool mise = false,
    CookRunStep? at,
    List<CookMealDraft> meals = const [],
  }) => openLines(
    tester,
    harness,
    lines: lines,
    foods: foods,
    settlements:
        settlements ??
        [
          assigned({'kohl': 800}),
          assigned({'onion': 1000}),
        ],
    stock: items ?? stock,
    steps: _steps,
    stepLines:
        stepLines ??
        const [
          [(0, 'Spitzkohl')],
          [(0, 'Spitzkohl'), (1, 'Zwiebel')],
        ],
    swaps: swaps,
    edits: edits,
    mise: mise,
    at: at,
    meals: meals,
  );

  Finder tile(int i) => find.byKey(tileKey('line-$i'));
  Finder row(int i) => find.byKey(ValueKey<String>('line-$i'));
  final sheet = find.byType(BottomSheet);
  Finder inSheet(Finder finder) => find.descendant(of: sheet, matching: finder);

  // What [scope] reads, without "statt [amount] Spitzkohl".
  String withoutOld(WidgetTester tester, Finder scope) =>
      joined(tester, scope).replaceAll(RegExp(r'statt (\d+ g )?Spitzkohl'), '');

  // Every text of the page: plain texts and spans.
  String pageText(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(find.byType(Text)))
      plain(text.data ?? text.textSpan?.toPlainText() ?? ''),
  ].join(' | ');

  Future<void> tell(WidgetTester tester, _How how, String text) async {
    if (how == _How.say) {
      await tapText(tester, harness, 'Sprechen');
      harness.voice.say(text);
      await harness.idle(tester);
    } else {
      await tapText(tester, harness, 'Schreiben');
      await tester.enterText(find.byKey(KochmodusTypeSheet.fieldKey), text);
      // The button is on from the frame after the typing (K75).
      await tester.pump();
      await tester.tap(find.byKey(KochmodusTypeSheet.addKey));
      await harness.idle(tester);
    }
  }

  Future<CookRunLine> line(WidgetTester tester, String id) async =>
      (await stored(tester, harness)).lineOf(id)!;

  group('K52: where the line is named', () {
    testWidgets('K52: its tile on "Mise en place" says "800 g Chinakohl" and '
        '"statt Spitzkohl"', (tester) async {
      await open(tester, mise: true);

      expect(
        find.descendant(of: tile(0), matching: textExactly('800 g Chinakohl')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tile(0), matching: textExactly('statt Spitzkohl')),
        findsOneWidget,
      );
      expect(withoutOld(tester, tile(0)), isNot(contains('Spitzkohl')));
    });

    for (final at in [0, 1]) {
      testWidgets('K52: its tile at step ${at + 1} says "800 g Chinakohl" and '
          '"statt Spitzkohl"', (tester) async {
        await open(tester);
        if (at == 1) await tapText(tester, harness, 'Nächster Schritt');

        expect(
          find.descendant(
            of: tile(0),
            matching: textExactly('800 g Chinakohl'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: tile(0),
            matching: textExactly('statt Spitzkohl'),
          ),
          findsOneWidget,
        );
        expect(withoutOld(tester, tile(0)), isNot(contains('Spitzkohl')));
      });
    }

    testWidgets('K52: the sentence of step 1 stays as the recipe wrote it', (
      tester,
    ) async {
      await open(tester);

      expect(sentence(_steps[0]), findsOneWidget);
    });

    testWidgets('K52: its row in "Zutaten" says "Chinakohl" and "statt '
        'Spitzkohl · Schritt 1, 2"', (tester) async {
      await open(tester);
      await tapText(tester, harness, 'Zutaten');

      expect(
        find.descendant(
          of: row(0),
          matching: textExactly('statt Spitzkohl · Schritt 1, 2'),
        ),
        findsOneWidget,
      );
      expect(joined(tester, row(0)), contains('Chinakohl'));
      expect(withoutOld(tester, row(0)), isNot(contains('Spitzkohl')));
    });

    testWidgets('K52: the title of "Wiegen" says "800 g Chinakohl"', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(tile(0));
      await harness.idle(tester);

      expect(sheet, findsOneWidget);
      expect(inSheet(find.textContaining('800 g Chinakohl')), findsWidgets);
      expect(withoutOld(tester, sheet), isNot(contains('Spitzkohl')));
    });

    testWidgets('K52: on "Portionen" its row and every reason name '
        '"Chinakohl"', (tester) async {
      await open(
        tester,
        at: CookRunStep.portion,
        // Weighed, but taking nothing: the page names the line as the
        // reason why the end waits.
        settlements: [
          assigned({'kohl': 0}),
          assigned({'onion': 1000}),
        ],
        edits: {0: (line) => line.copyWith(weighed: () => 5)},
        meals: const [
          CookMealDraft(
            potId: 'pan',
            name: 'Eintopf',
            count: 2,
            inPieces: false,
            grossWeight: 1077 + 400,
          ),
        ],
      );

      final text = pageText(tester);
      expect(text, contains('Chinakohl'));
      expect(text, isNot(contains('Spitzkohl')));
    });

    testWidgets('K52: after "Weglassen" the page says "Chinakohl" only', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(tile(0));
      await harness.idle(tester);
      await tester.tap(inSheet(find.text('Weglassen')));
      await harness.idle(tester);

      await tapText(tester, harness, 'Zutaten');
      expect(withoutOld(tester, row(0)), isNot(contains('Spitzkohl')));
      expect(joined(tester, row(0)), contains('Chinakohl'));
      expect(joined(tester, row(0)), contains('weggelassen'));
    });

    testWidgets('K52: "Entfernen" on "Portionen" says "Chinakohl entfernt" '
        'and "Rückgängig" brings the line back swapped', (tester) async {
      await open(
        tester,
        at: CookRunStep.portion,
        meals: const [
          CookMealDraft(
            potId: 'pan',
            name: 'Eintopf',
            count: 2,
            inPieces: false,
            grossWeight: 1077 + 400,
          ),
        ],
      );
      await tester.ensureVisible(
        find.byKey(KochmodusPortionLine.removeKey('line-0')),
      );
      await harness.idle(tester);
      await tester.tap(find.byKey(KochmodusPortionLine.removeKey('line-0')));
      await harness.idle(tester);

      final snack = find.byKey(KochmodusActionFlow.lineRemovedKey);
      expect(snack, findsOneWidget);
      final message = joined(tester, snack);
      expect(message, contains('Chinakohl'));
      expect(message, isNot(contains('Spitzkohl')));

      await tapText(tester, harness, 'Rückgängig');

      final run = await stored(tester, harness);
      expect(run.lineOf('line-0'), isNotNull);
      expect(run.swapOf('line-0'), 'Chinakohl');
    });

    testWidgets('K52: the recipe stays "800 g Spitzkohl" after "In den '
        'Vorrat legen"', (tester) async {
      await open(
        tester,
        at: CookRunStep.portion,
        meals: const [
          CookMealDraft(
            potId: 'pan',
            name: 'Eintopf',
            count: 2,
            inPieces: false,
            grossWeight: 1077 + 400,
          ),
        ],
      );
      await tester.ensureVisible(find.text('In den Vorrat legen'));
      await harness.idle(tester);
      await tester.tap(find.text('In den Vorrat legen'));
      await harness.idle(tester);

      expect(harness.cook.templates.templates.single.recipeIngredients, [
        '800 g Spitzkohl',
        '1 Zwiebel',
      ]);
    });
  });

  group('K52: which state a tile shows', () {
    testWidgets('K52: with an estimated weight the "≈" stays on the weight '
        'line and the state is "statt Spitzkohl"', (tester) async {
      await open(
        tester,
        lines: const ['1 Spitzkohl', '1 Zwiebel'],
        settlements: [
          assigned({'kohlstueck': 1000}),
          assigned({'onion': 1000}),
        ],
        items: [
          ...stock,
          stockItem(
            'kohlstueck',
            6000,
            unit: InventoryAmountUnit.piece,
            scale: 1000,
            servingQuantity: 800,
            servingQuantityUnit: 'g',
          ).copyWith(name: 'Chinakohl'),
        ],
      );

      final text = joined(tester, tile(0));
      expect(text, contains('≈'));
      expect(text, contains('statt Spitzkohl'));
      expect(withoutOld(tester, tile(0)), isNot(contains('Spitzkohl')));
    });

    testWidgets('K52: set to 600 g: "600 g Chinakohl", state "statt 800 g '
        'Spitzkohl"', (tester) async {
      await open(
        tester,
        settlements: [
          assigned({'kohl': 600}),
          assigned({'onion': 1000}),
        ],
        edits: {
          0: (line) =>
              line.copyWith(amount: () => 600, amountPortions: () => 4),
        },
      );

      expect(
        find.descendant(of: tile(0), matching: textExactly('600 g Chinakohl')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: tile(0),
          matching: textExactly('statt 800 g Spitzkohl'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('K52: "2 EL Mayonnaise" swapped for "Remoulade", then "3 EL '
        'Remoulade" said: "3 EL Remoulade", "statt 2 EL Mayonnaise"', (
      tester,
    ) async {
      await open(
        tester,
        lines: const ['2 EL Mayonnaise', '1 Zwiebel'],
        foods: const ['Mayonnaise', 'Zwiebel'],
        swaps: const {'line-0': 'Remoulade'},
        stepLines: const [
          [(0, 'Mayonnaise')],
          [(0, 'Mayonnaise'), (1, 'Zwiebel')],
        ],
        settlements: [
          assigned({'remoulade': 30}),
          assigned({'onion': 1000}),
        ],
        items: [
          ...stock,
          stockItem('remoulade', 400).copyWith(name: 'Remoulade'),
        ],
      );

      await tell(tester, _How.say, '3 EL Remoulade');

      expect(
        find.descendant(of: tile(0), matching: textExactly('3 EL Remoulade')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: tile(0),
          matching: textExactly('statt 2 EL Mayonnaise'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('K52: a swapped line that is "weggelassen" says only '
        '"weggelassen"', (tester) async {
      await open(
        tester,
        settlements: [
          const LineIgnored(),
          assigned({'onion': 1000}),
        ],
      );

      final text = joined(tester, tile(0));
      expect(text, contains('weggelassen'));
      expect(text, isNot(contains('statt')));
    });

    testWidgets('K52: a swapped line that says "nicht gewogen" says only '
        'that', (tester) async {
      await open(
        tester,
        settlements: [
          const LineIgnored(),
          assigned({'onion': 1000}),
        ],
      );
      await tester.tap(tile(0));
      await harness.idle(tester);
      await tester.tap(inSheet(find.text('Nicht wiegen')));
      await harness.idle(tester);

      final text = joined(tester, tile(0));
      expect(text, contains('nicht gewogen'));
      expect(text, isNot(contains('statt')));
    });

    testWidgets('K52: swapped in free cooking (P26) there is no "statt …"', (
      tester,
    ) async {
      harness.utensils.utensils = [];
      await harness.stock(tester, stock);
      final run = freeRun(
        [
          textLine(
            'line-0',
            '800 g Spitzkohl',
            settlement: assigned({'kohl': 800}),
          ),
        ],
        pots: CookPotsChosen(pots: const [pan], inCans: false),
      ).withSwap('line-0', 'Chinakohl').copyWith(step: CookRunStep.cook);
      await harness.store(tester, run);
      await harness.pumpRun(tester, run.id, locale: const Locale('de'));

      final text = pageText(tester);
      expect(text, contains('Chinakohl'));
      expect(text, isNot(contains('statt')));
      expect(text, isNot(contains('Spitzkohl')));
    });
  });

  for (final how in _How.values) {
    final by = how == _How.say ? 'say' : 'type';

    group('K52 ($by)', () {
      testWidgets('K52: "750 g Chinakohl" means the swapped line', (
        tester,
      ) async {
        await open(tester);

        await tell(tester, how, '750 g Chinakohl');

        expect((await line(tester, 'line-0')).weighed, 750);
        expect((await stored(tester, harness)).lines, hasLength(2));
      });

      testWidgets('K52: "750 g Spitzkohl" means the swapped line too', (
        tester,
      ) async {
        await open(tester);

        await tell(tester, how, '750 g Spitzkohl');

        expect((await line(tester, 'line-0')).weighed, 750);
        expect((await stored(tester, harness)).lines, hasLength(2));
      });

      testWidgets('K52: with another line "200 g Spitzkohl", "750 g '
          'Spitzkohl" means that line, not the swapped one', (tester) async {
        await open(
          tester,
          lines: const ['800 g Spitzkohl', '1 Zwiebel', '200 g Spitzkohl'],
          foods: const ['Spitzkohl', 'Zwiebel', 'Spitzkohl'],
          settlements: [
            assigned({'kohl': 800}),
            assigned({'onion': 1000}),
            assigned({'kohl2': 200}),
          ],
          items: [
            ...stock,
            stockItem('kohl2', 5000).copyWith(name: 'Spitzkohl'),
          ],
        );

        await tell(tester, how, '750 g Spitzkohl');

        expect((await line(tester, 'line-2')).weighed, 750);
        expect((await line(tester, 'line-0')).weighed, isNull);
      });

      testWidgets('K52 (guard): with another line "Chinakohl", "750 g '
          'Chinakohl" asks nothing', (tester) async {
        await open(
          tester,
          lines: const ['800 g Spitzkohl', '1 Zwiebel', 'Chinakohl'],
          foods: const ['Spitzkohl', 'Zwiebel', 'Chinakohl'],
          settlements: [
            assigned({'kohl': 800}),
            assigned({'onion': 1000}),
            const LineIgnored(),
          ],
        );

        await tell(tester, how, '750 g Chinakohl');

        expect(find.byKey(pickWindowKey), findsNothing);
      });

      testWidgets('K52: "nein" after a said amount takes the line back to '
          'before it, still "Chinakohl"', (tester) async {
        await open(tester);
        await tell(tester, how, '750 g Chinakohl');
        expect((await line(tester, 'line-0')).weighed, 750);

        await tell(tester, how, 'nein');

        final run = await stored(tester, harness);
        expect(run.lineOf('line-0')!.weighed, isNull);
        expect(run.swapOf('line-0'), 'Chinakohl');
      });
    });
  }

  testWidgets('K52: "Doch dazugeben" brings the line back swapped, as '
      '"800 g Chinakohl" with "statt Spitzkohl"', (tester) async {
    await open(tester);
    await tester.tap(tile(0));
    await harness.idle(tester);
    await tester.tap(inSheet(find.text('Weglassen')));
    await harness.idle(tester);
    await tester.tap(tile(0));
    await harness.idle(tester);

    await tester.tap(inSheet(find.text('Doch dazugeben')));
    await harness.idle(tester);

    expect((await stored(tester, harness)).swapOf('line-0'), 'Chinakohl');
    expect(
      find.descendant(of: tile(0), matching: textExactly('800 g Chinakohl')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile(0), matching: textExactly('statt Spitzkohl')),
      findsOneWidget,
    );
  });

  testWidgets('K52: "Hab ich" with the pick "Chinakohl", without '
      '"Austauschen", keeps the name "Spitzkohl" and shows no "statt"', (
    tester,
  ) async {
    final recipe = assignedRecipe(
      ingredients: const ['800 g Spitzkohl'],
      steps: _steps,
      stepLines: const [
        [(0, 'Spitzkohl')],
        [(0, 'Spitzkohl')],
      ],
      lineWeights: const {},
    );
    addRecipe(harness, recipe);
    await harness.stock(tester, stock);
    await harness.store(
      tester,
      buildCookRun(
        steps: recipe.recipeInstructions,
        pots: CookPotsChosen(pots: const [pan], inCans: false),
        lines: [textLine('line-0', '800 g Spitzkohl')],
      ).useGuide(on: true),
    );
    await harness.pumpAssign(tester, 't1', locale: const Locale('de'));
    expect(find.byType(KochmodusAssignPage), findsOneWidget);

    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await harness.idle(tester);
    await tester.tap(pickOwn('kohl'));
    await harness.idle(tester);
    final recipeAnswer = find.byKey(
      KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe),
    );
    if (recipeAnswer.evaluate().isNotEmpty) {
      await tester.tap(recipeAnswer);
      await harness.idle(tester);
    }

    expect((await stored(tester, harness)).swapOf('line-0'), isNull);
    final text = pageText(tester);
    expect(text, contains('Spitzkohl'));
    expect(text, isNot(contains('statt')));
  });
}
