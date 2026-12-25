import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  test('T4: a short first day pulls the Verbrauch down only a little', () {
    final person = Person(
      eats: (_) => 2050,
      logs: (day) => day == 1 ? 820 : 2050,
    );
    final verbrauch = verbrauchOf(person, planSettings(), days: 42);
    for (var day = 1; day <= 42; day++) {
      expect(
        verbrauch[day],
        greaterThanOrEqualTo(2600 - 150),
        reason: 'day $day',
      );
    }
    expect(verbrauch[42], closeTo(2600, 25));
  });

  group('T5: a wrong start value moves to the true one', () {
    test('T5: start 2600, burns 2300, eats 2050: falls to 2300', () {
      final person = Person(eats: (_) => 2050, burns: (_) => 2300);
      final verbrauch = verbrauchOf(person, planSettings(), days: 42);
      for (var day = 1; day <= 42; day++) {
        expect(
          verbrauch[day],
          greaterThanOrEqualTo(2300 - 25),
          reason: 'day $day',
        );
      }
      expect(verbrauch[42], closeTo(2300, 50));
      expect(verbrauch[42], lessThan(verbrauch[1]));
    });

    test('T5: start 2600, burns 2900, eats 2050: rises to 2900', () {
      final person = Person(eats: (_) => 2050, burns: (_) => 2900);
      final verbrauch = verbrauchOf(person, planSettings(), days: 42);
      expect(verbrauch[42], closeTo(2900, 50));
      expect(verbrauch[42], greaterThan(verbrauch[1]));
    });
  });

  group('T6: who does not eat to plan is off only for a while', () {
    test('T6: weighed every day', () {
      final person = Person(eats: (_) => 2600);
      final verbrauch = verbrauchOf(person, planSettings(), days: 42);
      for (var day = 1; day <= 42; day++) {
        expect(
          verbrauch[day],
          lessThanOrEqualTo(2600 + 300),
          reason: 'day $day',
        );
      }
      expect(verbrauch[42], closeTo(2600, 50));
    });

    test('T6: weighed on day 1, 8, 15, 22, ...', () {
      final person = Person(eats: (_) => 2600, weighs: (day) => day % 7 == 1);
      final verbrauch = verbrauchOf(person, planSettings(), days: 42);
      for (var day = 1; day <= 42; day++) {
        expect(
          verbrauch[day],
          lessThanOrEqualTo(2600 + 350),
          reason: 'day $day',
        );
      }
      expect(verbrauch[42], closeTo(2600, 100));
    });
  });
}
