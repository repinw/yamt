import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  test('T10: a new goal on day 61 goes on from the value of day 60', () {
    // 60 days of eating 2050 at a true use of 2300: the Verbrauch has moved
    // from 2600 towards 2300. The new goal (planned 1800, another body
    // profile with a calculated TDEE of 2380) starts on day 61.
    final person = Person(eats: (_) => 2050, burns: (_) => 2300);
    final settings = withSecondGoalOnDay61(planSettings());
    final verbrauch = verbrauchOf(person, settings, days: 75);

    expect(
      verbrauch[60],
      lessThan(2450),
      reason: 'the first goal did not move',
    );
    // One day moves at most 150 / 7 kcal after the ramp-up.
    for (var day = 61; day <= 75; day++) {
      expect(
        (verbrauch[day] - verbrauch[day - 1]).abs(),
        lessThanOrEqualTo(150 / 7 + 1),
        reason: 'day $day jumps away from day ${day - 1}',
      );
    }
    expect(verbrauch[75], closeTo(2300, 50));
  });
}
