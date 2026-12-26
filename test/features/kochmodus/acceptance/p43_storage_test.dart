import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/no_last_cook.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';
import '../application/cook_services_harness.dart';
import '../kochmodus_fixtures.dart' show assigned, stockItem;
import 'acceptance_harness.dart';
import 'p43_harness.dart' show takenItemIds;
import 'storage_harness.dart';

// P43 and P29: a line that "Nicht wiegen" gave its estimated food is stored as
// an assigned line (its take is a food that this cooking added) and is also in
// the field `not_weighed`; no new field. A line without an estimate (on its
// way, offline, failed) is stored as before: left out, in `not_weighed`.
//
// The fixtures write the document as the new app does, field by field
// (`seedVersioned`), because the run cannot hold the state yet that the
// criterion asks for. The Firestore rules are not run here: the fake does not
// enforce them (the rules file allows `not_weighed` as any list of up to 500).

const _estimate = ItemTake(itemId: 'est', amount: 30);

// "2 TL Paprikapulver" with its estimated food `est`, made by this cooking.
CookRunLine _estimated() => textLine(
  'line-0',
  '2 TL Paprikapulver',
  settlement: LineAssigned(const [_estimate]),
).copyWith(addedItemIds: const ['est']);

CookRun _run({CookRunLine? line}) => buildCookRun(
  lines: [line ?? _estimated(), textLine('line-1', '200 g Reis')],
);

Future<CookRun> _seed(CookHarness household, {CookRun? run}) async {
  final seeded = run ?? _run();
  await seedVersioned(
    household,
    seeded,
    versionId: 'v-1',
    notWeighed: const ['line-0'],
    generation: 'g1',
  );
  final read = (await household.runs.load(seeded.id))!;
  // The line is in `not_weighed`, whatever its settlement.
  expect(read.isNotWeighed('line-0'), isTrue, reason: 'the stored list');
  return read;
}

