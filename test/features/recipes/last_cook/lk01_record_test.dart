// LK1: "Fertig" records the last cooking of the version cooked.
import 'package:flutter_test/flutter_test.dart';

import 'last_cook_harness.dart';

const _soup = Food('i-1', 'Linsen', kcal: 2800);

void main() {
  test(
    'LK1: a recipe cooked to "Fertig" has its last cooking (original)',
    () async {
      final h = await LastCookHarness.open();
      final run = recipeRun();

      await h.record(run, [
        cookedMeal(mealIdOf(run, 'p'), portions: 4, foods: [_soup]),
      ]);

      final last = await h.own('linsensuppe');
      expect(last, isNotNull, reason: 'no last cooking stored');
      expect(last!.versionId, isNull, reason: 'the original has no version');
      expect(last.cookedAt, h.now);
      expect(last.cookingId, run.cookingId);
      expect(await h.documentCount(), 1);
    },
  );

  test(
    'LK1: the record is an encrypted document with only a payload',
    () async {
      final h = await LastCookHarness.open();
      final run = recipeRun();

      await h.record(run, [
        cookedMeal(mealIdOf(run, 'p'), portions: 4, foods: [_soup]),
      ]);

      final raw = await h.rawDocuments();
      expect(raw, hasLength(1));
      expect(raw.single.keys, ['payload']);
    },
  );

  test('LK1: cooking again replaces the earlier last cooking, also with '
      'other ingredients or amounts', () async {
    final h = await LastCookHarness.open();
    final first = recipeRun(startedAt: DateTime(2026, 12, 20, 18));
    await h.record(first, [
      cookedMeal(mealIdOf(first, 'p'), portions: 4, foods: [_soup]),
    ]);
    h.now = DateTime.utc(2026, 12, 24, 12);
    final second = recipeRun(startedAt: DateTime(2026, 12, 24, 11));

    await h.record(second, [
      cookedMeal(
        mealIdOf(second, 'p'),
        portions: 4,
        foods: [const Food('i-2', 'Linsen', kcal: 2000)],
      ),
    ]);

    expect(await h.documentCount(), 1, reason: 'one record per recipe');
    final last = await h.own('linsensuppe');
    expect(last!.cookingId, second.cookingId);
    expect(perPortion(last)['kcal'], 500);
  });

  test('LK1: a version "Scharf" has its own last cooking, the original '
      'stays as it was', () async {
    final h = await LastCookHarness.open();
    await h.save(
      h.model('linsensuppe', cookedAt: DateTime.utc(2026, 12, 20), kcal: 466),
    );

    await h.save(
      h.model(
        'linsensuppe',
        versionId: 'scharf-uuid',
        cookedAt: DateTime.utc(2026, 12, 22),
        kcal: 510,
        cookingId: 'c2',
      ),
    );

    expect(await h.documentCount(), 2);
    expect(perPortion((await h.own('linsensuppe'))!)['kcal'], 466);
    expect(
      perPortion((await h.own('linsensuppe', 'scharf-uuid'))!)['kcal'],
      510,
    );
  });

  test('LK1: "Wie letztes Mal" ("last-cook") writes its own, the '
      "original's values stay", () async {
    final h = await LastCookHarness.open();
    await h.save(
      h.model('linsensuppe', cookedAt: DateTime.utc(2026, 12, 20), kcal: 466),
    );

    await h.save(
      h.model(
        'linsensuppe',
        versionId: 'last-cook',
        cookedAt: DateTime.utc(2026, 12, 23),
        kcal: 300,
        cookingId: 'c3',
      ),
    );

    expect((await h.own('linsensuppe', 'last-cook'))!.versionId, 'last-cook');
    expect(perPortion((await h.own('linsensuppe'))!)['kcal'], 466);
    expect(await h.documentCount(), 2);
  });

  test(
    'LK1: a second cooking of one version replaces only that version',
    () async {
      final h = await LastCookHarness.open();
      await h.save(
        h.model('linsensuppe', cookedAt: DateTime.utc(2026, 12, 20), kcal: 466),
      );
      await h.save(
        h.model(
          'linsensuppe',
          versionId: 'scharf-uuid',
          cookedAt: DateTime.utc(2026, 12, 21),
          kcal: 510,
        ),
      );

      await h.save(
        h.model(
          'linsensuppe',
          versionId: 'scharf-uuid',
          cookedAt: DateTime.utc(2026, 12, 23),
          kcal: 530,
          cookingId: 'c9',
        ),
      );

      expect(await h.documentCount(), 2);
      expect(
        perPortion((await h.own('linsensuppe', 'scharf-uuid'))!)['kcal'],
        530,
      );
      expect(perPortion((await h.own('linsensuppe'))!)['kcal'], 466);
    },
  );

  test('LK1: "Frei kochen" with "Ins Kochbuch" gives the new recipe its last '
      'cooking at once', () async {
    final h = await LastCookHarness.open();
    final run = freeRun(toCookbook: true);
    final recipeId = 'cookbook-${run.cookingId}';

    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 3,
        foods: [const Food('i-1', 'Reis', kcal: 1500)],
      ),
    ], recipeId: recipeId);

    final last = await h.own(recipeId);
    expect(last, isNotNull, reason: 'the new recipe has no last cooking');
    expect(perPortion(last!)['kcal'], 500);
  });

  test('LK1: "Frei kochen" without "Ins Kochbuch" records none', () async {
    final h = await LastCookHarness.open();
    final run = freeRun(toCookbook: false);

    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 3,
        foods: [const Food('i-1', 'Reis', kcal: 1500)],
      ),
    ], recipeId: 'cookbook-${run.cookingId}');

    expect(await h.documentCount(), 0);
  });
}
