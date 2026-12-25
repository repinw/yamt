import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

/// Weighed every day through day 30, then not; eats 2050 through day 30 and
/// 1500 from day 31.
Person basePerson({bool Function(int day)? weighsAfter30}) => Person(
  eats: (day) => day <= 30 ? 2050 : 1500,
  weighs: (day) => day <= 30 || (weighsAfter30?.call(day) ?? false),
);

void main() {
  group('T7: 14 days in a row without a weigh-in stop the Verbrauch', () {
    test(
      'T7: no weigh-in after day 30: day 44 is the first day of the hold',
      () {
        final verbrauch = verbrauchOf(basePerson(), planSettings(), days: 70);
        expectDifferentDays(verbrauch, 43, 42);
        expectEqualDays(verbrauch, 44, 43);
        for (var day = 45; day <= 70; day++) {
          expectEqualDays(verbrauch, day, 43);
        }
      },
    );

    test('T7: a new weigh-in on day 51 ends the hold', () {
      final person = basePerson(weighsAfter30: (day) => day == 51);
      final verbrauch = verbrauchOf(person, planSettings(), days: 70);
      for (var day = 44; day <= 50; day++) {
        expectEqualDays(verbrauch, day, 43);
      }
      expectDifferentDays(verbrauch, 51, 50);
    });

    test('T7: after the weigh-in on day 51 none: day 65 equals day 64', () {
      final person = basePerson(weighsAfter30: (day) => day == 51);
      final verbrauch = verbrauchOf(person, planSettings(), days: 70);
      expectEqualDays(verbrauch, 65, 64);
    });

    test('T7: a gap of 13 days does not hold, the next one does on day 58', () {
      final person = basePerson(weighsAfter30: (day) => day == 44);
      final verbrauch = verbrauchOf(person, planSettings(), days: 70);
      expectDifferentDays(verbrauch, 43, 42);
      expectDifferentDays(verbrauch, 44, 43);
      expectEqualDays(verbrauch, 58, 57);
    });

    test(
      'T7: weighed only on day 1 and 2, eats 1500 from day 3: day 16 holds',
      () {
        final person = Person(
          eats: (day) => day <= 2 ? 2050 : 1500,
          weighs: (day) => day <= 2,
        );
        final verbrauch = verbrauchOf(person, planSettings(), days: 30);
        expectDifferentDays(verbrauch, 15, 14);
        expectEqualDays(verbrauch, 16, 15);
      },
    );

    test('T7: a weight entered later for day 50 counts for day 50', () {
      final person = basePerson(weighsAfter30: (day) => day == 50);
      final verbrauch = verbrauchOf(person, planSettings(), days: 70);
      // The hold of days 44 to 49 ends with the weight of day 50.
      expectEqualDays(verbrauch, 49, 43);
      expectDifferentDays(verbrauch, 50, 49);
    });
  });
}
