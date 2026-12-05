import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';
import 'kochmodus_controller_harness.dart';

const _recipe = KochmodusTarget.recipe(recipeId: 't1');

// "400 g Tomaten" belongs to step 1, "2 EL Tomatenmark" to the current step.
CookRun _run({String tomatoText = '400 g Tomaten'}) => buildCookRun(
  step: CookRunStep.cook,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  lines: [
    textLine('tomato', tomatoText, settlement: assigned({'tomato': 400})),
    textLine('paste', '2 EL Tomatenmark', settlement: assigned({'paste': 30})),
  ],
);

void main() {
  late KochmodusHarness harness;

  setUp(() async {
    harness = await KochmodusHarness.open();
    await harness.stock([
      stockItem('tomato', 2000).copyWith(name: 'Tomaten'),
      stockItem('paste', 500).copyWith(name: 'Tomatenmark'),
    ]);
  });

  Future<void> sayIn(
    String said,
    Set<String> stepLineIds, {
    String tomatoText = '400 g Tomaten',
  }) async {
    await harness.cook.start(_run(tomatoText: tomatoText));
    final controller = await harness.openPage(_recipe);
    await harness.container
        .read(kochmodusSaidControllerProvider(_recipe).notifier)
        .take(
          controller,
          said,
          items: harness.view(_recipe)!.items,
          localeCode: 'de',
          stepLineIds: stepLineIds,
        );
    await harness.settle();
  }

  Future<CookRun?> stored() => harness.cook.storedRun('recipe-t1');

  test(
    'a whole-name line of another step that does not count in the '
    'measure does not block: "3 EL Tomaten" makes Tomatenmark 3 EL',
    () async {
      await sayIn('3 EL Tomaten', {'paste'});

      final run = await stored();
      expect(run!.lines, hasLength(2));
      expect(run.lineOf('paste')!.amount, 3);
      expect(run.lineOf('tomato')!.amount, isNull);
      expect(run.lineOf('tomato')!.weighed, isNull);
    },
  );

  test('a whole-name line of the current step that does not count in the '
      'measure blocks: nothing replaced, a new line', () async {
    await sayIn('3 EL Tomaten', {'tomato', 'paste'});

    final run = await stored();
    expect(run!.lineOf('paste')!.amount, isNull);
    expect(run.lineOf('tomato')!.amount, isNull);
    expect(run.lines, hasLength(3));
    expect(run.lines.last.text, '3 EL Tomaten');
    expect(run.lines.last.origin, CookLineOrigin.cooking);
  });

  test('a whole-name line that counts in the measure wins', () async {
    await sayIn('3 EL Tomaten', {'paste'}, tomatoText: '2 EL Tomaten');

    final run = await stored();
    expect(run!.lines, hasLength(2));
    expect(run.lineOf('tomato')!.amount, 3);
    expect(run.lineOf('paste')!.amount, isNull);
  });
}
