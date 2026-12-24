// LK6: a line of the last cooking keeps the line of the Original it belongs
// to (`original`, from `run.originalOf`) and the food it was swapped to
// (`swappedTo`, from `run.swapOf`). Both are empty without them.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import 'last_cook_harness.dart';

CookRun _with(
  CookRun run, {
  String? versionId,
  Map<String, String> swaps = const {},
  Map<String, String?> originals = const {},
}) => CookRun(
  id: run.id,
  kind: run.kind,
  step: run.step,
  recipeId: run.recipeId,
  name: run.name,
  imageAssetId: run.imageAssetId,
  imageUrl: run.imageUrl,
  basePortions: run.basePortions,
  portions: run.portions,
  steps: run.steps,
  startedBy: run.startedBy,
  startedByName: run.startedByName,
  startedAt: run.startedAt,
  lines: run.lines,
  pots: run.pots,
  withGuide: run.withGuide,
  guideStep: run.guideStep,
  timers: run.timers,
  meals: run.meals,
  toCookbook: run.toCookbook,
  droppedItemIds: run.droppedItemIds,
  versionId: versionId,
  swaps: swaps,
  originals: originals,
);

LineAssigned _took(String itemId) =>
    LineAssigned([ItemTake(itemId: itemId, amount: 100)]);

void main() {
  late LastCookHarness h;

  setUp(() async {
    h = await LastCookHarness.open();
  });

  Future<Map<String, ({String? original, String? swappedTo})>> kept(
    CookRun run,
  ) async {
    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 4,
        foods: const [
          Food('i-kohl', 'Chinakohl', kcal: 100),
          Food('i-reis', 'Reis', kcal: 100),
          Food('i-lauch', 'Lauch', kcal: 100),
        ],
      ),
    ]);
    final last = (await h.own(run.recipeId!, run.versionId))!;
    return {
      for (final line in last.lines)
        line.text: (original: line.original, swappedTo: line.swappedTo),
    };
  }

  CookRun version({
    Map<String, String> swaps = const {},
    Map<String, String?> originals = const {},
  }) => _with(
    recipeRun(
      lines: [
        textLine('l1', '800 g Spitzkohl', settlement: _took('i-kohl')),
        textLine('l2', '200 g Reis', settlement: _took('i-reis')),
        textLine(
          'l3',
          '1 Stange Lauch',
          origin: CookLineOrigin.added,
          settlement: _took('i-lauch'),
        ),
      ],
    ),
    versionId: 'scharf',
    swaps: swaps,
    originals: originals,
  );

  test('LK6: a swapped line keeps the food it was swapped to', () async {
    final lines = await kept(version(swaps: const {'l1': 'Chinakohl'}));

    expect(lines['800 g Spitzkohl']!.swappedTo, 'Chinakohl');
    expect(lines['200 g Reis']!.swappedTo, isNull);
    expect(lines['1 Stange Lauch']!.swappedTo, isNull);
  });

  test('LK6: a line of a version keeps the Original line it comes from, '
      'an added line none', () async {
    final lines = await kept(
      version(originals: const {'l1': '800 g Weißkohl', 'l2': '200 g Reis'}),
    );

    expect(lines['800 g Spitzkohl']!.original, '800 g Weißkohl');
    expect(lines['200 g Reis']!.original, '200 g Reis');
    expect(lines['1 Stange Lauch']!.original, isNull);
  });

  test('LK6: both together on one line', () async {
    final lines = await kept(
      version(
        originals: const {'l1': '800 g Weißkohl'},
        swaps: const {'l1': 'Chinakohl'},
      ),
    );

    expect(lines['800 g Spitzkohl']!.original, '800 g Weißkohl');
    expect(lines['800 g Spitzkohl']!.swappedTo, 'Chinakohl');
  });

  test('LK6: without swaps and originals both are empty', () async {
    final lines = await kept(version());

    for (final line in lines.values) {
      expect(line.original, isNull);
      expect(line.swappedTo, isNull);
    }
  });

  test('LK6: a cooking of the Original has its recipe line as the Original '
      'line (run.originalOf)', () async {
    final run = _with(
      recipeRun(
        lines: [
          textLine('l1', '800 g Spitzkohl', settlement: _took('i-kohl')),
          textLine(
            'l3',
            '1 Stange Lauch',
            origin: CookLineOrigin.added,
            settlement: _took('i-lauch'),
          ),
        ],
      ),
      swaps: const {'l1': 'Chinakohl'},
    );

    final lines = await kept(run);

    expect(lines['800 g Spitzkohl']!.original, run.originalOf('l1'));
    expect(lines['800 g Spitzkohl']!.original, '800 g Spitzkohl');
    expect(lines['800 g Spitzkohl']!.swappedTo, 'Chinakohl');
    expect(lines['1 Stange Lauch']!.original, isNull);
  });

  test('LK6: original and swapped_to are stored under their keys', () async {
    final run = version(
      originals: const {'l1': '800 g Weißkohl'},
      swaps: const {'l1': 'Chinakohl'},
    );
    await kept(run);

    final line = (await h.own('linsensuppe', 'scharf'))!.lines.first.toJson();

    expect(line['original'], '800 g Weißkohl');
    expect(line['swapped_to'], 'Chinakohl');
  });
}
