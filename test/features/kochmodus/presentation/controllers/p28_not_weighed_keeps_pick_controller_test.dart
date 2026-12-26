import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_cooking_edit_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_prepare_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';
import 'kochmodus_controller_harness.dart';

// P28 (user 2026-12-26, "abziehen"): "Nicht wiegen" on a line that already
// has a food the cook chose keeps it and takes the line's need from it. The
// stored cooking after each answer of the controller.

const _recipe = KochmodusTarget.recipe(recipeId: 't1');

CookRun _run(String text, Map<String, int> takes, {int? weighed}) =>
    buildCookRun(
      portions: 2,
      basePortions: 2,
      step: CookRunStep.cook,
      pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
      steps: const ['Alles zugeben.'],
      lines: [
        textLine('a', text, settlement: assigned(takes), weighed: weighed),
      ],
    );

int _take(CookRun run, [String id = 'jar']) =>
    (run.lineOf('a')!.settlement as LineAssigned).takes
        .where((take) => take.itemId == id)
        .fold(0, (sum, take) => sum + take.amount);

void main() {
  late KochmodusHarness harness;

  setUp(() async {
    harness = await KochmodusHarness.open();
  });

  Future<KochmodusController> open(CookRun run, {int jar = 100}) async {
    await harness.stock([
      stockItem('jar', jar).copyWith(name: 'Paprikapulver'),
    ]);
    await harness.cook.start(run);
    return await harness.openPage(_recipe);
  }

  Future<CookRun> stored() async =>
      (await harness.cook.storedRun('recipe-t1'))!;

  test('"6 g Paprikapulver" picked from my 100 g jar: the line keeps the jar '
      'and takes 6 g, "nicht gewogen"', () async {
    final controller = await open(_run('6 g Paprikapulver', {'jar': 6}));

    expect(await controller.notWeigh('a'), isTrue);
    await harness.settle();

    final run = await stored();
    expect(run.isNotWeighed('a'), isTrue);
    expect(run.lineOf('a')!.settlement, isA<LineAssigned>());
    expect(_take(run), 6);
    expect(run.reservations, {'jar': 6});
  });

  test('picked and weighed 5 g, then "Nicht wiegen": the weight goes, 6 g '
      'are taken', () async {
    final controller = await open(
      _run('6 g Paprikapulver', {'jar': 5}, weighed: 5),
    );

    await controller.notWeigh('a');
    await harness.settle();

    final run = await stored();
    expect(run.lineOf('a')!.weighed, isNull);
    expect(_take(run), 6);
    expect(run.isNotWeighed('a'), isTrue);
  });

  test('"Menge ändern" to 12 g and back: the line takes 12 g, then 6 g of '
      'the jar', () async {
    final controller = await open(_run('6 g Paprikapulver', {'jar': 6}));
    await controller.notWeigh('a');
    await harness.settle();

    await controller.setAmount('a', 12);
    await harness.settle();
    final doubled = await stored();
    await controller.setAmount('a', 6);
    await harness.settle();

    expect(_take(doubled), 12);
    expect(doubled.isNotWeighed('a'), isTrue);
    expect(_take(await stored()), 6);
  });

  test('the portions doubled and back: 12 g, then 6 g of the jar', () async {
    final controller = await open(_run('6 g Paprikapulver', {'jar': 6}));
    await controller.notWeigh('a');
    await harness.settle();

    Future<void> portions(int count) async {
      final provider = kochmodusCookingEditControllerProvider('recipe-t1');
      harness.container.listen(provider, (_, _) {});
      await harness.container.read(provider.future);
      harness.container
          .read(provider.notifier)
          .change(CookingPortionsChange(count));
      expect(await harness.container.read(provider.notifier).apply(), isTrue);
      await harness.settle();
    }

    await portions(4);
    final doubled = await stored();
    await portions(2);

    expect(_take(doubled), 12);
    expect(_take(await stored()), 6);
  });

  test('only 4 g of the jar free, 6 g needed: the line stays answered, not '
      'open, and takes 6 g', () async {
    final controller = await open(
      _run('6 g Paprikapulver', {'jar': 4}),
      jar: 4,
    );

    await controller.notWeigh('a');
    await harness.settle();

    final run = await stored();
    expect(run.lineOf('a')!.settlement, isA<LineAssigned>());
    expect(run.isNotWeighed('a'), isTrue);
    expect(_take(run), 6);
  });

  test('"Auswahl zurücknehmen" after it: the line is open, the jar is '
      'released, not "nicht gewogen"', () async {
    final controller = await open(_run('6 g Paprikapulver', {'jar': 6}));
    await controller.notWeigh('a');
    await harness.settle();

    expect(await controller.unpick('a'), isTrue);
    await harness.settle();

    final run = await stored();
    expect(run.lineOf('a')!.settlement, const LineOpen());
    expect(run.isNotWeighed('a'), isFalse);
    expect(run.reservations, isEmpty);
  });

  test('K41, K51: a step weight on such a line uses the kept pick without a '
      'question, also after the page was opened again', () async {
    final first = await open(_run('1 Prise Salz', {'jar': 1}));
    await first.notWeigh('a');
    await harness.settle();
    final reopened = await harness.openPage(_recipe);

    final said = await harness.container
        .read(kochmodusSaidControllerProvider(_recipe).notifier)
        .take(
          reopened,
          '5 g Salz',
          items: harness.view(_recipe)!.items,
          localeCode: 'de',
          stepLineIds: const {'a'},
        );
    await harness.settle();

    expect(said?.askGrams, isNull, reason: 'no question');
    final run = await stored();
    expect(run.lineOf('a')!.weighed, 5);
    expect(_take(run), 5);
    expect(run.isNotWeighed('a'), isFalse);
  });
}
