import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

/// No day differs from the day before by more than 150/7 kcal (21.5 allowed),
/// from day 2 on.
void expectDailyLimit(Verbrauch verbrauch, {int days = 60}) {
  for (var day = 2; day <= days; day++) {
    expect(
      (verbrauch[day] - verbrauch[day - 1]).abs(),
      lessThanOrEqualTo(21.5),
      reason: 'day $day moves too far from day ${day - 1}',
    );
  }
}

void main() {
  group('T11: from the first day on, at most 150 kcal per week', () {
    test('T11: eats 4000 every day, burns 2600', () {
      final person = Person(eats: (_) => 4000);
      expectDailyLimit(verbrauchOf(person, planSettings()));
    });

    test('T11: eats 1000 every day, burns 2600', () {
      final person = Person(eats: (_) => 1000);
      expectDailyLimit(verbrauchOf(person, planSettings()));
    });

    test('T11: the scale jumps down by 2 kg on day 3', () {
      final person = Person(
        eats: (_) => 2050,
        scaleOffset: (day) => day >= 3 ? -2 : 0,
      );
      expectDailyLimit(verbrauchOf(person, planSettings()));
    });

    test('T11: the scale jumps up by 2 kg on day 3', () {
      final person = Person(
        eats: (_) => 2050,
        scaleOffset: (day) => day >= 3 ? 2 : 0,
      );
      expectDailyLimit(verbrauchOf(person, planSettings()));
    });

    test('T11: water, 2 kg more lost evenly in the first 7 days', () {
      final person = Person(
        eats: (_) => 2050,
        scaleOffset: (day) => -2 * math.min(day - 1, 7) / 7,
      );
      final verbrauch = verbrauchOf(person, planSettings());
      expectDailyLimit(verbrauch);
      expect(verbrauch[14], lessThanOrEqualTo(2600 + 300));
      expect(verbrauch[42], closeTo(2600, 150));
    });
  });
}
