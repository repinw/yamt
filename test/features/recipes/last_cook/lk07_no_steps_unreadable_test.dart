// LK7: a record without its steps is unreadable and counts as never cooked,
// while the others still read.
import 'package:flutter_test/flutter_test.dart';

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
  test('LK7: a record without the field "steps" is skipped, the others '
      'read', () async {
    final h = await _household();
    await h.tamper('koshari', (json) => json.remove('steps'));

    final all = await h.all();

    expect(all.map((last) => last.recipeId), ['linsensuppe']);
    expect(await h.newest('koshari'), isNull, reason: 'counts as never cooked');
    expect(await h.documentCount(), 2, reason: 'the document is not removed');
  });

  test('LK7: a record whose "steps" is empty on purpose reads', () async {
    final h = await _household();
    await h.tamper('koshari', (json) => json['steps'] = <String>[]);

    final all = await h.all();

    expect(
      all.map((last) => last.recipeId),
      unorderedEquals(['linsensuppe', 'koshari']),
    );
  });

  test('LK7: a record with "steps" set to null is skipped', () async {
    final h = await _household();
    await h.tamper('koshari', (json) => json['steps'] = null);

    expect((await h.all()).map((last) => last.recipeId), ['linsensuppe']);
  });
}
