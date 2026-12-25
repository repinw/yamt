// P33: a weight said while cooking adds to what the line weighed, so the
// amount in the pot is the sum: 300 g weighed and "100 g Hack" said make
// 400 g, which is a change against the 500 g of the base (P33 row "Hack
// weighed 300 g, then 100 g more said").
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/domain/cooking_changes.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/controllers/kochmodus_controller_harness.dart';

const _recipe = KochmodusTarget.recipe(recipeId: 't1');

void main() {
  late KochmodusHarness harness;

  setUp(() async {
    harness = await KochmodusHarness.open();
    await harness.stock([stockItem('hack', 2000).copyWith(name: 'Hack')]);
  });

  test('P33: 300 g weighed, then "100 g Hack" said: 400 g in the pot, a '
      'change of "Hack 400 statt 500 g"', () async {
    await harness.cook.start(
      buildCookRun(
        step: CookRunStep.cook,
        pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
        lines: [
          textLine('hack', '500 g Hack', settlement: assigned({'hack': 500})),
        ],
      ).weigh('hack', 300),
    );
    final controller = await harness.openPage(_recipe);

    await harness.container
        .read(kochmodusSaidControllerProvider(_recipe).notifier)
        .take(
          controller,
          '100 g Hack',
          items: harness.view(_recipe)!.items,
          localeCode: 'de',
        );
    await harness.settle();

    final run = (await harness.cook.storedRun('recipe-t1'))!;
    expect(run.lineOf('hack')!.weighed, 400);
    expect(cookingParts(cookingLines(run)), hasLength(1));
  });
}
