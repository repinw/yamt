import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../acceptance/vorbereiten_harness.dart';
import 'kochmodus_controller_harness.dart';

// P43, P2: "Nicht wiegen" and "Weglassen" from the sheet "Wiegen" leave
// nothing of the line to buy; "Doch dazugeben" brings the whole amount back.
const _recipe = KochmodusTarget.recipe(recipeId: 't1');

/// "240 g Reis" with 180 g of Basmatireis picked; the rest of 60 g is on the
/// shopping list.
CookRun _withRest() => kochmodusWithRest(
  vorbereitenRun([pickedLine('l', '240 g Reis', 'basmati', 180, own: 180)]),
  'l',
  '60 g Reis',
);

void main() {
  late KochmodusHarness harness;
  late KochmodusController controller;

  setUp(() async {
    harness = await KochmodusHarness.open();
    await harness.stock([food('basmati', 'Basmatireis', 180)]);
    await harness.cook.start(_withRest());
    controller = await harness.openPage(_recipe);
  });

  KochmodusSaidController said() =>
      harness.container.read(kochmodusSaidControllerProvider(_recipe).notifier);

  Future<CookRun> stored() async =>
      (await harness.cook.storedRun('recipe-t1'))!;

  test('the run starts with its rest on the shopping list', () async {
    final run = await stored();
    expect(run.lineOf('l-rest')?.settlement, isA<LineShopping>());
    expect(run.shoppingCount, 1);
  });

  test('P43, P2: "Nicht wiegen" leaves no rest to buy', () async {
    expect(await said().leaveOut(controller, 'l', notWeighed: true), isTrue);
    await harness.settle();

    final run = await stored();
    expect(run.lineOf('l-rest'), isNull);
    expect(run.shoppingCount, 0);
    expect(run.lineOf('l')!.amount, isNull);
    expect(run.isNotWeighed('l'), isTrue);
  });

  test('P43, P2: "Weglassen" leaves no rest to buy', () async {
    expect(await said().leaveOut(controller, 'l'), isTrue);
    await harness.settle();

    final run = await stored();
    expect(run.lineOf('l')!.settlement, isA<LineIgnored>());
    expect(run.lineOf('l-rest'), isNull);
    expect(run.shoppingCount, 0);
  });

  test('P43, P2: "Doch dazugeben" after "Weglassen" brings the whole amount '
      'back, with no rest', () async {
    await said().leaveOut(controller, 'l');
    await harness.settle();
    final line = (await stored()).lineOf('l')!;
    final removed = said().before(line);
    expect(removed, isNotNull);

    expect(await controller.undoRemove(removed!), isTrue);
    await harness.settle();

    final run = await stored();
    expect(run.lineOf('l')!.settlement, isNot(isA<LineIgnored>()));
    expect(run.lineOf('l')!.amount, isNull);
    expect(run.lineOf('l-rest'), isNull);
    expect(run.shoppingCount, 0);
  });
}
