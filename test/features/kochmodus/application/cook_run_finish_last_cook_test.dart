// LK1 and LK5: "Fertig" records the last cooking, in the background.
//
// Seam named for the builder: CookRunFinishService takes
// `lastCook: RecipeLastCookService` and calls `record` once the meals are
// stored. A recipe records under `run.recipeId`, free cooking with "Ins
// Kochbuch" under `cookbook-<cookingId>`, free cooking without it nothing.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/recipes_exceptions.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart' show cookRunWith;
import '../../recipes/last_cook/last_cook_harness.dart'
    show LastCookHarness, ServerFirestore;
import '../kochmodus_fixtures.dart';
import 'cook_services_harness.dart';

final _now = DateTime.utc(2026, 12, 23, 12);

// Reads, when the last cooking is written, what the meals and the run look
// like then.
class _WatchingRepository extends RecipeLastCookRepository {
  new(LastCookHarness lastCooks, this._cook)
    : super(
        scope: (
          householdId: 'h1',
          firestore: lastCooks.firestore,
          cipher: lastCooks.cipher,
        ),
      );

  final CookHarness _cook;
  int? mealsAtSave;
  bool? runStillThereAtSave;

  @override
  Future<void> save(RecipeLastCook last) async {
    mealsAtSave = await _cook.mealCount();
    runStillThereAtSave = await _cook.storedRun('recipe-t1') != null;
    await super.save(last);
  }
}

// A repository whose writes fail, as when the server refuses.
class _RefusingRepository extends RecipeLastCookRepository {
  new(LastCookHarness lastCooks)
    : super(
        scope: (
          householdId: 'h1',
          firestore: lastCooks.firestore,
          cipher: lastCooks.cipher,
        ),
      );

  @override
  Future<void> save(RecipeLastCook last) => Future.error(StateError('refused'));
}

const _gross = CookMealDraft(
  potId: 'pot-a',
  name: 'Eintopf',
  count: 4,
  inPieces: false,
  grossWeight: 2400,
);

