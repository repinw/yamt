// RP13: the plans with the values of a cooking with a line "Nicht wiegen"
// show "≈", linked to its meal or not, and keep it once ticked off.
import 'package:flutter_test/flutter_test.dart';

import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

const _oneLeft = Pot('p1', 4, 1404, left: 1, fat: 88, carbs: 68, protein: 88);
const _pieces = Pot(
  'p1',
  4,
  1404,
  inPieces: true,
  fat: 88,
  carbs: 68,
  protein: 88,
);

void main() {
  for (final notWeighed in [true, false]) {
    final kcal = notWeighed ? '≈ 351 kcal' : '351 kcal';
    testWidgets('RP13: notWeighed $notWeighed: the linked plan and the one '
        'without a portion show "$kcal"', (tester) async {
      final world = await PlanWorld.open(tester);
      await world.start(tester);
      final ids = await world.planOnPage(tester, [24, 26]);
      await world.cook(tester, pots: [_oneLeft], notWeighed: notWeighed);
      expect((await world.plan(ids.first)).linkedMealId, isNotNull);
      expect((await world.plan(ids.last)).linkedMealId, isNull);

      for (final (id, day, line) in [
        (ids.first, 24, 'Gekocht, im Vorrat'),
        (ids.last, 26, null),
      ]) {
        final plan = await world.plan(id);
        expect((plan.kcal, plan.estimated), (351.0, notWeighed));
        await world.openDiaryOn(tester, day);
        final row = (await world.rowTexts(tester, id)).join(' | ');
        expect(row, contains(kcal));
        expect(row.contains('≈'), notWeighed);
        expect(row, isNot(contains('noch nicht gekocht')));
        if (line != null) expect(row, contains(line));

        await world.tickOff(tester, id);
        final eaten = (await world.eaten(day)).single;
        expect((eaten.totalKcal, eaten.nutritionEstimated), (351, notWeighed));
      }
    });
  }

  testWidgets('RP13: the next cooking without such a line takes "≈" away', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final ids = await world.planOnPage(tester, [26]);
    await world.cook(
      tester,
      pots: const [Pot('p1', 4, 1404, left: 0)],
      notWeighed: true,
    );
    expect((await world.plan(ids.single)).estimated, isTrue);

    await world.cook(tester, pots: const [Pot('p1', 4, 1600, left: 0)]);

    final plan = await world.plan(ids.single);
    expect((plan.kcal, plan.estimated), (400.0, false));
  });

  testWidgets('RP13: a plan linked to a meal in pieces shows "≈" too', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final ids = await world.planOnPage(tester, [24]);
    await world.cook(tester, pots: [_pieces], notWeighed: true);

    final plan = await world.plan(ids.single);
    expect(plan.linkedMealId, isNotNull);
    expect((plan.kcal, plan.estimated), (351.0, true));
  });
}
