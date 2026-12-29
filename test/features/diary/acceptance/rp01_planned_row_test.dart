// RP1 and the row of RP2: what a recipe plan shows in the diary on Thursday
// 2026-12-24. The macro line reads kcal, F, K, E (user 2026-12-23).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import '../../../helpers/kcal_bar_handles.dart';
import '../../cookbook_new/acceptance/list_harness.dart';
import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

Future<String> _row(PlanWorld world, WidgetTester tester, String id) async =>
    (await world.rowTexts(tester, id)).join(' | ');

void main() {
  testWidgets('RP1: before cooking the row shows the estimate and its line', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final id = (await world.planOnPage(tester, [24])).single;

    await world.openDiaryOn(tester, 24);

    final row = await _row(world, tester, id);
    expect(row, contains('Shakshuka'));
    expect(row, contains('≈ 324 kcal'));
    expect(row, contains('1 Portion'));
    for (final value in ['21', '16', '19']) {
      expect(row, contains(value), reason: 'macro value $value');
    }
    expect(row, contains('Geschätzt, noch nicht gekocht'));
  });

  testWidgets('RP2: after cooking the row shows the real values and '
      '"Gekocht, im Vorrat"', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final id = (await world.planOnPage(tester, [24])).single;
    await world.cook(tester);

    await world.openDiaryOn(tester, 24);

    final row = await _row(world, tester, id);
    expect(row, contains('351 kcal'));
    expect(row, isNot(contains('≈')));
    for (final value in ['22', '17']) {
      expect(row, contains(value), reason: 'macro value $value');
    }
    expect(row, contains('Gekocht, im Vorrat'));
    expect(row, isNot(contains('Geschätzt')));
  });

  // The order of the macro line is an app-wide task of its own (user
  // 2026-12-23); only these two tests wait for it.
  testWidgets('RP1: the macro line of the estimate reads F, K, E', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final id = (await world.planOnPage(tester, [24])).single;
    await world.openDiaryOn(tester, 24);

    final row = await _row(world, tester, id);

    expect(row, matches(RegExp(r'F\W*21.*K\W*16.*E\W*19')));
  });

  testWidgets('RP2: the macro line of the cooking reads F, K, E', (
    tester,
  ) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    final id = (await world.planOnPage(tester, [24])).single;
    await world.cook(tester);
    await world.openDiaryOn(tester, 24);

    final row = await _row(world, tester, id);

    expect(row, matches(RegExp(r'F\W*22.*K\W*17.*E\W*22')));
  });

  testWidgets('RP1: a plan from last-cooking values that is not linked shows '
      'its kcal without "≈" and no line', (tester) async {
    final world = await PlanWorld.open(
      tester,
      lastCooks: [
        lastCookOf(
          'shakshuka',
          cookedAt: DateTime.utc(2026, 12, 20, 18),
          kcal: 466,
          fat: 20,
          carbs: 30,
          protein: 25,
        ),
      ],
    );
    await world.start(tester);
    final id = (await world.planOnPage(tester, [24])).single;

    await world.openDiaryOn(tester, 24);

    final row = await _row(world, tester, id);
    expect(row, contains('466 kcal'));
    expect(row, isNot(contains('≈')));
    expect(row, isNot(contains('Geschätzt')));
    expect(row, isNot(contains('Gekocht, im Vorrat')));
  });

  testWidgets('K153: a planned row has its kcal in the bar, with "≈" only '
      'while it is estimated', (tester) async {
    for (final (cooked, kcal) in [(false, '≈ 324 kcal'), (true, '351 kcal')]) {
      final world = await PlanWorld.open(tester);
      await world.start(tester);
      final id = (await world.planOnPage(tester, [24])).single;
      if (cooked) await world.cook(tester);
      await world.openDiaryOn(tester, 24);

      final texts = await world.rowTexts(tester, id);
      final row = find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id));
      expect(kcalBarLines(tester, row), [kcal]);
      expect(
        texts.where((text) => text.contains('kcal')),
        hasLength(1),
        reason: 'the kcal stand only in the bar',
      );
    }
  });
}