void main() {
  late CookHarness household;

  setUp(() async => household = await CookHarness.open());

  group('P43: an estimated line in the list of not weighed lines', () {
    test('P43: a line with its estimated food and its id in `not_weighed` is '
        '"nicht gewogen" and stays an assigned line', () async {
      final read = await _seed(household);

      expect(read.isNotWeighed('line-0'), isTrue);
      expect(read.notWeighed, {'line-0'});
      expect(
        read.lineOf('line-0')!.settlement,
        LineAssigned(const [_estimate]),
      );
      expect(read.lineOf('line-0')!.addedItemIds, ['est']);
      expect(read.isNotWeighed('line-1'), isFalse);
    });

    test('P43: the same when the new app watches all runs', () async {
      await _seed(household);

      final runs = await household.runs.watchAll().first;

      expect(runs.single.isNotWeighed('line-0'), isTrue);
    });

    test('P43: no new field: the stored payload has only the keys of 3.11.1 '
        'and the document only the plaintext fields of today', () async {
      final run = await _seed(household);

      final payload = await storedPayload(household, run.id);
      expectKeysOf3111(payload);
      final line = (payload['lines'] as List<dynamic>).first as Map;
      expect((line['settlement'] as Map)['type'], 'assigned');
      final raw = (await rawRun(household, run.id))!;
      expect(raw['not_weighed'], ['line-0']);
      expect(raw.keys.toSet().difference(fieldsOf3111), {
        'version_id',
        'not_weighed',
      });
    });

    test('P43: a change of the new app keeps the id in `not_weighed` and the '
        'payload readable for 3.11.1', () async {
      final run = await _seed(household);

      await household.runs.mutate(run.id, (run) => run.copyWith(portions: 6));
      await household.runs.pending;

      final raw = (await rawRun(household, run.id))!;
      expect(raw['not_weighed'], ['line-0']);
      expectKeysOf3111(await storedPayload(household, run.id));
      expect(
        (await household.runs.load(run.id))!.isNotWeighed('line-0'),
        isTrue,
      );
    });

    test('P29: an update as 3.11.1 sends it (only the payload) keeps the '
        'estimated line "nicht gewogen"', () async {
      final run = await _seed(household);
      final payload = await storedPayload(household, run.id);

      await updateLike3111(household, run.id, {...payload, 'portions': 8});

      final read = (await household.runs.load(run.id))!;
      expect(read.portions, 8);
      expect(read.isNotWeighed('line-0'), isTrue);
      expect((await rawRun(household, run.id))!['not_weighed'], ['line-0']);
    });

    test('P29: 3.11.1 answers the line "Hab ich" with a pick from the Vorrat '
        '(the estimate stays in the line as a stale added food): the new app '
        'reads "nicht gewogen" with that food (P28, 2026-12-26)', () async {
      final run = await _seed(household);
      final payload = await storedPayload(household, run.id);
      final lines = [
        for (final line in payload['lines'] as List<dynamic>)
          if ((line as Map<String, dynamic>)['id'] == 'line-0')
            {...line, 'settlement': assignedByOldApp.toJson()}
          else
            line,
      ];

      await updateLike3111(household, run.id, {...payload, 'lines': lines});

      final read = (await household.runs.load(run.id))!;
      expect(read.lineOf('line-0')!.settlement, assignedByOldApp);
      expect(read.isNotWeighed('line-0'), isTrue);
    });

    test('P29: 3.11.1 picks a food for a line that had no estimate yet '
        '(left out, in `not_weighed`): the new app reads "nicht gewogen" with '
        'that food (P28, 2026-12-26)', () async {
      final waiting = _run(
        line: textLine(
          'line-0',
          '2 TL Paprikapulver',
          settlement: const LineIgnored(),
        ),
      );
      final run = await _seed(household, run: waiting);
      expect(run.isNotWeighed('line-0'), isTrue);
      final payload = await storedPayload(household, run.id);
      final lines = [
        for (final line in payload['lines'] as List<dynamic>)
          if ((line as Map<String, dynamic>)['id'] == 'line-0')
            {...line, 'settlement': assignedByOldApp.toJson()}
          else
            line,
      ];

      await updateLike3111(household, run.id, {...payload, 'lines': lines});

      final read = (await household.runs.load(run.id))!;
      expect(read.isNotWeighed('line-0'), isTrue);
      expect(read.lineOf('line-0')!.settlement, assignedByOldApp);
    });
  });

  group('P43, P28: what an answer does to an estimated line', () {
    test('P28: weighing 5 g in a step: the line counts with 5 g, no longer '
        '"nicht gewogen"', () async {
      final read = await _seed(household);

      final changed = read.weigh('line-0', 5);

      expect(changed.lineOf('line-0')!.weighed, 5);
      expect(changed.isNotWeighed('line-0'), isFalse);
      expect(changed.lineOf('line-0')!.settlement, isNot(isA<LineIgnored>()));
    });

    test('P28, P43: weighing 90 g in a step puts the weight on the estimated '
        'food: it counts with 90 g, no longer "nicht gewogen", no Vorrat '
        'item', () async {
      final read = await _seed(household);

      final changed = read.weigh('line-0', 90);

      final line = changed.lineOf('line-0')!;
      expect(line.weighed, 90);
      expect(changed.isNotWeighed('line-0'), isFalse);
      expect(takenItemIds(line), ['est'], reason: 'the estimated food stays');
    });

    test('P28: "Austauschen" with a pick: swapped, counts, no longer "nicht '
        'gewogen"', () async {
      final read = await _seed(household);

      final changed = read.withTakes('line-0', const [
        ItemTake(itemId: 'paprika-edelsuess', amount: 6),
      ]);

      expect(changed.isNotWeighed('line-0'), isFalse);
      expect(changed.notWeighed, isEmpty);
    });

    test('P12: "Auswahl zurücknehmen": the line is open, not "nicht '
        'gewogen"', () async {
      final read = await _seed(household);

      final changed = read.withTakes('line-0', const []);

      expect(changed.lineOf('line-0')!.settlement, const LineOpen());
      expect(changed.isNotWeighed('line-0'), isFalse);
    });

    test(
      'P2: "Weglassen": the line is left out, not "nicht gewogen"',
      () async {
        final read = await _seed(household);

        final changed = read.settle('line-0', const LineIgnored());

        expect(changed.lineOf('line-0')!.settlement, const LineIgnored());
        expect(changed.isNotWeighed('line-0'), isFalse);
      },
    );

    test('P43: undo of "Weglassen" brings the estimated line back, "nicht '
        'gewogen"', () async {
      final read = await _seed(household);
      final before = read.lineOf('line-0')!;

      final undone = read
          .settle('line-0', const LineIgnored())
          .restoreLine(
            before,
            index: 0,
            notWeighed: read.isNotWeighed('line-0'),
            swappedTo: null,
          );

      expect(undone.lineOf('line-0'), before);
      expect(undone.isNotWeighed('line-0'), isTrue);
      expect(undone, read);
    });

    test('P43: undo of "Auswahl zurücknehmen" brings the estimated line '
        'back, "nicht gewogen"', () async {
      final read = await _seed(household);
      final before = read.lineOf('line-0')!;

      final undone = read
          .withTakes('line-0', const [])
          .restoreLine(before, index: 0, notWeighed: true, swappedTo: null);

      expect(undone.lineOf('line-0'), before);
      expect(undone.isNotWeighed('line-0'), isTrue);
    });

    test('P43: removing the estimated line and undo: "nicht gewogen" again, '
        'its food is not dropped for good', () async {
      final read = await _seed(household);
      final before = read.lineOf('line-0')!;

      final removed = read.removeLine('line-0');
      final undone = removed.restoreLine(
        before,
        index: 0,
        notWeighed: true,
        swappedTo: null,
      );

      expect(removed.notWeighed, isEmpty);
      expect(undone.isNotWeighed('line-0'), isTrue);
      expect(undone.droppedItemIds, isEmpty);
    });
  });

  group('P43: the finished meal', () {
    // 30 g of the estimated food `est` at 400 kcal per 100 g are 120 kcal.
    const nutrition = GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 400,
      per100Protein: 1,
      per100Carbs: 90,
      per100Fat: 1,
    );

    Future<double> mealKcal({required bool withEstimate}) async {
      final harness = await CookHarness.open();
      await harness.stock([
        stockItem('rice', 800),
        stockItem('est', 30, nutrition: nutrition),
      ]);
      final service = CookRunFinishService(
        runs: harness.runs,
        inventory: harness.inventory,
        meals: harness.meals,
        templates: FakePreparedMealTemplateRepository(),
        clock: () => DateTime.utc(2026, 12, 25, 12),
        lastCook: noLastCook(),
        utensils: FakeKitchenUtensilRepository(),
      );
      await harness.start(
        buildCookRun(
          step: CookRunStep.portion,
          pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
          meals: const [
            CookMealDraft(
              potId: 'pot-a',
              name: 'Eintopf',
              count: 4,
              inPieces: false,
              grossWeight: 2400,
            ),
          ],
          lines: [
            textLine(
              'line-1',
              '300 g Reis',
              settlement: assigned({'rice': 300}),
            ),
            if (withEstimate) _estimated(),
          ],
        ),
      );
      await service.finish('recipe-t1');
      await harness.settle();
      final meal = (await harness.storedMeal(
        '${buildCookRun().cookingId}-pot-a',
      ))!;
      return meal.totalKcal;
    }

    test(
      'P43: the estimate counts in the values of the finished meal',
      () async {
        final without = await mealKcal(withEstimate: false);
        final with_ = await mealKcal(withEstimate: true);

        expect(with_ - without, closeTo(120, 0.5));
      },
    );
  });
}
