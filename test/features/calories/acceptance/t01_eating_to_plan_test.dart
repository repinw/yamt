import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  group('T1: eating to plan keeps the Verbrauch where it started', () {
    test('T1: eats 2050, burns 2600 stays 2600', () {
      final person = Person(eats: (_) => 2050);
      expectStays(verbrauchOf(person, planSettings()), 2600);
    });

    test('T1: weighed only on day 1, 8, 15, 22 stays 2600', () {
      final person = Person(eats: (_) => 2050, weighs: (day) => day % 7 == 1);
      expectStays(verbrauchOf(person, planSettings()), 2600);
    });

    test('T1: maintain, planned 2600, eats 2600, burns 2600 stays 2600', () {
      final person = Person(eats: (_) => 2600);
      expectStays(verbrauchOf(person, planSettings(plannedKcal: 2600)), 2600);
    });

    test('T1: gain, planned 2875, eats 2875, burns 2600 stays 2600', () {
      final person = Person(eats: (_) => 2875);
      expectStays(verbrauchOf(person, planSettings(plannedKcal: 2875)), 2600);
    });

    test('T1: training days, start day is a training day, stays 2600', () {
      // Day 1 is a Monday (weekday 1): the start day is a training day.
      final person = Person(eats: (_) => 2050);
      final settings = planSettings(
        trainingWeekdays: const [1, 4],
        sessionKcal: 250,
      );
      expectStays(verbrauchOf(person, settings), 2600);
    });

    test(
      'T1: no body profile, goal 2000, eats 2000, burns 2000 stays 2000',
      () {
        final person = Person(eats: (_) => 2000, burns: (_) => 2000);
        final settings = planSettings(plannedKcal: 2000, startTdeeKcal: null);
        expectStays(verbrauchOf(person, settings), 2000);
      },
    );
  });
}
