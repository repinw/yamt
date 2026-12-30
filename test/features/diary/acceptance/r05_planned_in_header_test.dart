// Acceptance tests of the planned kcal in the meal header of the view "Liste"
// (#1061, R5 and R6 in lib/features/diary/CRITERIA.md).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import '../../../helpers/look_text_checks.dart' show paragraphOf;
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';

/// Half of it, the share of lunch, is the target of 781 kcal.
const _goalKcal = 1562.0;

void main() {
  setUpAll(loadRealFonts);

  // "Nach Plan" on, days ahead, header with a target, header without one.
  for (final (state, isOn, daysAhead, withTarget, without) in [
    ('on', true, 0, '240 +10 / 781 kcal', '240 +10 kcal'),
    ('off', false, 0, '240 / 781 kcal', null),
    ('not shown', true, 1, '240 +10 / 781 kcal', '240 +10 kcal'),
  ]) {
    for (final hasTarget in [true, false]) {
      testWidgets('R5: "Nach Plan" $state, '
          '${hasTarget ? 'with' : 'without'} a target', (tester) async {
        final day = 3 + daysAhead;
        final harness = await mealDay(
          eaten: [
            food('reis', 'Reis', MealType.lunch, kcal: 240, dayOffset: day),
          ],
          planned: [
            food('dip', 'Dip', MealType.lunch, kcal: 10, dayOffset: day),
          ],
          view: FoodListView.list,
          markerOff: !hasTarget,
          goalKcal: _goalKcal,
        );
        await harness.pumpDiary(tester);
        await nextDay(tester, times: daysAhead);
        if (!isOn) await turnAfterPlanOff(tester);

        final header = hasTarget ? withTarget : without;
        if (header != null) {
          expect(paragraphOf(header), findsOneWidget);
        } else {
          // Only the row itself shows its kcal.
          expect(paragraphOf('240 +10 kcal'), findsNothing);
          expect(
            paragraphOf(
              '240 kcal',
              within: find.byKey(
                DiaryMealsSectionKeys.mealGroup(MealType.lunch),
              ),
            ),
            findsOneWidget,
          );
        }
      });
    }
  }

  for (final (hasTarget, header) in [
    (true, '0 +700 / 781 kcal'),
    (false, '+700 kcal'),
  ]) {
    testWidgets('R5: nothing eaten, two plans: "$header"', (tester) async {
      final harness = await mealDay(
        planned: [
          food('nudeln', 'Nudeln', MealType.lunch, kcal: 400),
          food('fisch', 'Fisch', MealType.lunch, kcal: 300),
        ],
        view: FoodListView.list,
        markerOff: !hasTarget,
        goalKcal: _goalKcal,
      );
      await harness.pumpDiary(tester);
      expect(paragraphOf(header), findsOneWidget);
    });
  }
}
