import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_demand.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_cooking_edit_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_prepare_actions.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';
import 'kochmodus_controller_harness.dart';

// P28 (user 2026-12-26, "abziehen", reservations): two cookings pick one jar
// of 100 g. Cooking A holds 96 g and is "bereit". Cooking B picks the same
// jar for 6 g and says "Nicht wiegen": A stays "bereit" without "zu wenig
// da", the Vorrat reserves at most 100 g, B's finish takes the 4 g that are
// free and A can still take its 96 g. The same when B was started first.

const _a = KochmodusTarget.recipe(recipeId: 't1');
const _b = KochmodusTarget.recipe(recipeId: 't2');

const _meal = CookMealDraft(
  potId: 'pot-a',
  name: 'Eintopf',
  count: 2,
  inPieces: false,
  grossWeight: 1500,
);

CookRun _run(String id, String text, int take, {int? weighed}) => buildCookRun(
  id: 'recipe-$id',
  recipeId: id,
  step: CookRunStep.portion,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  meals: const [_meal],
  lines: [
    textLine('a', text, settlement: assigned({'jar': take}), weighed: weighed),
  ],
);

void main() {
  late KochmodusHarness harness;

  setUp(() async {
    harness = await KochmodusHarness.open();
    await harness.stock([
      stockItem('jar', 100).copyWith(name: 'Paprikapulver'),
    ]);
  });

  for (final (label, bFirst, weighed) in [
    ('A assigned 96 g, B started second', false, null),
    ('A weighed 96 g, B started second', false, 96),
    ('A assigned 96 g, B started first', true, null),
  ]) {
    group('P28: $label', () {
      late CookRun runA;

      setUp(() async {
        runA = _run('t1', '96 g Paprikapulver', 96, weighed: weighed);
        // B picked the jar for its 6 g: all 6 when it was first, the 4 that
        // were free otherwise.
        final runB = _run('t2', '6 g Paprikapulver', bFirst ? 6 : 4);
        if (bFirst) await harness.cook.start(runB);
        await harness.cook.start(runA);
        if (!bFirst) await harness.cook.start(runB);
        await harness.openPage(_a);
        final controller = await harness.openPage(_b);

        expect(await controller.notWeigh('a'), isTrue);
        await harness.settle();
      });

      Future<CookRun> stored(String id) async =>
          (await harness.cook.storedRun('recipe-$id'))!;

      test('B keeps the jar, "nicht gewogen"', () async {
        final run = await stored('t2');

        expect(run.isNotWeighed('a'), isTrue);
        expect(run.lineOf('a')!.settlement, isA<LineAssigned>());
      });

      test('the Vorrat shows at most 100 g of the jar as reserved', () async {
        final runs = [await stored('t1'), await stored('t2')];
        final jar = await harness.cook.storedItem('jar');

        final demand = inventoryPlanDemand(
          const [],
          [jar!],
          const [],
          runReservations: reservationsOf(runs),
        );

        expect(demand.runReservedByItemId['jar'], lessThanOrEqualTo(100));
      });

      test('A stays "bereit": no "zu wenig da"', () async {
        final line = harness.view(_a)!.lines.firstWhere((l) => l.id == 'a');

        expect(line.shortBy, isNull);
      });

      test('B finishes with 4 g of the jar, the meal counts 6 g; A then '
          'finishes with its 96 g, the jar is 0', () async {
        final finish = harness.container.read(cookRunFinishServiceProvider);
        final runB = await stored('t2');

        await finish.finish(runB.id);
        await harness.settle();

        expect((await harness.cook.storedItem('jar'))!.currentAmount, 96);
        final meal = await harness.cook.storedMeal('${runB.cookingId}-pot-a');
        expect(meal!.totalKcal, closeTo(6, 0.5));

        // The in-memory inventory of the harness never follows the batch.
        harness.cook.inventory.items = [
          (await harness.cook.storedItem('jar'))!,
        ];
        await finish.finish(runA.id);
        await harness.settle();

        expect((await harness.cook.storedItem('jar'))?.currentAmount ?? 0, 0);
      });
    });
  }

  group('P28: A raises its own amount while B is "nicht gewogen"', () {
    // A holds 90 g on an ordinary line; B's line is "nicht gewogen" on 6 g.
    Future<void> start() async {
      await harness.cook.start(_run('t1', '90 g Paprikapulver', 90));
      await harness.cook.start(_run('t2', '6 g Paprikapulver', 6));
      await harness.openPage(_a);
      final b = await harness.openPage(_b);
      expect(await b.notWeigh('a'), isTrue);
      await harness.settle();
    }

    Future<void> expectAHolds96() async {
      final run = (await harness.cook.storedRun('recipe-t1'))!;
      final takes = (run.lineOf('a')!.settlement as LineAssigned).takes;
      expect(takes.map((take) => (take.itemId, take.amount)), [('jar', 96)]);
      final line = harness.view(_a)!.lines.firstWhere((l) => l.id == 'a');
      expect(line.shortBy, isNull);
      expect(run.lineOf('a')!.settlement, isA<LineAssigned>());
    }

    Future<void> expectBFinishesWithAtMost4() async {
      final finish = harness.container.read(cookRunFinishServiceProvider);
      await finish.finish('recipe-t2');
      await harness.settle();

      expect(
        (await harness.cook.storedItem('jar'))!.currentAmount,
        greaterThanOrEqualTo(96),
      );
    }

    test('through "Menge ändern": A takes 96 g, not short, "bereit"; B then '
        'finishes with at most 4 g', () async {
      await start();
      final a = await harness.openPage(_a);

      expect(await a.setAmount('a', 96), isTrue);
      await harness.settle();

      await expectAHolds96();
      await expectBFinishesWithAtMost4();
    });

    test('through "Für dieses Kochen ändern": the same', () async {
      await start();
      final provider = kochmodusCookingEditControllerProvider('recipe-t1');
      harness.container.listen(provider, (_, _) {});
      await harness.container.read(provider.future);
      final edit = harness.container.read(provider.notifier)
        ..change(const CookingAmountChange('a', 96));

      expect(await edit.apply(), isTrue);
      await harness.settle();

      await expectAHolds96();
      await expectBFinishesWithAtMost4();
    });
  });
}
