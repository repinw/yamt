import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import 'p43_harness.dart';
import 'vorbereiten_harness.dart';

// P43: "Mit KI schätzen", then "Nicht wiegen": the same food stays and no
// second estimate is asked. A pick that comes before a late estimate stays;
// the estimate then leaves no food behind.

void main() {
  testWidgets('P43: "Mit KI schätzen", then "Nicht wiegen" in the sheet of the '
      'row: the same food stays, the AI is asked once', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([
        textLine('p', '2 TL Paprikapulver'),
        textLine('k', '200 g Karotten'),
      ]),
    );
    await e.tapOnCard('Hab ich');
    await e.tap(
      find.descendant(of: e.sheet, matching: find.text('Mit KI schätzen')),
    );
    // P19: the one-tap takes the whole estimated food, nothing asks how much.
    expect(find.byType(KochmodusTakeSheet), findsNothing);
    final before = takenItemIds(await e.line('p'));
    expect(before, hasLength(1));
    expect(e.queries.estimates, hasLength(1));

    await e.tapRowAction('p', 'Nicht wiegen');

    final run = await e.stored();
    expect(takenItemIds(run.lineOf('p')!), before);
    expect(run.isNotWeighed('p'), isTrue);
    expect(e.queries.estimates, hasLength(1), reason: 'no second estimate');
    expect(run.reservations.keys, everyElement(isIn(before)));
    expect(e.textsOf(e.row('p')), saysWeightRow);
  });

  testWidgets('P43: "Nicht wiegen", then before the estimate comes a pick '
      'of my Vorrat by "Austauschen": the pick stays, the late estimate '
      'leaves no food in the Vorrat', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([
        textLine('p', '2 TL Paprikapulver'),
        textLine('k', '200 g Karotten'),
      ]),
      stock: [food('paprika', 'Paprikapulver', 100)],
      gated: true,
    );
    await e.tapOnCard('Nicht wiegen');

    await e.tapRowAction('p', 'Austauschen');
    await e.tap(find.byKey(pickRowKey('paprika')));
    await e.tap(
      find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.all)),
    );
    await e.release();

    final run = await e.stored();
    final line = run.lineOf('p')!;
    expect(takenItemIds(line), contains('paprika'));
    expect(line.addedItemIds, isEmpty, reason: 'no estimated food is left');
    expect(run.isNotWeighed('p'), isFalse);
  });

  group('P43: an estimate asked for the old portions lands after the portions '
      'changed', () {
    const rough = CookRoughWeight(amount: 3, unit: TemplateIngredientUnit.gram);
    const recipeWeights = {
      'Salz': RecipeLineWeight(
        amount: 3,
        unit: RecipeLineWeightUnit.gram,
        source: RecipeLineWeightSource.ai,
      ),
    };

    // "≈ 3 g Salz" is meant for 2 portions; the cooking is for [portions].
    CookRun salt(int portions) => buildCookRun(
      portions: portions,
      basePortions: 2,
      pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
      steps: const ['Alles zugeben.'],
      lines: [textLine('s', 'Salz', roughWeight: rough)],
    );

    // "Für dieses Kochen ändern": the portions of the stored cooking change.
    Future<void> applyPortions(Estimating e, int portions) async {
      await e.tester.runAsync(
        () => e.harness.cook.runs.mutate(
          vorbereitenRunId,
          (run) => CookingPortionsChange(portions).apply(run, (
            items: const [],
            otherReservations: const <String, int>{},
            parser: const TemplateIngredientParser(),
            refill: (run, lineId, itemIds) => run,
          )),
        ),
      );
      await e.harness.idle(e.tester);
    }

    Future<int> take(Estimating e) async =>
        ((await e.line('s')).settlement as LineAssigned).takes.single.amount;

    testWidgets('P43: "≈ 3 g Salz" at 2 portions, "Nicht wiegen", 4 portions '
        'while the estimate is on its way: the line takes 6 g', (tester) async {
      final e = await Estimating.open(
        tester,
        run: salt(2),
        recipeWeights: recipeWeights,
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await applyPortions(e, 4);
      await e.release();

      expect(await take(e), 6);
      expect((await e.stored()).isNotWeighed('s'), isTrue);
    });

    testWidgets('P43: the same the way down: asked at 4 portions (6 g), 2 '
        'portions before the answer: the line takes 3 g', (tester) async {
      final e = await Estimating.open(
        tester,
        run: salt(4),
        recipeWeights: recipeWeights,
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await applyPortions(e, 2);
      await e.release();

      expect(await take(e), 3);
    });

    testWidgets('P43: without a change of the portions the line takes what '
        'was asked: 3 g at 2 portions, 6 g at 4', (tester) async {
      final two = await Estimating.open(
        tester,
        run: salt(2),
        recipeWeights: recipeWeights,
        gated: true,
      );
      await two.tapOnCard('Nicht wiegen');
      await two.release();
      expect(await take(two), 3);

      final four = await Estimating.open(
        tester,
        run: salt(4),
        recipeWeights: recipeWeights,
        gated: true,
      );
      await four.tapOnCard('Nicht wiegen');
      await four.release();
      expect(await take(four), 6);
    });
  });

  group('P43: an ingredient the cook added: the estimate follows the '
      'portions and the amount', () {
    // "Zutat hinzufügen": origin added, no amount of its own.
    CookRun added(String text, {int portions = 2}) => buildCookRun(
      portions: portions,
      pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
      steps: const ['Alles zugeben.'],
      lines: [textLine('z', text, origin: CookLineOrigin.added)],
    );

    // What "Für dieses Kochen ändern" does with [changes], in this order.
    Future<void> change(Estimating e, List<CookingEditChange> changes) async {
      await e.tester.runAsync(
        () => e.harness.cook.runs.mutate(
          vorbereitenRunId,
          (run) => changes.fold(
            run,
            (run, change) => change.apply(run, (
              items: const [],
              otherReservations: const <String, int>{},
              parser: const TemplateIngredientParser(),
              refill: (run, lineId, itemIds) => run,
            )),
          ),
        ),
      );
      await e.harness.idle(e.tester);
    }

    // The answer of a cooking whose line is asked and answered without any
    // change: the amount its estimated food gives the line, in grams.
    Future<int> answered(WidgetTester tester, CookRun run) async {
      final e = await Estimating.open(tester, run: run, gated: true);
      await e.tapOnCard('Nicht wiegen');
      await e.release();
      return ((await e.line('z')).settlement as LineAssigned)
          .takes
          .single
          .amount;
    }

    testWidgets('P43: "2 TL Zucker" at 2 portions, "Nicht wiegen", 4 '
        'portions meanwhile: the estimate comes in for 4 portions and the '
        'line stays "nicht gewogen"', (tester) async {
      final forFour = await answered(tester, added('4 TL Zucker'));
      final e = await Estimating.open(
        tester,
        run: added('2 TL Zucker'),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await change(e, [const CookingPortionsChange(4)]);
      await e.release();

      final run = await e.stored();
      final line = run.lineOf('z')!;
      expect(line.settlement, isA<LineAssigned>(), reason: 'not dropped');
      expect(line.addedItemIds, isNotEmpty);
      expect(run.isNotWeighed('z'), isTrue);
      expect((line.settlement as LineAssigned).takes.single.amount, forFour);
    });

    testWidgets('P43: the same the way down: asked at 4 portions, 2 '
        'portions meanwhile: the estimate comes in for 2 portions', (
      tester,
    ) async {
      final forTwo = await answered(tester, added('1 TL Zucker'));
      final e = await Estimating.open(
        tester,
        run: added('2 TL Zucker', portions: 4),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await change(e, [const CookingPortionsChange(2)]);
      await e.release();

      final run = await e.stored();
      final line = run.lineOf('z')!;
      expect(line.settlement, isA<LineAssigned>(), reason: 'not dropped');
      expect(run.isNotWeighed('z'), isTrue);
      expect((line.settlement as LineAssigned).takes.single.amount, forTwo);
    });

    testWidgets('P43: 2 → 4 → 2 portions before the answer: the estimate '
        'comes in for 2 portions and the line stays "nicht gewogen"', (
      tester,
    ) async {
      final forTwo = await answered(tester, added('2 TL Zucker'));
      final e = await Estimating.open(
        tester,
        run: added('2 TL Zucker'),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await change(e, [const CookingPortionsChange(4)]);
      await change(e, [const CookingPortionsChange(2)]);
      await e.release();

      final run = await e.stored();
      final line = run.lineOf('z')!;
      expect(line.settlement, isA<LineAssigned>(), reason: 'not dropped');
      expect(run.isNotWeighed('z'), isTrue);
      expect((line.settlement as LineAssigned).takes.single.amount, forTwo);
    });

    // The one food the estimate left in the Vorrat, and that the line holds.
    void expectOneFood(Estimating e, CookRunLine line) {
      expect(line.addedItemIds, hasLength(1));
      expect(e.harness.cook.inventory.items, hasLength(1));
    }

    // The need of the line [id] in grams: what the line takes once its
    // estimate came without any change meanwhile.
    Future<int> takeOf(Estimating e, String id) async =>
        ((await e.line(id)).settlement as LineAssigned).takes.single.amount;

    testWidgets('P43: a real "Menge ändern" to 7 meanwhile: the estimate '
        'lands at the need of 7 TL, the line stays "nicht gewogen", one '
        'food', (tester) async {
      final for7 = await answered(tester, added('7 TL Zucker'));
      final e = await Estimating.open(
        tester,
        run: added('2 TL Zucker'),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await change(e, [const CookingAmountChange('z', 7)]);
      await e.release();

      final run = await e.stored();
      final line = run.lineOf('z')!;
      expect(line.settlement, isA<LineAssigned>(), reason: 'not dropped');
      expect(run.isNotWeighed('z'), isTrue);
      expectOneFood(e, line);
      expect(await takeOf(e, 'z'), for7);
    });

    testWidgets('P43: portions to 4 and a real amount 9 meanwhile: the '
        'estimate lands at the need of 9 TL, "nicht gewogen", one food', (
      tester,
    ) async {
      final for9 = await answered(tester, added('9 TL Zucker', portions: 4));
      final e = await Estimating.open(
        tester,
        run: added('2 TL Zucker'),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await change(e, [
        const CookingPortionsChange(4),
        const CookingAmountChange('z', 9),
      ]);
      await e.release();

      final run = await e.stored();
      expect(run.lineOf('z')!.settlement, isA<LineAssigned>());
      expect(run.isNotWeighed('z'), isTrue);
      expectOneFood(e, run.lineOf('z')!);
      expect(await takeOf(e, 'z'), for9);
    });

    // Each step of the portions rounds the amount of the stored line; the
    // estimate lands at the need for the amount that is stored in the end.
    for (final (name, steps) in [
      ('2 → 3 → 4', [3, 4]),
      ('2 → 1 → 2', [1, 2]),
    ]) {
      testWidgets('P43: "1 TL Zucker", portions $name before the answer: '
          'the estimate lands at the need for the stored amount', (
        tester,
      ) async {
        final e = await Estimating.open(
          tester,
          run: added('1 TL Zucker'),
          gated: true,
        );
        await e.tapOnCard('Nicht wiegen');

        for (final portions in steps) {
          await change(e, [CookingPortionsChange(portions)]);
        }
        final stored = (await e.stored()).lineOf('z')!;
        await e.release();

        final run = await e.stored();
        final line = run.lineOf('z')!;
        expect(line.settlement, isA<LineAssigned>(), reason: 'not dropped');
        expect(run.isNotWeighed('z'), isTrue);
        expectOneFood(e, line);
        final expected = await answered(
          tester,
          added('${stored.amount} TL Zucker', portions: steps.last),
        );
        expect(await takeOf(e, 'z'), expected);
      });
    }

    testWidgets('P43: an amount of 0 set meanwhile: the estimate lands '
        'taking nothing, the line stays "nicht gewogen"', (tester) async {
      final e = await Estimating.open(
        tester,
        run: added('1 TL Zucker'),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await change(e, [const CookingAmountChange('z', 0)]);
      await e.release();

      final run = await e.stored();
      final line = run.lineOf('z')!;
      expect(line.settlement, isA<LineAssigned>(), reason: 'not dropped');
      expect(run.isNotWeighed('z'), isTrue);
      expect(
        (line.settlement as LineAssigned).takes.fold(
          0,
          (sum, take) => sum + take.amount,
        ),
        0,
        reason: 'the estimate is the size of the old need',
      );
    });

    testWidgets('P43: a recipe line whose amount a "Menge ändern" set '
        'meanwhile: the estimate lands at the new amount', (tester) async {
      // The recipe is for 2 portions and cooked for 2: its text is the
      // amount of this cooking, like the amount "Menge ändern" sets.
      CookRun recipeRun(String text) => buildCookRun(
        portions: 2,
        basePortions: 2,
        pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
        steps: const ['Alles zugeben.'],
        lines: [textLine('z', text)],
      );
      final recipeLine = recipeRun('2 TL Paprikapulver');
      final for5 = await answered(tester, recipeRun('5 TL Paprikapulver'));
      final e = await Estimating.open(tester, run: recipeLine, gated: true);
      await e.tapOnCard('Nicht wiegen');

      await change(e, [const CookingAmountChange('z', 5)]);
      await e.release();

      final run = await e.stored();
      expect(run.lineOf('z')!.settlement, isA<LineAssigned>());
      expect(run.isNotWeighed('z'), isTrue);
      expectOneFood(e, run.lineOf('z')!);
      expect(await takeOf(e, 'z'), for5);
    });

    testWidgets('P43: control: the line removed meanwhile (the x of '
        '"Für dieses Kochen ändern") is another answer: the late estimate '
        'leaves no food', (tester) async {
      final e = await Estimating.open(
        tester,
        run: added('2 TL Zucker'),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await change(e, [const CookingRemoveChange('z')]);
      await e.release();

      expect((await e.stored()).lineOf('z'), isNull);
      expect(e.harness.cook.inventory.items, isEmpty);
    });
  });
}
