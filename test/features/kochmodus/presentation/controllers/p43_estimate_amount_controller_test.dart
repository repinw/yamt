import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_prepare_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';
import 'kochmodus_controller_harness.dart';

// P43 (B2): "2 Tassen Reis", "nicht gewogen", on a plain food in grams the
// cook picked by hand, taking 300 g. A new amount, set on "Vorbereiten"
// ("Menge ändern") or said while cooking, moves what the line takes.
const _recipe = KochmodusTarget.recipe(recipeId: 't1');

InventoryItem _rice() =>
    stockItem('w', 1000).copyWith(name: 'Reis', aiEstimated: true);

// The recipe is for 2 portions and cooked for 2: "2 Tassen" is the amount of
// this cooking.
CookRun _run() => buildCookRun(
  portions: 2,
  basePortions: 2,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const ['Alles zugeben.'],
  lines: [
    textLine(
      'a',
      '2 Tassen Reis',
      settlement: assigned({'w': 300}),
      addedItemIds: const ['w'],
    ),
  ],
).withEstimateNotWeighed('a');

void main() {
  late KochmodusHarness harness;
  late KochmodusController controller;

  setUp(() async {
    harness = await KochmodusHarness.open();
    await harness.stock([_rice()]);
    await harness.cook.start(_run());
    controller = await harness.openPage(_recipe);
  });

  Future<CookRun> stored() async =>
      (await harness.cook.storedRun('recipe-t1'))!;

  int take(CookRun run) =>
      (run.lineOf('a')!.settlement as LineAssigned).takes.single.amount;

  test('P43: "Menge ändern" to 4 Tassen: the line takes 600 g, and 300 g '
      'again at 2', () async {
    expect(await controller.setAmount('a', 4), isTrue);
    await harness.settle();
    final four = await stored();

    expect(take(four), 600);
    expect(four.isNotWeighed('a'), isTrue);

    expect(await controller.setAmount('a', 2), isTrue);
    await harness.settle();
    expect(take(await stored()), 300);
  });

  // The count branch of `takeSaid` needs a measure ("EL"), which replaces the
  // amount of a line that counts in it (K13, P33): "3 EL Mayo" for "2 EL
  // Mayonnaise".
  test('P43: a said "3 EL Mayo" on "2 EL Mayonnaise", "nicht gewogen" on '
      'a plain gram food: the take grows by half', () async {
    await harness.cook.start(
      buildCookRun(
        portions: 2,
        basePortions: 2,
        pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
        steps: const ['Alles zugeben.'],
        lines: [
          textLine(
            'm',
            '2 EL Mayonnaise',
            settlement: assigned({'mayo': 30}),
            addedItemIds: const ['mayo'],
          ),
        ],
      ).withEstimateNotWeighed('m'),
    );
    final said = harness.container.read(
      kochmodusSaidControllerProvider(_recipe).notifier,
    );
    final mayo = stockItem(
      'mayo',
      1000,
    ).copyWith(name: 'Mayonnaise', aiEstimated: true);
    await harness.stock([mayo]);

    final taken = await said.take(
      controller,
      '3 EL Mayo',
      items: {'mayo': mayo},
      localeCode: 'de',
      stepLineIds: const {'m'},
    );
    await harness.settle();

    expect(taken?.lineId, 'm', reason: 'replaces the amount of the line');
    final run = (await harness.cook.storedRun('recipe-t1'))!;
    final line = run.lineOf('m')!;
    expect((line.settlement as LineAssigned).takes.single.amount, 45);
    expect(run.isNotWeighed('m'), isTrue);
  });

  group('P43: the estimate lands taking exactly what the line needs, '
      'nothing changing meanwhile', () {
    // "Nicht wiegen" on [text] cooked for [portions] (written for [base]); the
    // estimate asked for the same portions comes as [found]. The take of the
    // line, in the unit of the food.
    Future<int> landed(
      String text,
      InventoryItem found, {
      int portions = 4,
      int base = 4,
      CookRoughWeight? rough,
    }) async {
      final run = buildCookRun(
        portions: portions,
        basePortions: base,
        pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
        steps: const ['Alles zugeben.'],
        lines: [textLine('a', text, roughWeight: rough)],
      ).settle('a', const LineIgnored()).withNotWeighed('a');
      await harness.cook.start(run);
      await harness.stock([found]);

      final done = await controller.assignEstimate(
        'a',
        found,
        portions: portions,
      );
      await harness.settle();

      expect(done, isTrue);
      return take(await stored());
    }

    // An estimated food in pieces: a thousand per piece, [count] of them.
    InventoryItem pieces(int count) => stockItem(
      'est',
      count * 1000,
      unit: InventoryAmountUnit.piece,
      scale: 1000,
    ).copyWith(aiEstimated: true, neverStocked: true);

    InventoryItem grams(int amount) => stockItem(
      'est',
      amount,
    ).copyWith(aiEstimated: true, neverStocked: true);

    test('"1/2 Zitrone": half of one piece, 500 of 1000', () async {
      expect(await landed('1/2 Zitrone', pieces(1)), 500);
    });

    test(
      '"1 Zwiebel" written for 4, cooked for 2: half a piece, 500',
      () async {
        expect(await landed('1 Zwiebel', pieces(1), portions: 2), 500);
      },
    );

    test('"2,5 Zwiebeln": 2500 of the 3000 asked for', () async {
      expect(await landed('2,5 Zwiebeln', pieces(3)), 2500);
    });

    test('control: "1 Zwiebel" takes the whole piece, 1000', () async {
      expect(await landed('1 Zwiebel', pieces(1)), 1000);
    });

    test('control: "≈ 3 g Salz" takes 3 g', () async {
      expect(
        await landed(
          'Salz',
          grams(3),
          rough: const CookRoughWeight(
            amount: 3,
            unit: TemplateIngredientUnit.gram,
          ),
        ),
        3,
      );
    });

    test('control: "Salz und Pfeffer" takes the whole food', () async {
      expect(await landed('Salz und Pfeffer', grams(10)), 10);
    });

    test('control: a spoon line in grams takes what the food holds, as '
        'today', () async {
      expect(await landed('2 EL Mayonnaise', grams(30)), 30);
    });
  });
}
