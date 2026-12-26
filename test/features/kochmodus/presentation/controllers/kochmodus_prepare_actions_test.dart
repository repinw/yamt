import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_prepare_actions.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';
import 'kochmodus_controller_harness.dart';

// The actions only "Vorbereiten" has (P2, P5, P12, P28).
const _recipe = KochmodusTarget.recipe(recipeId: 't1');

void main() {
  late KochmodusHarness harness;

  setUp(() async {
    harness = await KochmodusHarness.open();
    await harness.stock([stockItem('hack', 1000).copyWith(name: 'Hack')]);
  });

  Future<CookRun> stored() async =>
      (await harness.cook.storedRun('recipe-t1'))!;

  // Without an estimate (the page has no server here) the line is stored as
  // before the estimate (P43): left out and marked.
  test('P28 (changed 2026-12-26, "abziehen"): notWeigh keeps the pick and '
      'takes the need from it, drops the weight, marks the line', () async {
    await harness.cook.start(
      buildCookRun(
        lines: [
          textLine('a', '500 g Hack', settlement: assigned({'hack': 500})),
        ],
      ),
    );
    final controller = await harness.openPage(_recipe);

    expect(await controller.notWeigh('a'), isTrue);
    await harness.settle();

    final run = await stored();
    expect(run.lineOf('a')!.settlement, assigned({'hack': 500}));
    expect(run.isNotWeighed('a'), isTrue);
    expect(run.reservations, {'hack': 500});
  });

  test('P12: unpick opens the line with the recipe name and amount and '
      'releases what it held', () async {
    await harness.cook.start(
      buildCookRun(
        lines: [
          textLine(
            'a',
            '500 g Hack',
            settlement: assigned({'hack': 400}),
            amount: 400,
            weighed: 400,
          ),
        ],
      ).withSwap('a', 'Rindfleisch'),
    );
    final controller = await harness.openPage(_recipe);

    expect(await controller.unpick('a'), isTrue);
    await harness.settle();

    final run = await stored();
    final line = run.lineOf('a')!;
    expect(line.settlement, const LineOpen());
    expect(line.amount, isNull);
    expect(line.weighed, isNull);
    expect(run.swapOf('a'), isNull);
    expect(run.reservations, isEmpty);
  });

  test(
    'P12: unpick takes back the rest that "Kaufen" put on the list',
    () async {
      await harness.cook.start(
        buildCookRun(
          lines: [
            textLine('a', '500 g Hack', settlement: assigned({'hack': 300})),
            textLine(
              cookRestLineId('a'),
              '200 g Hack',
              settlement: const LineShopping(),
            ),
          ],
        ),
      );
      final controller = await harness.openPage(_recipe);

      await controller.unpick('a');
      await harness.settle();

      final run = await stored();
      expect(run.lineOf(cookRestLineId('a')), isNull);
      expect(run.lineOf('a')!.settlement, const LineOpen());
    },
  );

  test('P5: addLines adds one open line each, in order, and returns their '
      'ids; "Salz" starts open like any line (P43)', () async {
    await harness.cook.start(buildCookRun(lines: [cookLine('a')]));
    final controller = await harness.openPage(_recipe);

    final ids = await controller.addLines(['Zimt', 'Salz']);
    await harness.settle();

    final run = await stored();
    expect(ids, hasLength(2));
    expect([for (final line in run.lines.skip(1)) line.text], ['Zimt', 'Salz']);
    expect(run.lineOf(ids![0])!.settlement, const LineOpen());
    expect(run.lineOf(ids[0])!.origin, CookLineOrigin.added);
    expect(run.lineOf(ids[1])!.settlement, const LineOpen());
    expect(run.isNotWeighed(ids[1]), isFalse);
  });

  test('P5: mergeLines replaces the lines with the one typed text', () async {
    await harness.cook.start(buildCookRun(lines: [cookLine('a')]));
    final controller = await harness.openPage(_recipe);
    final ids = (await controller.addLines(['Zimt', 'Nelken']))!;

    expect(await controller.mergeLines(ids, 'Zimt, Nelken'), isTrue);
    await harness.settle();

    final run = await stored();
    expect([for (final line in run.lines.skip(1)) line.text], ['Zimt, Nelken']);
    expect(run.lineOf(ids[0]), isNull);
  });
}
