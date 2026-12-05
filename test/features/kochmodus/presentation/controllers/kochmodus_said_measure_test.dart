import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_said_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';
import 'kochmodus_controller_harness.dart';

const _recipe = KochmodusTarget.recipe(recipeId: 't1');

CookRun _run() => buildCookRun(
  step: CookRunStep.cook,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  lines: [
    textLine('mayo', '2 EL Mayonnaise', settlement: assigned({'mayo': 30})),
    textLine('salt', '1 TL Salz', settlement: assigned({'salt': 5})),
  ],
);

Map<String, int> _takesOf(CookRun? run, String lineId) => {
  for (final take in (run!.lineOf(lineId)!.settlement as LineAssigned).takes)
    take.itemId: take.amount,
};

void main() {
  late KochmodusHarness harness;

  setUp(() async {
    harness = await KochmodusHarness.open();
    await harness.stock([
      stockItem('mayo', 400).copyWith(name: 'Mayonnaise'),
      stockItem('salt', 500).copyWith(name: 'Salz'),
    ]);
  });

  Future<KochmodusController> open() async {
    await harness.cook.start(_run());
    return await harness.openPage(_recipe);
  }

  Future<CookRun?> stored() => harness.cook.storedRun('recipe-t1');

  KochmodusView view() => harness.view(_recipe)!;

  Future<KochmodusSaid?> say(
    KochmodusController controller,
    String said,
  ) async {
    final taken = await harness.container
        .read(kochmodusSaidControllerProvider(_recipe).notifier)
        .take(controller, said, items: view().items, localeCode: 'de');
    await harness.settle();
    return taken;
  }

  Future<bool> undoLast(KochmodusController controller) => harness.container
      .read(kochmodusSaidControllerProvider(_recipe).notifier)
      .undoLast(controller);

  test('an amount in the measure of the line replaces the amount and adds no '
      'line', () async {
    final controller = await open();

    final taken = await say(controller, '3 EL Mayonnaise');

    expect(taken?.lineId, 'mayo');
    final run = await stored();
    expect(run!.lines, hasLength(2));
    expect(run.lineOf('mayo')!.amount, 3);
    expect(run.lineOf('mayo')!.weighed, isNull);
    expect(_takesOf(run, 'mayo'), {'mayo': 45});
  });

  test('a second amount replaces the first, it does not add up', () async {
    final controller = await open();

    await say(controller, '3 EL Mayonnaise');
    await say(controller, '1 EL Mayonnaise');

    final run = await stored();
    expect(run!.lines, hasLength(2));
    expect(run.lineOf('mayo')!.amount, 1);
    expect(_takesOf(run, 'mayo'), {'mayo': 15});
  });

  test(
    '"nein" restores the amount of the recipe and what the line took',
    () async {
      final controller = await open();
      await say(controller, '3 EL Mayonnaise');

      expect(await undoLast(controller), isTrue);
      await harness.settle();

      final run = await stored();
      expect(run!.lines, hasLength(2));
      expect(run.lineOf('mayo')!.amount, isNull);
      expect(_takesOf(run, 'mayo'), {'mayo': 30});
      final need = view().lines.firstWhere((line) => line.id == 'mayo').need;
      expect(need?.amount, 2);
      expect(need?.countMeasureLabel, 'EL');
    },
  );

  test('"nein" after a second amount restores the first one', () async {
    final controller = await open();
    await say(controller, '3 EL Mayonnaise');
    await say(controller, '1 EL Mayonnaise');

    await undoLast(controller);
    await harness.settle();

    final run = await stored();
    expect(run!.lineOf('mayo')!.amount, 3);
    expect(_takesOf(run, 'mayo'), {'mayo': 45});
  });

  test('an amount in another measure than the line counts in becomes a new '
      'line', () async {
    final controller = await open();

    final taken = await say(controller, '3 TL Mayonnaise');

    expect(taken?.before, isNull);
    final run = await stored();
    expect(run!.lines.map((line) => line.text), [
      '2 EL Mayonnaise',
      '1 TL Salz',
      '3 TL Mayonnaise',
    ]);
    expect(run.lineOf('mayo')!.amount, isNull);
    expect(run.lines.last.origin, CookLineOrigin.cooking);
  });

  test(
    'an amount in the measure of a food no line has becomes a new line',
    () async {
      final controller = await open();

      await say(controller, '2 EL Honig');

      final run = await stored();
      expect(run!.lines.last.text, '2 EL Honig');
      expect(run.lines, hasLength(3));
    },
  );

  test('a weight in grams for a line in spoons still weighs it', () async {
    final controller = await open();

    await say(controller, '40 g Mayonnaise');

    final run = await stored();
    expect(run!.lines, hasLength(2));
    expect(run.lineOf('mayo')!.weighed, 40);
    expect(run.lineOf('mayo')!.amount, isNull);
  });

  test('an amount spelled "Esslöffel" replaces the amount of an "EL" '
      'line', () async {
    final controller = await open();

    final taken = await say(controller, '3 Esslöffel Mayonnaise');

    expect(taken?.lineId, 'mayo');
    final run = await stored();
    expect(run!.lines, hasLength(2));
    expect(run.lineOf('mayo')!.amount, 3);
  });

  test('the line view says "replaced" only while the own amount differs '
      'from the recipe', () async {
    final controller = await open();
    bool replaced() =>
        view().lines.firstWhere((line) => line.id == 'mayo').replaced;
    expect(replaced(), isFalse);

    await say(controller, '3 EL Mayonnaise');
    expect(replaced(), isTrue);

    await say(controller, '2 EL Mayonnaise');
    expect(replaced(), isFalse);
  });

  test('"nein" restores the amount for the portions it was made for', () async {
    // 3 EL were said at 2 portions; the cook then raised the run to 4.
    await harness.cook.start(
      buildCookRun(
        step: CookRunStep.cook,
        pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
        lines: [
          textLine(
            'mayo',
            '2 EL Mayonnaise',
            settlement: assigned({'mayo': 90}),
            amount: 3,
            amountPortions: 2,
          ),
        ],
      ),
    );
    final controller = await harness.openPage(_recipe);
    int? shown() =>
        view().lines.firstWhere((line) => line.id == 'mayo').need?.amount;
    expect(shown(), 6);

    await say(controller, '4 EL Mayonnaise');
    expect(shown(), 4);
    await undoLast(controller);
    await harness.settle();

    final line = (await stored())!.lineOf('mayo')!;
    expect(line.amount, 3);
    expect(line.amountPortions, 2);
    expect(shown(), 6);
  });

  group('a short said word', () {
    Future<KochmodusSaid?> sayShort(
      KochmodusController controller,
      String said, {
      Set<String> stepLineIds = const {'mayo'},
    }) async {
      final taken = await harness.container
          .read(kochmodusSaidControllerProvider(_recipe).notifier)
          .take(
            controller,
            said,
            items: view().items,
            localeCode: 'de',
            stepLineIds: stepLineIds,
          );
      await harness.settle();
      return taken;
    }

    for (final said in ['3 EL Mayo', '3 EL mayo', '3 EL MAYO']) {
      test('"$said" replaces the amount of the line of the step', () async {
        final controller = await open();

        final taken = await sayShort(controller, said);

        expect(taken?.lineId, 'mayo');
        final run = await stored();
        expect(run!.lines, hasLength(2));
        expect(run.lineOf('mayo')!.amount, 3);
        expect(_takesOf(run, 'mayo'), {'mayo': 45});
      });
    }

    test('"nein" restores the amount of the recipe', () async {
      final controller = await open();
      await sayShort(controller, '3 EL Mayo');

      await undoLast(controller);
      await harness.settle();

      final run = await stored();
      expect(run!.lineOf('mayo')!.amount, isNull);
      expect(_takesOf(run, 'mayo'), {'mayo': 30});
    });

    test('with no lines of the step it becomes a new line', () async {
      final controller = await open();

      final taken = await sayShort(
        controller,
        '3 EL Mayo',
        stepLineIds: const {},
      );

      expect(taken?.before, isNull);
      final run = await stored();
      expect(run!.lines.last.text, '3 EL Mayo');
      expect(run.lineOf('mayo')!.amount, isNull);
      expect(run.lines, hasLength(3));
    });

    test('the default is no lines of the step: a new line', () async {
      final controller = await open();

      final taken = await harness.container
          .read(kochmodusSaidControllerProvider(_recipe).notifier)
          .take(controller, '3 EL Mayo', items: view().items, localeCode: 'de');
      await harness.settle();

      expect(taken?.before, isNull);
      expect((await stored())!.lines, hasLength(3));
    });

    test('a line that is not one of the step stays', () async {
      final controller = await open();

      await sayShort(controller, '3 EL Mayo', stepLineIds: const {'salt'});

      final run = await stored();
      expect(run!.lineOf('mayo')!.amount, isNull);
      expect(run.lines.last.text, '3 EL Mayo');
    });

    test('a weight "Mayo 30 g" is not matched by the beginning', () async {
      final controller = await open();

      final taken = await sayShort(controller, 'Mayo 30 g');

      expect(taken?.before, isNull);
      final run = await stored();
      expect(run!.lineOf('mayo')!.weighed, isNull);
      expect(run.lineOf('mayo')!.amount, isNull);
      expect(run.lines.last.text, 'Mayo 30 g');
    });

    test('a line that is not assigned is not found', () async {
      await harness.cook.start(
        buildCookRun(
          step: CookRunStep.cook,
          pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
          lines: [textLine('mayo', '2 EL Mayonnaise')],
        ),
      );
      final controller = await harness.openPage(_recipe);

      await sayShort(controller, '3 EL Mayo');

      final run = await stored();
      expect(run!.lineOf('mayo')!.amount, isNull);
      expect(run.lines.last.text, '3 EL Mayo');
    });
  });
}
