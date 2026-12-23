// LK9: deleting a recipe deletes its last cookings, "Rückgängig" brings them
// back (repository level; the delete flow of the Kochbuch calls it).
import 'package:flutter_test/flutter_test.dart';

import 'last_cook_harness.dart';

Future<LastCookHarness> _household() async {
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
      'koshari',
      cookedAt: DateTime.utc(2026, 12, 21),
      kcal: 800,
      cookingId: 'c3',
    ),
  );
  return h;
}

void main() {
  test('LK9: deleting the recipe removes the last cookings of all its '
      'versions, and only those', () async {
    final h = await _household();

    final removed = await h.repository.deleteOfRecipe('linsensuppe');
    await h.settle();

    expect(removed, hasLength(2));
    expect(await h.own('linsensuppe'), isNull);
    expect(await h.own('linsensuppe', 'scharf-uuid'), isNull);
    expect(await h.own('koshari'), isNotNull, reason: 'another recipe stays');
    expect(await h.documentCount(), 1);
  });

  test('LK9: "Rückgängig" brings all of them back with their values', () async {
    final h = await _household();
    final removed = await h.repository.deleteOfRecipe('linsensuppe');
    await h.settle();

    await h.repository.restore(removed);
    await h.settle();

    expect(perPortion((await h.own('linsensuppe'))!)['kcal'], 466);
    expect(
      perPortion((await h.own('linsensuppe', 'scharf-uuid'))!)['kcal'],
      510,
    );
    expect(
      (await h.newest('linsensuppe'))!.versionId,
      'scharf-uuid',
      reason: 'cooked last',
    );
    expect(await h.documentCount(), 3);
  });

  test('LK9: without "Rückgängig" neither last cooking remains, and a recipe '
      'saved later with the same id starts as never cooked', () async {
    final h = await _household();

    await h.repository.deleteOfRecipe('linsensuppe');
    await h.settle();

    expect(await h.newest('linsensuppe'), isNull);
    expect(
      (await h.all()).where((last) => last.recipeId == 'linsensuppe'),
      isEmpty,
    );
  });

  test(
    'LK9: deleting a recipe that was never cooked removes nothing',
    () async {
      final h = await _household();

      final removed = await h.repository.deleteOfRecipe('shakshuka');

      expect(removed, isEmpty);
      expect(await h.documentCount(), 3);
    },
  );
}
