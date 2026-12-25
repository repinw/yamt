import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';

import 'acceptance_harness.dart';

void main() {
  test('T2: the day goal is 2050 on every day of the first 42', () async {
    final person = Person(eats: (_) => 2050);
    final rig = ProviderRig(
      person: person,
      settings: planSettings(),
      // Day 43 is today, so days 1 to 42 are finished.
      todayDay: 43,
    );
    addTearDown(rig.dispose);

    final goals = await rig.use((container) async {
      container
        ..listen(goalTdeeOffsetsByDayProvider, (_, _) {})
        ..listen(calorieBudgetSettingsProvider, (_, _) {});
      await container.read(goalTdeeOffsetsByDayProvider.future);
      // The budget settings rebuild once the offsets are there.
      await Future<void>.delayed(Duration.zero);
      final settings = await container.read(
        calorieBudgetSettingsProvider.future,
      );
      return [
        for (var day = 1; day <= 42; day++) settings.goalKcalForDay(dayOf(day)),
      ];
    });

    for (var day = 1; day <= 42; day++) {
      expect(goals[day - 1], closeTo(2050, 1), reason: 'day $day');
    }
  });
}
