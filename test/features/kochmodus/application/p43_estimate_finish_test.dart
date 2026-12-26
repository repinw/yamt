import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/application/cook_run_discard_service.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/no_last_cook.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import 'cook_services_harness.dart';

// P43: finishing and discarding a cooking whose line is "nicht gewogen" with
// its estimated food. The meal counts the estimate. A food that only "Nicht
// wiegen" or a one-tap "Mit KI schätzen" made (`neverStocked`) is gone after
// finishing and discarding, whatever was taken, and never goes below 0. A food
// that is real stock (confirmed with an amount at home) gives what the line
// needs, and the rest stays.

final _now = DateTime.utc(2026, 12, 25, 12);

const _meal = CookMealDraft(
  potId: 'pot-a',
  name: 'Eintopf',
  count: 2,
  inPieces: false,
  grossWeight: 1500,
);

/// The estimated food that only this cooking made: [stock] g, 100 kcal per
/// 100 g, never stock.
InventoryItem _estimate(int stock) =>
    stockItem('est', stock).copyWith(aiEstimated: true, neverStocked: true);

/// An AI food that the cook confirmed with an amount at home: real stock.
InventoryItem _jar(int stock) =>
    stockItem('jar', stock).copyWith(aiEstimated: true);

CookRun _run(CookRunLine line) => buildCookRun(
  step: CookRunStep.portion,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  meals: const [_meal],
  lines: [line],
);

/// [text] with its estimate [food] taking [take], as "Nicht wiegen" and its
/// late estimate store it (`assignEstimate`).
CookRun _estimated(
  int take, {
  String text = '100 g Mehl',
  String food = 'est',
}) => _run(
  textLine('a', text, settlement: assigned({food: take}), addedItemIds: [food]),
).withEstimateNotWeighed('a');

