import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_prepare_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_estimate_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';
import 'kochmodus_controller_harness.dart';

// P28 (PR review 2026-12-27): jar A of 10 g is firmly held by another
// cooking, jar B of 100 g is free. The line "6 g Paprikapulver" picked both
// and is weighed 6 g (the weight sits on A, a weight is a fact). "Nicht
// wiegen" drops the weight, and the 6 g sit on B: A has nothing free.

const _mine = KochmodusTarget.recipe(recipeId: 't1');

const _meal = CookMealDraft(
  potId: 'pot-a',
  name: 'Eintopf',
  count: 2,
  inPieces: false,
  grossWeight: 1500,
);

InventoryItem _jarA() => stockItem('ja', 10).copyWith(name: 'Paprika A');
InventoryItem _jarB() => stockItem('jb', 100).copyWith(name: 'Paprika B');

CookRun _myRun() => buildCookRun(
  step: CookRunStep.portion,
  portions: 2,
  basePortions: 2,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  meals: const [_meal],
  lines: [
    textLine(
      'a',
      '6 g Paprikapulver',
      settlement: assigned({'ja': 6, 'jb': 0}),
      weighed: 6,
    ),
  ],
);

// The other cooking holds all of jar A.
CookRun _otherRun() => buildCookRun(
  id: 'recipe-t2',
  recipeId: 't2',
  lines: [
    textLine('o', '10 g Paprikapulver', settlement: assigned({'ja': 10})),
  ],
);

Map<String, int> _takes(CookRun? run) => {
  for (final take in (run!.lineOf('a')!.settlement as LineAssigned).takes)
    if (take.amount > 0) take.itemId: take.amount,
};

void main() {
  test("cookWithoutWeighing with the other cooking's 10 g on A: the 6 g sit "
      'on B', () {
    final after = cookWithoutWeighing(
      _myRun(),
      'a',
      {'ja': _jarA(), 'jb': _jarB()},
      const {'ja': 10},
    );

    expect(after.isNotWeighed('a'), isTrue);
    expect(after.lineOf('a')!.weighed, isNull);
    expect(_takes(after), {'jb': 6});
  });

  group('through the controllers', () {
    late KochmodusHarness harness;

    setUp(() async {
      harness = await KochmodusHarness.open();
      await harness.stock([_jarA(), _jarB()]);
      await harness.cook.start(_otherRun());
      await harness.cook.start(_myRun());
    });

    Future<void> expectFinishLeavesA10B94() async {
      final finish = harness.container.read(cookRunFinishServiceProvider);
      await finish.finish('recipe-t1');
      await harness.settle();

      expect((await harness.cook.storedItem('ja'))!.currentAmount, 10);
      expect((await harness.cook.storedItem('jb'))!.currentAmount, 94);
    }

    test('Vorbereiten "Nicht wiegen": the 6 g sit on B; finishing leaves A '
        '10 g and B 94 g', () async {
      final controller = await harness.openPage(_mine);

      expect(await controller.notWeigh('a'), isTrue);
      await harness.settle();

      final run = await harness.cook.storedRun('recipe-t1');
      expect(run!.isNotWeighed('a'), isTrue);
      expect(_takes(run), {'jb': 6});
      await expectFinishLeavesA10B94();
    });

    test('the said path (leaveOut with notWeighed): the same', () async {
      final controller = await harness.openPage(_mine);

      final done = await harness.container
          .read(kochmodusSaidControllerProvider(_mine).notifier)
          .leaveOut(controller, 'a', notWeighed: true);
      await harness.settle();

      expect(done, isTrue);
      final run = await harness.cook.storedRun('recipe-t1');
      expect(_takes(run), {'jb': 6});
      await expectFinishLeavesA10B94();
    });

    test('the estimate flow asks no estimate: the line keeps B', () async {
      await harness.openPage(_mine);

      final ask = KochmodusEstimateFlow.toEstimate(harness.view(_mine), 'a');

      expect(ask, isNull);
    });
  });
}
