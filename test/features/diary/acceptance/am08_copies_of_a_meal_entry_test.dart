// AM8 of lib/features/diary/CRITERIA.md (#1062): the entry of a cooked meal
// shows all its values also in later copies: "Nochmal", "Mahlzeit kopieren",
// "Planen" from the entry, moving it. The entry is the one the eat page of
// "Skyr mit Hafer" saves for 1 "Portion (150 g)"; the expected values are the
// table of inventory K152.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_edits.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_label_section.dart';

import '../../inventory/acceptance/k152_harness.dart';
import 'am_harness.dart' show openPlan;

Future<CalorieEntry> _eatenEntry(WidgetTester tester) async =>
    (await eatSkyrMitHafer(
      tester,
      MealAmount.onePortion,
    )).entry.copyWith(userId: 'user-1');

void main() {
  testWidgets('AM8: "Nochmal": the new entry has the same values, '
      'Ballaststoffe "mind. 5 g"', (tester) async {
    final entry = await _eatenEntry(tester);
    final again = repeatCalorieEntry(
      entry,
      id: 'entry-1',
      now: DateTime(2026, 12, 12, 19),
    );

    expectTable(
      await entryPageValues(tester, again),
      onePortion,
      'entry page of the copy',
    );
  });

  testWidgets('AM8: "Planen" from the entry page: the plan carries the same '
      'values and "mind."', (tester) async {
    final entry = await _eatenEntry(tester);
    final plan = planCalorieEntryAgain(
      entry,
      id: 'entry-1',
      day: DateTime(2026, 12, 13),
      now: DateTime(2026, 12, 12, 9),
    );

    await openPlan(tester, plan, meals: [skyrMitHafer()]);

    expectTable(
      eatenValues(tester, DiaryEntryLabelSection),
      onePortion,
      'plan page',
    );
  });

  testWidgets('AM8: moved to another day and meal: the entry keeps its '
      'values and "mind."', (tester) async {
    final entry = await _eatenEntry(tester);
    final moved = entry.copyWith(
      loggedAt: DateTime(2026, 12, 11, 19),
      mealType: MealType.dinner,
    );

    expectTable(
      await entryPageValues(tester, moved),
      onePortion,
      'entry page of the moved entry',
    );
  });
}
