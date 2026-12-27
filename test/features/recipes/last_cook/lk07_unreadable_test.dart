// LK7: an unreadable record counts as never cooked and breaks nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';

import 'package:yamt/features/recipes/domain/newest_last_cook.dart';

import 'last_cook_harness.dart';

Future<LastCookHarness> _household() async {
  final h = await LastCookHarness.open();
  for (final (id, kcal) in [('linsensuppe', 1864.0), ('koshari', 2000.0)]) {
    final run = recipeRun(recipeId: id);
    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 4,
        foods: [Food('i-$id', 'F', kcal: kcal)],
      ),
    ]);
  }
  return h;
}

void main() {
  test('LK7: a record sealed with another key is skipped, the others '
      'read', () async {
    final h = await _household();
    await h.tamper(
      'koshari',
      (_) {},
      sealedWith: PayloadCipher(await PayloadCipher.newDataKey()),
    );

    final all = await h.all();

    expect(all.map((last) => last.recipeId), ['linsensuppe']);
    expect(perPortion(all.single)['kcal'], 466);
    expect(await h.newest('koshari'), isNull, reason: 'counts as never cooked');
    expect(await h.documentCount(), 2, reason: 'the document is not removed');
  });

  test(
    'LK7: a line state this app does not know skips only that record',
    () async {
      final h = await _household();
      await h.tamper('koshari', (json) {
        json['lines'] = [
          {'text': '1 Zwiebel', 'state': 'melted'},
        ];
      });

      final all = await h.all();

      expect(all.map((last) => last.recipeId), ['linsensuppe']);
    },
  );

  test('LK7: an unknown field makes the record unreadable (strict), only '
      'that one', () async {
    final h = await _household();
    await h.tamper('koshari', (json) => json['surprise'] = 1);

    expect((await h.all()).map((last) => last.recipeId), ['linsensuppe']);
  });

  test('LK7: the newest per recipe still answers with one unreadable '
      'document', () async {
    final h = await _household();
    await h.tamper('koshari', (json) => json['surprise'] = 1);

    final newest = await h.repository
        .watchAll()
        .map(newestLastCookPerRecipe)
        .first
        .timeout(const Duration(seconds: 5));

    expect(newest.keys, ['linsensuppe']);
  });

  test(
    'LK7: cooking the recipe again replaces the unreadable record',
    () async {
      final h = await _household();
      await h.tamper('koshari', (json) => json['surprise'] = 1);
      final run = recipeRun(
        recipeId: 'koshari',
        startedAt: DateTime(2026, 12, 24, 18),
      );

      await h.record(run, [
        cookedMeal(
          mealIdOf(run, 'p'),
          portions: 4,
          foods: const [Food('i-new', 'F', kcal: 1200)],
        ),
      ]);

      expect(await h.documentCount(), 2, reason: 'replaced, not added');
      expect(perPortion((await h.newest('koshari'))!)['kcal'], 300);
    },
  );
}
