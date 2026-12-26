// LK6 with P43 (decided 2026-12-25): an estimated line in the list of not
// weighed lines (its food is one that the cooking added) reads "nicht
// gewogen" in the last cooking, not as taken.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import 'last_cook_harness.dart';

void main() {
  test('LK6, P43: a "Nicht wiegen" line with its estimate is kept as "nicht '
      'gewogen", not as taken', () async {
    final h = await LastCookHarness.open();
    final run = cookRunWith(
      recipeRun(
        lines: [
          textLine('l1', '200 g Linsen'),
          textLine(
            'l2',
            '2 TL Paprikapulver',
            settlement: LineAssigned(const [
              ItemTake(itemId: 'i-est', amount: 5),
            ]),
            addedItemIds: const ['i-est'],
          ),
        ],
      ),
      notWeighed: const {'l2'},
    );

    await h.record(run, [
      cookedMeal(
        mealIdOf(run, 'p'),
        portions: 4,
        foods: const [
          Food('i-linsen', 'Rote Linsen', kcal: 800),
          Food('i-est', 'Paprikapulver', kcal: 10),
        ],
      ),
    ]);

    final last = (await h.own('linsensuppe'))!;
    final kept = keptLines(last);
    expect(kept.map((l) => l.text), contains('2 TL Paprikapulver'));
    expect(
      kept.singleWhere((l) => l.text == '2 TL Paprikapulver').state,
      'notWeighed',
    );
  });
}