void main() {
  late CookHarness cook;
  late LastCookHarness lastCooks;

  setUp(() async {
    cook = await CookHarness.open();
    lastCooks = await LastCookHarness.open();
    await cook.stock([stockItem('rice', 800), stockItem('carrots', 500)]);
  });

  CookRunFinishService service([RecipeLastCookRepository? repository]) =>
      CookRunFinishService(
        runs: cook.runs,
        inventory: cook.inventory,
        meals: cook.meals,
        templates: cook.templates,
        clock: () => _now,
        lastCook: RecipeLastCookService(
          repository: repository ?? lastCooks.repository,
          clock: () => _now,
        ),
      );

  Future<void> finish([CookRunFinishService? by]) async {
    await (by ?? service()).finish('recipe-t1');
    await cook.settle();
    await lastCooks.settle();
  }

  CookRun recipeRun({String? versionId, int rice = 300}) {
    final run = buildCookRun(
      step: CookRunStep.portion,
      pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
      meals: const [_gross],
      lines: [
        textLine(
          'line-0',
          '300 g Reis',
          settlement: assigned({'rice': rice}),
          potId: 'pot-a',
        ),
      ],
    );
    return versionId == null ? run : cookRunWith(run, versionId: versionId);
  }

  CookRun freeCooking({required bool toCookbook}) =>
      freeRun([
        textLine(
          'line-0',
          '300 g Reis',
          settlement: assigned({'rice': 300}),
          potId: 'pot-a',
        ),
      ], pots: CookPotsChosen(pots: const [cookPotA], inCans: false)).copyWith(
        step: CookRunStep.portion,
        meals: const [_gross],
        toCookbook: toCookbook,
      );

  group('LK1: what is recorded', () {
    test('LK1: a recipe records under its recipe id', () async {
      final run = recipeRun();
      await cook.start(run);

      await finish();

      final last = await lastCooks.own('t1');
      expect(last, isNotNull);
      expect(last!.cookingId, run.cookingId);
      expect(
        [for (final meal in last.meals) meal.mealId],
        ['${run.cookingId}-pot-a'],
      );
      expect(last.meals.single.portions, 4);
    });

    test('LK1: a version records its own last cooking, the original\'s '
        'stays out', () async {
      await cook.start(recipeRun(versionId: 'scharf'));

      await finish();

      expect(await lastCooks.own('t1', 'scharf'), isNotNull);
      expect(await lastCooks.own('t1'), isNull);
    });

    test('LK1: every pot is in the record', () async {
      final run = buildCookRun(
        step: CookRunStep.portion,
        pots: CookPotsChosen(pots: const [cookPotA, cookPotB], inCans: false),
        meals: const [
          _gross,
          CookMealDraft(
            potId: 'pot-b',
            name: 'Suppe',
            count: 2,
            inPieces: false,
            grossWeight: 1600,
          ),
        ],
        lines: [
          textLine(
            'line-0',
            '300 g Reis',
            settlement: assigned({'rice': 300}),
            potId: 'pot-a',
          ),
          textLine(
            'line-1',
            '100 g Karotten',
            settlement: assigned({'carrots': 100}),
            potId: 'pot-b',
          ),
        ],
      );
      await cook.start(run);

      await finish();

      final last = (await lastCooks.own('t1'))!;
      expect(
        [for (final meal in last.meals) meal.mealId],
        ['${run.cookingId}-pot-a', '${run.cookingId}-pot-b'],
      );
      expect([for (final meal in last.meals) meal.portions], [4, 2]);
    });

    test('LK1: free cooking with "Ins Kochbuch" records under the new '
        'recipe', () async {
      final run = freeCooking(toCookbook: true);
      await cook.start(run);

      await finish();

      expect(await lastCooks.own('cookbook-${run.cookingId}'), isNotNull);
      expect(await lastCooks.documentCount(), 1);
    });

    test('LK1: free cooking without "Ins Kochbuch" records nothing', () async {
      await cook.start(freeCooking(toCookbook: false));

      await finish();

      expect(await lastCooks.documentCount(), 0);
    });

    test('LK1: a second cooking replaces the record of the first', () async {
      await cook.start(recipeRun());
      await finish();
      final first = (await lastCooks.own('t1'))!;
      cook.inventory.items = [
        for (final id in ['rice', 'carrots']) (await cook.storedItem(id))!,
      ];
      final later = cookRunStart.add(const Duration(days: 1));
      await cook.start(
        buildCookRun(
          step: CookRunStep.portion,
          startedAt: later,
          pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
          meals: const [_gross],
          lines: [
            textLine(
              'line-0',
              '100 g Reis',
              settlement: assigned({'rice': 100}),
              potId: 'pot-a',
            ),
          ],
        ),
      );

      await finish();

      final last = (await lastCooks.own('t1'))!;
      expect(last.cookingId, isNot(first.cookingId));
      expect(await lastCooks.documentCount(), 1);
    });
  });

  group('LK1: only a real finish records', () {
    test('LK1: the record is written when the meals are stored', () async {
      final watching = _WatchingRepository(lastCooks, cook);
      await cook.start(recipeRun());

      await finish(service(watching));

      expect(watching.mealsAtSave, 1, reason: 'the meal was stored first');
      expect(watching.runStillThereAtSave, isFalse);
    });

    test('LK1: a finish that throws records nothing', () async {
      await cook.start(recipeRun(rice: 900));

      await expectLater(service().finish('recipe-t1'), throwsA(anything));
      await cook.settle();
      await lastCooks.settle();

      expect(await cook.mealCount(), 0);
      expect(await lastCooks.documentCount(), 0);
    });

    test('LK1: a run that is gone records nothing', () async {
      await expectLater(
        service().finish('recipe-t1'),
        throwsA(isA<CookRunGoneException>()),
      );
      await lastCooks.settle();

      expect(await lastCooks.documentCount(), 0);
    });

    test('LK1: a Kochbuch recipe that is not saved records nothing', () async {
      cook.templates = FakePreparedMealTemplateRepository()..failWrites = true;
      final run = freeCooking(toCookbook: true);
      await cook.start(run);

      await expectLater(service().finish('recipe-t1'), throwsStateError);
      await cook.settle();
      await lastCooks.settle();

      expect(await lastCooks.documentCount(), 0);
    });
  });

  group('LK5: never fails or delays "Fertig"', () {
    test('LK5: a record that fails does not fail the finish', () async {
      await cook.start(recipeRun());

      final summary = await service(_RefusingRepository(lastCooks))
          .finish('recipe-t1');
      await cook.settle();

      expect(summary.meals, hasLength(1));
      expect(await cook.mealCount(), 1);
      expect((await cook.storedItem('rice'))!.currentAmount, 500);
      expect(await cook.storedRun('recipe-t1'), isNull);
    });

    test('LK5: no network: "Fertig" ends at once, the record is sent '
        'later', () async {
      final server = ServerFirestore()..gate = Completer<void>();
      lastCooks = await LastCookHarness.open(firestore: server);
      await cook.start(recipeRun());

      await service()
          .finish('recipe-t1')
          .timeout(
            const Duration(seconds: 2),
            onTimeout: () => fail('"Fertig" waited for the server'),
          );
      await cook.settle();

      expect(await cook.mealCount(), 1);
      expect(server.commits, 1, reason: 'the write was started');
      expect(await lastCooks.documentCount(), 0, reason: 'not sent yet');

      server.gate!.complete();
      await lastCooks.settle();

      expect(await lastCooks.documentCount(), 1);
    });
  });
}
