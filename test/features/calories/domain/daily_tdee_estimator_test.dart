import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/daily_tdee_estimator.dart';

const double _dailyCap = 150 / 7;

List<DailyTdeeInput> _steadyDays({
  required int count,
  required double intakeKcal,
  required double startWeightKg,
  double weightChangePerDay = 0,
}) {
  return [
    for (var day = 0; day < count; day++)
      (
        intakeKcal: intakeKcal,
        weightKg: startWeightKg + weightChangePerDay * day,
      ),
  ];
}

/// The estimator over [days] with the planned intake equal to the seed and a
/// weight of 80.0 kg on the day before the first day.
List<DailyTdeeEstimate> _estimate(
  List<DailyTdeeInput> days, {
  double seedKcal = 2500,
  double floorKcal = 750,
  double? plannedIntakeKcal,
  double? weightBeforeStartKg = 80,
}) {
  return DailyTdeeEstimator.estimate(
    seedKcal: seedKcal,
    floorKcal: floorKcal,
    plannedIntakeKcal: plannedIntakeKcal ?? seedKcal,
    weightBeforeStartKg: weightBeforeStartKg,
    days: days,
  );
}

void main() {
  test('converges to intake when the weight stays flat', () {
    // The plan expects a gain of 500 kcal a day, the scale stays flat: the
    // expected trend fades and the TDEE ends where the intake is.
    final estimates = _estimate(
      _steadyDays(count: 150, intakeKcal: 2500, startWeightKg: 80),
      seedKcal: 2000,
      plannedIntakeKcal: 2500,
    );

    expect(estimates.last.tdeeKcal, closeTo(2500, 1));
    expect(estimates.last.isHolding, isFalse);
  });

  test('adds the energy of a steady loss to the intake', () {
    // 0.5 kg per week less: 550 kcal per day above intake.
    final estimates = _estimate(
      _steadyDays(
        count: 120,
        intakeKcal: 2000,
        startWeightKg: 90,
        weightChangePerDay: -0.5 / 7,
      ),
      plannedIntakeKcal: 2000,
      weightBeforeStartKg: null,
    );

    expect(estimates.last.tdeeKcal, closeTo(2550, 15));
  });

  test('eating to plan keeps the seed on every day', () {
    // Plan 2000, TDEE 2500: the scale loses 500 / 7700 kg a day.
    final estimates = _estimate(
      _steadyDays(
        count: 60,
        intakeKcal: 2000,
        // The first day's weight already shows the first day's loss.
        startWeightKg: 80 - 500 / 7700,
        weightChangePerDay: -500 / 7700,
      ),
      plannedIntakeKcal: 2000,
    );

    for (final estimate in estimates) {
      expect(estimate.tdeeKcal, closeTo(2500, 0.01));
      expect(estimate.measuredTdeeKcal, closeTo(2500, 0.01));
    }
  });

  test('the first day with two weigh-in days already moves by the cap', () {
    // No ramp-up: a third of the gap would be 200, the cap is 150 / 7.
    final estimates = _estimate(
      _steadyDays(count: 1, intakeKcal: 3100, startWeightKg: 80),
      seedKcal: 2500,
    );

    expect(estimates.single.tdeeKcal, closeTo(2500 + _dailyCap, 0.001));
  });

  test('caps the daily change at 150 kcal per week from the first day on', () {
    final estimates = _estimate(
      _steadyDays(count: 40, intakeKcal: 4000, startWeightKg: 80),
    );

    for (var day = 0; day < estimates.length; day++) {
      final before = day == 0 ? 2500 : estimates[day - 1].tdeeKcal;
      expect(estimates[day].tdeeKcal - before, closeTo(_dailyCap, 0.001));
    }
  });

  test('holds while 4 of the last 7 days have no intake', () {
    final logged = _steadyDays(count: 30, intakeKcal: 2500, startWeightKg: 80);
    final estimates = _estimate([
      ...logged,
      for (var day = 0; day < 4; day++) (intakeKcal: null, weightKg: 79.0),
    ]);

    expect(estimates[32].isHolding, isFalse);
    expect(estimates[33].isHolding, isTrue);
    expect(estimates[33].tdeeKcal, estimates[32].tdeeKcal);
  });

  test('ignores implausible intake and weights', () {
    final estimates = _estimate([
      ..._steadyDays(count: 30, intakeKcal: 2500, startWeightKg: 80),
      (intakeKcal: 0, weightKg: 20),
      (intakeKcal: 60000, weightKg: 80),
    ]);

    expect(estimates.last.tdeeKcal, closeTo(2500, 1));
  });

  test('never drops below the floor', () {
    final estimates = _estimate(
      _steadyDays(count: 60, intakeKcal: 600, startWeightKg: 80),
      seedKcal: 1200,
      floorKcal: 1100,
      plannedIntakeKcal: 600,
    );

    expect(estimates.last.tdeeKcal, 1100);
  });

  test('has no measured value on a day without intake', () {
    final estimates = _estimate([
      ..._steadyDays(count: 10, intakeKcal: 2500, startWeightKg: 80),
      (intakeKcal: null, weightKg: 80),
    ]);

    expect(estimates[9].measuredTdeeKcal, isNotNull);
    expect(estimates.last.measuredTdeeKcal, isNull);
  });

  group('weigh-in days', () {
    test('holds on the first day with one weigh-in day and moves on the '
        'second', () {
      final estimates = _estimate(
        _steadyDays(count: 3, intakeKcal: 3100, startWeightKg: 80),
        weightBeforeStartKg: null,
      );

      expect(estimates[0].isHolding, isTrue);
      expect(estimates[0].tdeeKcal, 2500);
      expect(estimates[1].isHolding, isFalse);
      expect(estimates[1].tdeeKcal, closeTo(2500 + _dailyCap, 0.001));
    });

    test('the weight before the start day is the first weigh-in day', () {
      final estimates = _estimate(
        _steadyDays(count: 1, intakeKcal: 3100, startWeightKg: 80),
      );

      expect(estimates.single.isHolding, isFalse);
      expect(estimates.single.tdeeKcal, greaterThan(2500));
    });

    test('a weight under 25 kg is no weigh-in day', () {
      final estimates = _estimate([
        for (var day = 0; day < 30; day++) (intakeKcal: 3100.0, weightKg: 24.9),
      ], weightBeforeStartKg: 20);

      for (final estimate in estimates) {
        expect(estimate.isHolding, isTrue);
        expect(estimate.tdeeKcal, 2500);
      }
    });

    test('a weight under 25 kg before the start day does not count', () {
      final withSmall = _estimate([
        (intakeKcal: 3100.0, weightKg: 80.0),
      ], weightBeforeStartKg: 24);
      final withNone = _estimate([
        (intakeKcal: 3100.0, weightKg: 80.0),
      ], weightBeforeStartKg: null);

      expect(withSmall.single.isHolding, isTrue);
      expect(withSmall.single.tdeeKcal, 2500);
      expect(withNone.single.isHolding, isTrue);
    });

    test('a weight under 25 kg on a day does not reset the days without a '
        'weigh-in', () {
      final estimates = _estimate([
        for (var day = 0; day < 2; day++) (intakeKcal: 3100.0, weightKg: 80.0),
        for (var day = 0; day < 20; day++) (intakeKcal: 3100.0, weightKg: 20.0),
      ]);

      // Day 2 is the first day without a weigh-in; the 14th is day 15.
      expect(estimates[14].isHolding, isFalse);
      expect(estimates[15].isHolding, isTrue);
      expect(estimates[21].tdeeKcal, estimates[15].tdeeKcal);
    });

    test('holds from the 14th day in a row without a weigh-in, and a new '
        'weigh-in ends the hold', () {
      final estimates = _estimate([
        for (var day = 0; day < 5; day++) (intakeKcal: 3100.0, weightKg: 80.0),
        for (var day = 0; day < 16; day++) (intakeKcal: 3100.0, weightKg: null),
        (intakeKcal: 3100.0, weightKg: 80.0),
      ]);

      // Days 5 to 17 are the 1st to 13th day without a weigh-in.
      expect(estimates[17].isHolding, isFalse);
      expect(estimates[18].isHolding, isTrue);
      expect(estimates[18].tdeeKcal, estimates[17].tdeeKcal);
      expect(estimates[20].tdeeKcal, estimates[17].tdeeKcal);
      expect(estimates[21].isHolding, isFalse);
      expect(estimates[21].tdeeKcal, greaterThan(estimates[20].tdeeKcal));
    });
  });

  group('hold', () {
    test(
      'the level and the trend go on while the TDEE holds for missing food',
      () {
        final estimates = _estimate([
          for (var day = 0; day < 10; day++)
            (intakeKcal: 2500.0, weightKg: 80.0),
          // From the fourth day without food the TDEE holds; the scale falls.
          for (var day = 0; day < 8; day++)
            (intakeKcal: null, weightKg: 80.0 - 0.3 * (day + 1)),
        ]);

        final held = estimates.skip(13).toList();
        expect(held, isNotEmpty);
        for (final estimate in held) {
          expect(estimate.isHolding, isTrue);
          expect(estimate.tdeeKcal, held.first.tdeeKcal);
        }
        for (var index = 1; index < held.length; index++) {
          expect(
            held[index].trendKgPerDay,
            lessThan(held[index - 1].trendKgPerDay),
          );
        }
      },
    );

    test('the trend stays while no weight comes in and the TDEE holds', () {
      final estimates = _estimate([
        for (var day = 0; day < 5; day++)
          (intakeKcal: 3100.0, weightKg: 80.0 - 0.1 * day),
        for (var day = 0; day < 20; day++) (intakeKcal: 3100.0, weightKg: null),
      ]);

      final trend = estimates[4].trendKgPerDay;
      for (final estimate in estimates.skip(5)) {
        expect(estimate.trendKgPerDay, trend);
      }
    });

    test('the trend starts from the floored seed', () {
      // Seed 1000 is under the floor 1200: the TDEE starts at 1200 and the plan
      // 1500 expects a gain of 300 / 7700 kg a day. A scale that gains exactly
      // that leaves the trend where it started.
      final estimates = DailyTdeeEstimator.estimate(
        seedKcal: 1000,
        floorKcal: 1200,
        plannedIntakeKcal: 1500,
        weightBeforeStartKg: 80,
        days: [(intakeKcal: 1500.0, weightKg: 80 + 300 / 7700)],
      );

      expect(estimates.single.trendKgPerDay, closeTo(300 / 7700, 1e-9));
      expect(estimates.single.measuredTdeeKcal, closeTo(1200, 0.001));
      expect(estimates.single.tdeeKcal, closeTo(1200, 0.001));
    });

    test('a hold for food and a hold for weigh-ins at the same time', () {
      final estimates = _estimate([
        for (var day = 0; day < 2; day++) (intakeKcal: 3100.0, weightKg: 80.0),
        // Day 2 to 21: no weigh-in. Days 14 to 17 without food as well.
        for (var day = 2; day < 22; day++)
          (intakeKcal: day >= 14 && day < 18 ? null : 3100.0, weightKg: null),
        (intakeKcal: 3100.0, weightKg: 80.0),
      ]);

      // Day 17 holds for both. The food comes back, then 4 of the last 7 days
      // stay empty until day 20.
      expect(estimates[17].isHolding, isTrue);
      expect(estimates[20].isHolding, isTrue);
      // Day 21 has food again in 4 of the last 7 days but still holds for
      // missing weigh-ins.
      expect(estimates[21].isHolding, isTrue);
      expect(estimates[21].tdeeKcal, estimates[17].tdeeKcal);
      // The weigh-in on day 22 ends the hold for weigh-ins; food is fine.
      expect(estimates[22].isHolding, isFalse);
    });

    test('weighing every day does not end the hold for missing food', () {
      final estimates = _estimate([
        for (var day = 0; day < 20; day++)
          (intakeKcal: day >= 12 ? null : 3100.0, weightKg: 80.0),
      ]);

      // Weighed every day, but 4 of the last 7 days have no food.
      expect(estimates[15].isHolding, isTrue);
      expect(estimates[19].isHolding, isTrue);
      expect(estimates[19].tdeeKcal, estimates[15].tdeeKcal);
    });
  });
}
