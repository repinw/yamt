// GP6 in lib/features/diary/CRITERIA.md: a drag goes on while the day reloads
// and another plan of the same meal goes away.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_meal_drop_zone.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'open_plans_harness.dart';

final Finder _lunchZone = find.byWidgetPredicate(
  (widget) => widget is DiaryMealDropZone && widget.meal == MealType.lunch,
);

void main() {
  setUpAll(loadRealFonts);

  testWidgets('GP6: the row under the finger stays when the plan above it is '
      'removed', (tester) async {
    final skyr = food('skyr', 'Skyr', MealType.dinner);
    final harness = await mealDay(
      planned: [skyr, food('brot', 'Brot', MealType.dinner, hour: 13)],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);

    final drag = await lift(tester, planRow('brot'));
    await drag.moveBy(const Offset(0, -20));
    await tester.pump();
    unawaited(
      harness.container.read(diaryPlanControllerProvider.notifier).delete(skyr),
    );
    await settle(tester);
    expect(planRow('skyr'), findsNothing);

    await dragOver(tester, drag, _lunchZone);
    await letGo(tester, drag);
    expect(storedPlan(harness, 'brot').mealType, MealType.lunch);
  });
}
