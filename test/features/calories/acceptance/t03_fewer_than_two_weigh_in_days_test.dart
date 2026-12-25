import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';
import 'package:yamt/features/health/domain/weight_trend_calculator.dart';

import 'acceptance_harness.dart';

void main() {
  group('T3: fewer than two weigh-in days keep the start value', () {
    for (final (name, eats) in [
      ('eats 2050', 2050.0),
      ('eats 2600', 2600.0),
      ('eats 1500', 1500.0),
    ]) {
      test('T3: weighed only on day 1, $name stays 2600', () {
        final person = Person(eats: (_) => eats, weighs: (day) => day == 1);
        expectStays(verbrauchOf(person, planSettings()), 2600, days: 40);
      });
    }

    test(
      'T3: weighed twice on day 1 (80.0 and 79.6), eats 1500, stays 2600',
      () {
        final person = Person(eats: (_) => 1500, weighs: (day) => false);
        final twoWeighingsOnDay1 = WeightTrendCalculator.fromSources(
          manualEntries: [
            ManualHealthWeightEntry(
              day: dayOf(1),
              weightKg: 80,
              recordedAt: DateTime(2026, 1, 5, 7),
              id: 'a',
            ),
            ManualHealthWeightEntry(
              day: dayOf(1),
              weightKg: 79.6,
              recordedAt: DateTime(2026, 1, 5, 19),
              id: 'b',
            ),
          ],
        );
        final verbrauch = verbrauchOf(
          person,
          planSettings(),
          days: 40,
          weights: twoWeighingsOnDay1,
        );
        expectStays(verbrauch, 2600, days: 40);
      },
    );

    test('T3: never weighed, eats 1500, stays at the start value 2600', () {
      final person = Person(eats: (_) => 1500, weighs: (day) => false);
      expectStays(
        verbrauchOf(person, planSettings(), days: 40),
        2600,
        days: 40,
      );
    });

    test(
      'T3: start weight on the day before the start day only, stays 2600',
      () {
        final person = Person(
          eats: (_) => 1500,
          firstDay: 0,
          weighs: (day) => day == 0,
        );
        expectStays(
          verbrauchOf(person, planSettings(), days: 40),
          2600,
          days: 40,
        );
      },
    );
  });
}
