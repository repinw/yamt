import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_daily_tdee.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/pending_calorie_goal_weekly_check_in.dart';
import 'package:yamt/features/health/domain/weight_trend_calculator.dart';

import 'acceptance_harness.dart';

/// Whether the check-in whose window of 7 days ends on [endDay] counts as
/// based on thin data. The recent weight points are plenty, so only the hold
/// of the Verbrauch can make it thin.
bool isThin(
  Person person,
  CalorieGoalSettings settings,
  int endDay, {
  DailyWeightSeries? weights,
}) {
  final dailyTdee = weeklyCheckInDailyTdee(
    settings: settings,
    learningStartDate: dayOf(1),
    endDate: dayOf(endDay),
    entriesByDay: person.entriesByDay,
    weights: weights ?? person.weights,
  );
  return isWeeklyCheckInLowConfidence(
    window: PendingCalorieGoalWeeklyCheckIn(
      windowStartDate: dayOf(endDay - 6),
      windowEndDate: dayOf(endDay),
      dueDate: dayOf(endDay + 1),
    ),
    dailyTdee: dailyTdee,
    recentWeightPointCount: 10,
  );
}

void main() {
  group(
    'T8: a hold for missing weigh-ins counts like one for missing food',
    () {
      test(
        'T8: reference, a hold for 4 of 7 days without food is thin data',
        () {
          // Weighed every day, nothing logged on days 21 to 24.
          final person = Person(
            eats: (_) => 2050,
            logs: (day) => day >= 21 && day <= 24 ? null : 2050,
          );
          expect(isThin(person, planSettings(), 24), isTrue);
          expect(isThin(person, planSettings(), 20), isFalse);
        },
      );

      test('T8: a last day that holds because of T7 is thin data', () {
        final person = Person(
          eats: (day) => day <= 30 ? 2050 : 1500,
          weighs: (day) => day <= 30,
        );
        // Day 43 is the 13th day without a weigh-in: no hold yet.
        expect(isThin(person, planSettings(), 43), isFalse);
        // Day 44 is the 14th day without a weigh-in: the first day of the hold.
        expect(isThin(person, planSettings(), 44), isTrue);
      });

      test('T8: a last day that holds because of T3 is thin data', () {
        final person = Person(eats: (_) => 2050, weighs: (day) => day == 1);
        expect(isThin(person, planSettings(), 7), isTrue);
        expect(isThin(person, planSettings(), 28), isTrue);
      });

      test(
        'T8: the hold shows as a hold in the series, as for missing food',
        () {
          final person = Person(
            eats: (day) => day <= 30 ? 2050 : 1500,
            weighs: (day) => day <= 30,
          );
          final verbrauch = verbrauchOf(person, planSettings(), days: 50);
          expect(verbrauch.holds(43), isFalse);
          expect(verbrauch.holds(44), isTrue);
          expect(verbrauch.holds(50), isTrue);
          final neverWeighed = verbrauchOf(
            Person(eats: (_) => 2050, weighs: (_) => false),
            planSettings(),
            days: 20,
          );
          expect(neverWeighed.holds(1), isTrue);
          expect(neverWeighed.holds(20), isTrue);
        },
      );
    },
  );
}
