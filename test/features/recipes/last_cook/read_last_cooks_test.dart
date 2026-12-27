// Reading the last cookings for other pages: the newest per recipe, and the
// own one per recipe and version (LK4 and LK8 show them; this reads them).
import 'package:flutter_test/flutter_test.dart';

import 'package:yamt/features/recipes/domain/newest_last_cook.dart';

import 'last_cook_harness.dart';

void main() {
  test('the newest last cooking per recipe is the one cooked last, of any '
      'version', () async {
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
    await h.save(
      h.model(
        'linsensuppe',
        versionId: 'last-cook',
        cookedAt: DateTime.utc(2026, 12, 21),
        kcal: 300,
        cookingId: 'c3',
      ),
    );
    await h.save(
      h.model(
        'koshari',
        cookedAt: DateTime.utc(2026, 12, 19),
        kcal: 800,
        cookingId: 'c4',
      ),
    );

    final newest = await h.repository
        .watchAll()
        .map(newestLastCookPerRecipe)
        .first;

    expect(newest.keys, unorderedEquals(['linsensuppe', 'koshari']));
    expect(newest['linsensuppe']!.versionId, 'scharf-uuid');
    expect(newest['koshari']!.versionId, isNull);
  });

  test(
    'the own last cooking is found by recipe and version (null = original)',
    () async {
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

      expect(perPortion((await h.own('linsensuppe'))!)['kcal'], 466);
      expect(
        perPortion((await h.own('linsensuppe', 'scharf-uuid'))!)['kcal'],
        510,
      );
      expect(
        await h.own('linsensuppe', 'other'),
        isNull,
        reason: 'never cooked',
      );
      expect(await h.own('shakshuka'), isNull);
    },
  );

  test('a version never cooked has none even when the original was', () async {
    final h = await LastCookHarness.open();
    await h.save(
      h.model('linsensuppe', cookedAt: DateTime.utc(2026, 12, 20), kcal: 466),
    );

    expect(await h.own('linsensuppe', 'scharf-uuid'), isNull);
  });

  test('the stream delivers a later write', () async {
    final h = await LastCookHarness.open();
    final first = h.repository.watchAll().first;
    expect(await first, isEmpty);

    await h.save(h.model('linsensuppe', cookedAt: DateTime.utc(2026, 12, 20)));

    expect(await h.all(), hasLength(1));
  });

  test(
    'the model reads back exactly what it wrote (with a version id)',
    () async {
      final h = await LastCookHarness.open();
      final written = h.model(
        'linsensuppe',
        versionId: 'last-cook',
        cookedAt: DateTime.utc(2026, 12, 20, 18, 30, 15),
        kcal: 466,
        portions: 4,
      );
      await h.save(written);

      final read = (await h.all()).single;

      expect(read.toJson(), written.toJson());
      expect(read.versionId, 'last-cook');
      expect(read.cookedAt.toUtc(), DateTime.utc(2026, 12, 20, 18, 30, 15));
    },
  );
}
