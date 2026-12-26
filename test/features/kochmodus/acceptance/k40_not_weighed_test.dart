import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cook_row.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'p13_pick_harness.dart' show PickSeams, pickOwn, pickSearchOverrides;
import 'recipe_step_acceptance_harness.dart';

// K40, K41 (Nicht wiegen), K37 and K42 (Doch dazugeben): the lines are
// "2 TL Paprikapulver" (a Vorrat item, a guess for its weight), "1 Zwiebel"
// (≈ 80 g) and "Salz" (left out by its text at the start).
const _lines = ['2 TL Paprikapulver', '1 Zwiebel', 'Salz'];
const _foods = ['Paprikapulver', 'Zwiebel', 'Salz'];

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

  Future<void> open(
    WidgetTester tester, {
    bool mise = false,
    bool withGuide = true,
    Set<String> notWeighed = const {},
    List<LineSettlement>? settlements,
    List<CookMealDraft> meals = const [],
  }) => openLines(
    tester,
    harness,
    lines: _lines,
    foods: _foods,
    settlements:
        settlements ??
        [
          assigned({'paprika': 5}),
          assigned({'onion': 1000}),
          const LineIgnored(),
        ],
    stock: [
      stockItem('paprika', 100).copyWith(name: 'Paprikapulver'),
      stockItem(
        'onion',
        6000,
        unit: InventoryAmountUnit.piece,
        scale: 1000,
        servingQuantity: 80,
        servingQuantityUnit: 'g',
      ).copyWith(name: 'Zwiebel'),
      stockItem('salt', 500).copyWith(name: 'Salz'),
      stockItem('onion2', 800).copyWith(name: 'Rote Zwiebeln'),
    ],
    mise: mise,
    withGuide: withGuide,
    notWeighed: notWeighed,
    meals: meals,
  );

  final sheet = find.byType(BottomSheet);
  Finder inSheet(Finder finder) => find.descendant(of: sheet, matching: finder);
  Finder tile(int i) => find.byKey(tileKey('line-$i'));

  Future<void> tapInSheet(WidgetTester tester, String text) async {
    // These three stand behind "Optionen" (K80, K81), not under the keypad.
    if (const ['Nicht wiegen', 'Weglassen', 'Doch dazugeben'].contains(text)) {
      await tapLineEntry(tester, harness, text);
      return;
    }
    expect(inSheet(find.text(text)), findsOneWidget, reason: '"$text"');
    await tester.tap(inSheet(find.text(text)));
    await harness.idle(tester);
  }

  Future<void> expectNotWeighed(WidgetTester tester) async {
    expect((await stored(tester, harness)).isNotWeighed('line-0'), isTrue);
  }

  void expectNotCountedTile(WidgetTester tester) {
    final text = joined(tester, tile(0));
    expect(text, contains('Paprikapulver'));
    expect(text, contains('nicht gewogen'));
    expect(text, isNot(contains('wiegen')));
    // K40, P28 (2026-12-26, "abziehen"): the kept pick takes the line's need,
    // 2 TL at 5 g to the spoon.
    // K88: one line with the dot, or "nicht gewogen" over "≈ 10 g".
    expect(
      RegExp(r'nicht gewogen( ·)?\s≈ 10 g').hasMatch(text),
      isTrue,
      reason: text,
    );
  }

  group('K41: "Nicht wiegen" in the sheet', () {
    testWidgets('K41: at a step: "Nicht wiegen" closes the sheet and the tile '
        'says "nicht gewogen"', (tester) async {
      await open(tester);
      await tester.tap(tile(0));
      await harness.idle(tester);
      expectOptionsBehindButton();

      await tapInSheet(tester, 'Nicht wiegen');

      expect(sheet, findsNothing);
      expectNotCountedTile(tester);
      await expectNotWeighed(tester);
    });

    testWidgets('K80: on "Bereitlegen": "Nicht wiegen" in the menu of the '
        'line does the same, and the tile says "nicht gewogen" too (K78, '
        'P43)', (tester) async {
      await open(tester, mise: true);
      await openLineMenuOnMise(tester, harness, 'line-0');

      await tapLineEntry(tester, harness, 'Nicht wiegen');

      expect(sheet, findsNothing);
      final text = joined(tester, prepTile(0));
      expect(text, contains('Paprikapulver'));
      expect(text, contains('nicht gewogen'));
      expect(text, isNot(contains('wiegen')));
      await expectNotWeighed(tester);
    });

    testWidgets('K41: from "Zutaten": "Nicht wiegen" says "nicht gewogen · '
        '≈ 10 g · Schritt 1" and takes the button "Wiegen" away', (
      tester,
    ) async {
      await open(tester);
      await tapText(tester, harness, 'Zutaten');
      final row = find.byKey(const ValueKey<String>('line-0'));
      await tester.tap(find.descendant(of: row, matching: find.text('Wiegen')));
      await harness.idle(tester);

      await tapInSheet(tester, 'Nicht wiegen');

      expect(
        find.descendant(
          of: row,
          matching: textExactly('nicht gewogen · ≈ 10 g · Schritt 1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Wiegen')),
        findsNothing,
      );
      await expectNotWeighed(tester);
    });

    testWidgets(
      'K41: on the cooking list: "Nicht wiegen" says "nicht gewogen"',
      (tester) async {
        await open(tester, withGuide: false);
        await tester.tap(find.byKey(KochmodusCookRow.weighKey('line-0')));
        await harness.idle(tester);

        await tapInSheet(tester, 'Nicht wiegen');

        expect(sheet, findsNothing);
        expect(find.textContaining('nicht gewogen'), findsWidgets);
        expect(find.byKey(KochmodusCookRow.weighKey('line-0')), findsNothing);
        await expectNotWeighed(tester);
      },
    );

    testWidgets('K41: the sheet of a line set to "Nicht wiegen" asks "Wie '
        'viel hast du genommen?" and has no "Nicht wiegen"', (tester) async {
      await open(tester, notWeighed: {'line-0'});
      await tester.tap(tile(0));
      await harness.idle(tester);

      expect(
        inSheet(textExactly('Wie viel hast du genommen?')),
        findsOneWidget,
      );
      expectOptionsBehindButton();
      await openWeighOptions(tester, harness);
      expect(offers('Weglassen'), isTrue);
      expect(offers('Nicht wiegen'), isFalse);
    });

    testWidgets('K41: the sheet of "Salz", which does not count by itself, '
        'asks the same and has no "Nicht wiegen"', (tester) async {
      await open(tester);
      await tester.tap(tile(2));
      await harness.idle(tester);

      expect(
        inSheet(textExactly('Wie viel hast du genommen?')),
        findsOneWidget,
      );
      expectOptionsBehindButton();
      await openWeighOptions(tester, harness);
      expect(offers('Weglassen'), isTrue);
      expect(offers('Nicht wiegen'), isFalse);
    });

    testWidgets('K41: a weight typed on that sheet makes the line count again '
        'and the tile shows it', (tester) async {
      await open(tester);
      // "Nicht wiegen" through the sheet: the item is known afterwards.
      await tester.tap(tile(0));
      await harness.idle(tester);
      await tapInSheet(tester, 'Nicht wiegen');
      await tester.tap(tile(0));
      await harness.idle(tester);
      await tester.tap(inSheet(find.text('5')));
      await tester.pump();

      await tapInSheet(tester, '5 g übernehmen');

      final run = await stored(tester, harness);
      expect(run.isNotWeighed('line-0'), isFalse);
      expect(run.lineOf('line-0')!.weighed, 5);
      final text = joined(tester, tile(0));
      expect(text, contains('5'));
      expect(text, isNot(contains('nicht gewogen')));
    });

    testWidgets('K41: the recipe stays as it was after "Nicht wiegen"', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(tile(0));
      await harness.idle(tester);

      await tapInSheet(tester, 'Nicht wiegen');

      expect(harness.cook.templates.templates.single.recipeIngredients, _lines);
    });
  });

  group('K40: a line set to "Nicht wiegen"', () {
    testWidgets('K40: its row in "Zutaten" reads "nicht gewogen · Schritt 1" '
        'with no "Wiegen"', (tester) async {
      await open(tester, notWeighed: {'line-0'});
      await tapText(tester, harness, 'Zutaten');

      final row = find.byKey(const ValueKey<String>('line-0'));
      expect(
        find.descendant(
          of: row,
          matching: textExactly('nicht gewogen · Schritt 1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Wiegen')),
        findsNothing,
      );
    });

    testWidgets('K40: it is not listed as to weigh on Portionen', (
      tester,
    ) async {
      await open(tester, notWeighed: {'line-0'}, withGuide: false);

      expect(find.text('Noch zu wiegen'), findsNothing);
      expect(
        (await stored(tester, harness)).lineOf('line-0')!.settlement,
        isA<LineIgnored>(),
      );
    });

    testWidgets('K40: at the end, without an estimate (P43), nothing of it '
        'goes from the Vorrat and it counts nothing in the meal', (
      tester,
    ) async {
      harness.utensils.utensils = [];
      await openLines(
        tester,
        harness,
        lines: const ['2 TL Paprikapulver', '100 g Mehl'],
        foods: const ['Paprikapulver', 'Mehl'],
        settlements: [
          assigned({'paprika': 5}),
          assigned({'flour': 100}),
        ],
        stock: [
          stockItem(
            'paprika',
            100,
            nutrition: const GlobalFoodNutrition(
              qualityStatus: GlobalFoodNutritionQualityStatus.verified,
              per100Kcal: 1000,
              per100Protein: 1,
              per100Carbs: 1,
              per100Fat: 1,
            ),
          ).copyWith(name: 'Paprikapulver'),
          stockItem(
            'flour',
            1000,
            nutrition: const GlobalFoodNutrition(
              qualityStatus: GlobalFoodNutritionQualityStatus.verified,
              per100Kcal: 300,
              per100Protein: 1,
              per100Carbs: 1,
              per100Fat: 1,
            ),
          ).copyWith(name: 'Mehl'),
        ],
        notWeighed: {'line-0'},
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
      final cookId = (await stored(tester, harness)).cookingId;

      await tester.ensureVisible(find.text('In den Vorrat legen'));
      await harness.idle(tester);
      await tester.tap(find.text('In den Vorrat legen'));
      await harness.idle(tester);

      final paprika = await tester.runAsync(
        () => harness.cook.storedItem('paprika'),
      );
      expect(paprika!.currentAmount, 100, reason: 'nothing left the Vorrat');
      final flour = await tester.runAsync(
        () => harness.cook.storedItem('flour'),
      );
      expect(flour!.currentAmount, 900);
      final meal = (await tester.runAsync(
        () => harness.cook.storedMeal('$cookId-pan'),
      ))!;
      // 100 g flour at 300 kcal per 100 g: the paprika adds nothing.
      expect(meal.totalKcal, closeTo(300, 1));
    });
  });

  group('K37, K42: "Doch dazugeben" on a row', () {
    testWidgets('K42: the left-out row in "Zutaten" has "Doch dazugeben", '
        'which brings the line back at once', (tester) async {
      await open(tester);
      await tester.tap(tile(1));
      await harness.idle(tester);
      await tapInSheet(tester, 'Weglassen');
      await tapText(tester, harness, 'Zutaten');
      final row = find.byKey(const ValueKey<String>('line-1'));
      expect(
        find.descendant(of: row, matching: find.text('Doch dazugeben')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Wiegen')),
        findsNothing,
      );

      await tester.tap(
        find.descendant(of: row, matching: find.text('Doch dazugeben')),
      );
      await harness.idle(tester);

      final line = (await stored(tester, harness)).lineOf('line-1')!;
      expect(line.settlement, isA<LineAssigned>());
      expect((line.settlement as LineAssigned).takes.single.amount, 1000);
      expect(
        find.descendant(of: row, matching: find.text('Doch dazugeben')),
        findsNothing,
      );
    });

    testWidgets('K37: the left-out row on the cooking list has "Doch '
        'dazugeben" in the place of "Wiegen", which brings the line back', (
      tester,
    ) async {
      await open(tester, withGuide: false);
      await tester.tap(find.byKey(KochmodusCookRow.weighKey('line-1')));
      await harness.idle(tester);
      await tapInSheet(tester, 'Weglassen');
      expect(find.byKey(KochmodusCookRow.weighKey('line-1')), findsNothing);
      expect(find.text('Doch dazugeben'), findsOneWidget);

      await tapText(tester, harness, 'Doch dazugeben');

      final line = (await stored(tester, harness)).lineOf('line-1')!;
      expect(line.settlement, isA<LineAssigned>());
      expect(find.text('Doch dazugeben'), findsNothing);
    });

    testWidgets('K37: where the cooking does not know the item, "Doch '
        'dazugeben" asks and picks nothing itself', (tester) async {
      // "Zwiebel" is left out from the start, with no item remembered.
      await open(
        tester,
        withGuide: false,
        settlements: [
          assigned({'paprika': 5}),
          const LineIgnored(),
          const LineIgnored(),
        ],
      );
      expect(find.text('Doch dazugeben'), findsWidgets);

      await tester.tap(find.text('Doch dazugeben').first);
      await harness.idle(tester);

      expect(find.byKey(pickWindowKey), findsOneWidget);
      expect(
        (await stored(tester, harness)).lineOf('line-1')!.settlement,
        isA<LineIgnored>(),
        reason: 'the app picks no item itself',
      );
    });
  });

  group('K41: a weight typed on a line that does not count', () {
    Future<void> typeFive(WidgetTester tester, int line) async {
      await tester.tap(tile(line));
      await harness.idle(tester);
      await tester.tap(inSheet(find.text('5')));
      await tester.pump();
      await tapInSheet(tester, '5 g übernehmen');
    }

    testWidgets('K41: 5 g on "Salz", which has no item, asks "Welches nimmst '
        'du?"; with a pick the line counts with 5 g of it', (tester) async {
      await open(tester);

      await typeFive(tester, 2);
      expect(find.byKey(pickWindowKey), findsOneWidget);
      await tester.tap(pickOwn('salt'));
      await harness.idle(tester);

      final line = (await stored(tester, harness)).lineOf('line-2')!;
      expect(line.settlement, isA<LineAssigned>());
      final take = (line.settlement as LineAssigned).takes.single;
      expect(take.itemId, 'salt');
      expect(take.amount, 5);
      expect(line.weighed, 5);
      expect(joined(tester, tile(2)), isNot(contains('nicht gewogen')));
    });

    testWidgets('K41: closed without a pick, "Salz" stays "nicht gewogen"', (
      tester,
    ) async {
      await open(tester);

      await typeFive(tester, 2);
      expect(find.byKey(pickWindowKey), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await harness.idle(tester);

      expect(
        (await stored(tester, harness)).lineOf('line-2')!.settlement,
        isA<LineIgnored>(),
      );
      expect(joined(tester, tile(2)), contains('nicht gewogen'));
    });

    testWidgets('K41: "In den Vorrat legen" does not wait for a line that '
        'stays "nicht gewogen"', (tester) async {
      await open(
        tester,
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
      await typeFive(tester, 2);
      await tester.tapAt(const Offset(5, 5));
      await harness.idle(tester);

      await tapPlace(tester, harness, 'Portionen');

      final toStock = find.ancestor(
        of: find.text('In den Vorrat legen'),
        matching: find.bySubtype<ButtonStyleButton>(),
      );
      expect(toStock, findsOneWidget);
      expect(tester.widget<ButtonStyleButton>(toStock).onPressed, isNotNull);
    });

    testWidgets('K41: a page opened fresh with a stored "Nicht wiegen" knows '
        'no item: it asks, and a pick makes the line count with 5 g of it', (
      tester,
    ) async {
      await open(tester, notWeighed: {'line-0'});

      await typeFive(tester, 0);
      expect(find.byKey(pickWindowKey), findsOneWidget);
      await tester.tap(pickOwn('paprika'));
      await harness.idle(tester);

      final run = await stored(tester, harness);
      expect(run.isNotWeighed('line-0'), isFalse);
      final line = run.lineOf('line-0')!;
      final take = (line.settlement as LineAssigned).takes.single;
      expect(take.itemId, 'paprika');
      expect(take.amount, 5);
      expect(line.weighed, 5);
    });

    testWidgets('K41: an item known from before "Nicht wiegen" is taken '
        'without asking', (tester) async {
      await open(tester);
      // "Nicht wiegen" through the sheet: the page remembers the item.
      await tester.tap(tile(0));
      await harness.idle(tester);
      await tapInSheet(tester, 'Nicht wiegen');

      await typeFive(tester, 0);

      expect(find.byKey(pickWindowKey), findsNothing);
      final run = await stored(tester, harness);
      expect(run.isNotWeighed('line-0'), isFalse);
      final take =
          (run.lineOf('line-0')!.settlement as LineAssigned).takes.single;
      expect(take.itemId, 'paprika');
      expect(run.lineOf('line-0')!.weighed, 5);
    });
  });

  group('K41: "Doch dazugeben" asks where the old item may not hold', () {
    testWidgets('K41: after the line got another item and was left out '
        'again, it asks instead of restoring the first item', (tester) async {
      await open(tester);
      await tester.tap(tile(1));
      await harness.idle(tester);
      await tapInSheet(tester, 'Weglassen');
      // Elsewhere (another device) the line got another item and was left
      // out again.
      await tester.runAsync(
        () => harness.cook.runs.mutate(
          kochenRunId,
          (run) => run.settle('line-1', assigned({'onion2': 500})),
        ),
      );
      await harness.idle(tester);
      await tester.runAsync(
        () => harness.cook.runs.mutate(
          kochenRunId,
          (run) => run.settle('line-1', const LineIgnored()),
        ),
      );
      await harness.idle(tester);

      await tester.tap(tile(1));
      await harness.idle(tester);
      await tapInSheet(tester, 'Doch dazugeben');

      expect(find.byKey(pickWindowKey), findsOneWidget);
      expect(
        (await stored(tester, harness)).lineOf('line-1')!.settlement,
        isA<LineIgnored>(),
        reason: 'the earlier item is not restored',
      );
    });

    testWidgets('K41: a line left out elsewhere on "Portionen" asks too', (
      tester,
    ) async {
      await open(tester);
      // Left out by another way than this sheet: the page remembers nothing.
      await tester.runAsync(
        () => harness.cook.runs.mutate(
          kochenRunId,
          (run) => run.settle('line-1', const LineIgnored()),
        ),
      );
      await harness.idle(tester);

      await tester.tap(tile(1));
      await harness.idle(tester);
      await tapInSheet(tester, 'Doch dazugeben');

      expect(find.byKey(pickWindowKey), findsOneWidget);
    });
  });
}