void main() {
  late CookHarness harness;
  late CookRunFinishService service;
  late CookRunDiscardService discarding;

  setUp(() async {
    harness = await CookHarness.open();
    service = CookRunFinishService(
      runs: harness.runs,
      inventory: harness.inventory,
      meals: harness.meals,
      templates: harness.templates,
      clock: () => _now,
      lastCook: noLastCook(),
      utensils: FakeKitchenUtensilRepository(),
    );
    discarding = CookRunDiscardService(
      runs: harness.runs,
      inventory: harness.inventory,
      meals: harness.meals,
      clock: () => _now,
    );
  });

  Future<void> start(CookRun run, List<InventoryItem> stock) async {
    await harness.stock(stock);
    await harness.start(run);
  }

  Future<void> finish(CookRun run, List<InventoryItem> stock) async {
    await start(run, stock);
    await service.finish(run.id);
    await harness.settle();
  }

  Future<double?> kcalOfMeal(CookRun run) async =>
      (await harness.storedMeal('${run.cookingId}-pot-a'))?.totalKcal;

  Future<void> expectGone(String reason) async {
    expect(await harness.storedItem('est'), isNull, reason: reason);
  }

  test('P43: "Nicht wiegen", the estimate came: the meal counts it, nothing '
      'of it is left in the Vorrat', () async {
    final run = _estimated(30);

    await finish(run, [_estimate(30)]);

    expect(await kcalOfMeal(run), closeTo(30, 1));
    await expectGone('left after finishing');
  });

  test('P43: an estimate larger than the stock of its food: the meal counts '
      'what the line needs, the estimate leaves the Vorrat', () async {
    final run = _estimated(10);

    await finish(run, [_estimate(5)]);

    expect(await kcalOfMeal(run), closeTo(10, 0.5), reason: 'the line needs');
    await expectGone('left after finishing');
  });

  test('P43: "Nicht wiegen" on a line of 6 g with a confirmed jar of 100 g '
      'takes 6 g of it; after finishing 94 g are left', () async {
    final picked = _run(
      textLine(
        'a',
        '6 g Mehl',
        settlement: assigned({'jar': 6}),
        addedItemIds: const ['jar'],
      ),
    );
    final food = _jar(100);

    final run = cookWithoutWeighing(picked, 'a', {food.id: food}, const {});

    expect(run.isNotWeighed('a'), isTrue);
    expect(run.reservations, {'jar': 6}, reason: 'what the line needs');
    await finish(run, [food]);
    expect(await kcalOfMeal(run), closeTo(6, 0.5));
    expect((await harness.storedItem('jar'))!.currentAmount, 94);
  });

  test('P43: one-tap "Mit KI schätzen", then "Menge ändern" to half: the line '
      'takes half, nothing of the estimate is left after finishing', () async {
    final half = _estimated(20, text: '20 g Mehl')
        .withAmount('a', 10)
        .withTakes('a', [const ItemTake(itemId: 'est', amount: 10)]);

    await finish(half, [_estimate(20)]);

    expect(await kcalOfMeal(half), closeTo(10, 0.5));
    await expectGone('left after finishing');
  });

  test('P43: an estimate whose amount the cook set to 0 takes nothing: '
      'finishing counts the other lines only, no crash, and nothing of the '
      'estimate is left', () async {
    final run =
        _run(textLine('a', '100 g Mehl', settlement: assigned({'flour': 100})))
            .addLine(
              textLine(
                'z',
                '1 TL Zucker',
                settlement: assigned({'est': 0}),
                addedItemIds: const ['est'],
              ),
            )
            .withEstimateNotWeighed('z')
            .withAmount('z', 0);

    await finish(run, [stockItem('flour', 500), _estimate(5)]);

    expect(await kcalOfMeal(run), closeTo(100, 1));
    await expectGone('left after finishing');
  });

  test('B3: a one-tap estimate of 240 g that the portions grew to 480 g '
      '(not "nicht gewogen"): finishing counts all 480 g, nothing of it '
      'stays in the Vorrat', () async {
    final run = _run(
      textLine(
        'a',
        '240 g Reis',
        settlement: assigned({'est': 480}),
        addedItemIds: const ['est'],
      ),
    );

    await finish(run, [_estimate(240)]);

    expect(await kcalOfMeal(run), closeTo(480, 1));
    await expectGone('left after finishing');
  });

  test('B1: "1 Handvoll Nüsse" with a take of 0, "Nicht wiegen", the '
      'estimate landed: finishing is not blocked, the meal counts the '
      'estimate and nothing of it stays', () async {
    final walnuts = stockItem(
      'w',
      200,
    ).copyWith(name: 'Walnüsse', aiEstimated: true);
    final picked = _run(
      textLine(
        'a',
        '1 Handvoll Nüsse',
        settlement: assigned({'w': 0}),
        addedItemIds: const ['w'],
      ),
    );
    final answered = cookWithoutWeighing(picked, 'a', {'w': walnuts}, const {});
    // What `assignEstimate` stores when the estimate comes.
    final run = answered
        .addedItem('a', 'est')
        .withTakes('a', [const ItemTake(itemId: 'est', amount: 30)])
        .withEstimateNotWeighed('a');

    await finish(run, [_estimate(30)]);

    expect(await kcalOfMeal(run), closeTo(30, 1));
    await expectGone('left after finishing');
  });

  group('a marked estimate that the cook weighed at 2 g', () {
    CookRun weighed() => _estimated(20, text: '20 g Mehl')
        .withAmount('a', 10)
        .withTakes('a', [const ItemTake(itemId: 'est', amount: 10)])
        .weigh('a', 2)
        .withTakes('a', [const ItemTake(itemId: 'est', amount: 2)]);

    test('P28, P43: nothing of it is left after finishing', () async {
      final run = weighed();

      await finish(run, [_estimate(20)]);

      expect(await kcalOfMeal(run), closeTo(2, 0.5));
      await expectGone('left after finishing');
    });

    test('P43: nothing of it is left after discarding', () async {
      await start(weighed(), [_estimate(20)]);

      await discarding.discard('recipe-t1');
      await harness.settle();

      await expectGone('left after discarding');
    });
  });

  test('P43: discarding a cooking whose line is "nicht gewogen" with its '
      'estimate leaves nothing of the estimate', () async {
    await start(_estimated(30), [_estimate(30)]);

    await discarding.discard('recipe-t1');
    await harness.settle();

    await expectGone('left after discarding');
  });

  // P28 (user 2026-12-26, "abziehen"): "Nicht wiegen" on a picked line keeps
  // the pick and takes the line's need from it.
  group('P28: finishing a "Nicht wiegen" line that kept my pick', () {
    // My real jar of [stock] g (not an estimate), 100 kcal per 100 g.
    InventoryItem realJar(int stock) => stockItem('jar', stock);

    CookRun notWeighed(InventoryItem food, {List<String> added = const []}) =>
        cookWithoutWeighing(
          _run(
            textLine(
              'a',
              '6 g Paprikapulver',
              settlement: assigned({'jar': 6}),
              addedItemIds: added,
            ),
          ),
          'a',
          {food.id: food},
          const {},
        );

    for (final (label, added) in [
      ('my jar from the Vorrat', const <String>[]),
      ('a scanned food added for the line', const ['jar']),
    ]) {
      test('$label of 100 g: 94 g are left, the meal counts 6 g of it, the '
          'jar is not deleted', () async {
        final food = realJar(100);
        final run = notWeighed(food, added: added);

        await finish(run, [food]);

        expect(await kcalOfMeal(run), closeTo(6, 0.5));
        final left = await harness.storedItem('jar');
        expect(left, isNotNull, reason: 'a jar of mine is no estimate');
        expect(left!.currentAmount, 94);
      });
    }

    test('only 4 g of the jar free, 6 g needed: finishing works, the meal '
        'counts 6 g, the jar is 0 and never below', () async {
      final food = realJar(4);
      final run = notWeighed(food);

      await finish(run, [food]);

      expect(await kcalOfMeal(run), closeTo(6, 0.5));
      final left = await harness.storedItem('jar');
      expect(left?.currentAmount ?? 0, 0);
    });

    test('stock that another cooking holds is not taken', () async {
      final food = realJar(10);
      final other = buildCookRun(
        id: 'recipe-t2',
        recipeId: 't2',
        lines: [
          textLine('o', '6 g Paprikapulver', settlement: assigned({'jar': 6})),
        ],
      );
      final run = notWeighed(food);
      await harness.stock([food]);
      await harness.start(other);

      await finish(run, [food]);

      final left = await harness.storedItem('jar');
      expect(left!.currentAmount, 6, reason: 'the 6 g of the other cooking');
    });
  });
}
