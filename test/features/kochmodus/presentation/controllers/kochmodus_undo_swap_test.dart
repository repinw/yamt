import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';
import 'kochmodus_controller_harness.dart';

// P11: taking a swapped line out of the portion and taking that back gives
// the line its swap again.
const _recipe = KochmodusTarget.recipe(recipeId: 't1');

void main() {
  late KochmodusHarness harness;

  CookRun swappedRun() => buildCookRun(
    step: CookRunStep.cook,
    pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
    lines: [
      textLine('oil', '20 g Öl', settlement: assigned({'oil': 20})),
      cookLine('extra', origin: CookLineOrigin.cooking),
    ],
  ).withSwap('oil', 'Rapsöl').withSwap('extra', 'Rapsöl');

  setUp(() async {
    harness = await KochmodusHarness.open();
    await harness.stock([stockItem('oil', 500).copyWith(name: 'Öl')]);
  });

  test(
    'P11: removing the line drops its swap, undoing brings it back',
    () async {
      await harness.cook.start(swappedRun());
      final controller = await harness.openPage(_recipe);

      final removed = await controller.removeFromPortion('extra');
      await harness.settle();

      expect(removed!.swappedTo, 'Rapsöl');
      expect((await harness.cook.storedRun('recipe-t1'))!.swaps, {
        'oil': 'Rapsöl',
      });

      await controller.undoRemove(removed);
      await harness.settle();

      final run = (await harness.cook.storedRun('recipe-t1'))!;
      expect(run.swapOf('extra'), 'Rapsöl');
      expect(run.lineOf('extra'), isNotNull);
    },
  );

  test('P11: a line without a swap comes back without one', () async {
    await harness.cook.start(swappedRun().withoutSwap('extra'));
    final controller = await harness.openPage(_recipe);

    final removed = await controller.removeFromPortion('extra');
    await controller.undoRemove(removed!);
    await harness.settle();

    expect(removed.swappedTo, isNull);
    expect(
      (await harness.cook.storedRun('recipe-t1'))!.swapOf('extra'),
      isNull,
    );
  });

  test(
    'P11: a recipe line taken out stays ignored and keeps its swap',
    () async {
      await harness.cook.start(swappedRun());
      final controller = await harness.openPage(_recipe);

      await controller.removeFromPortion('oil');
      await harness.settle();

      expect(
        (await harness.cook.storedRun('recipe-t1'))!.swapOf('oil'),
        'Rapsöl',
      );
    },
  );
}
