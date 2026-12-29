import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/domain/progress_way.dart';

import 'tiles_harness.dart';

final _today = DateTime(2026, 12, 29);

ProgressWay _way(
  double trendKg,
  double? pace, {
  CalorieCalculatorProfile? profile = tilesProfile,
}) => ProgressWay.of(
  trendKg: trendKg,
  paceKgPerWeek: pace,
  profile: profile,
  today: _today,
);

void main() {
  for (final (kg, pace, state, arrival) in [
    (77.5, -0.7, ProgressWayState.towards, DateTime(2027, 2, 2)),
    (77.5, 0.0, ProgressWayState.still, null),
    (77.5, -0.04, ProgressWayState.still, null),
    (79.0, 0.2, ProgressWayState.away, null),
    (73.9, 0.2, ProgressWayState.reached, null),
    (77.5, -0.1, ProgressWayState.towards, DateTime(2027, 8, 31)),
    (84.0, -0.1, ProgressWayState.towards, null),
    (77.5, null, ProgressWayState.noPace, null),
  ]) {
    test('F5: $kg kg at $pace kg per week is ${state.name}', () {
      final way = _way(kg, pace);
      expect(way.state, state);
      expect(way.arrival, arrival);
    });
  }

  test('F5: gaining turns the directions round', () {
    final gain = tilesProfile.copyWith(
      goalMode: CalorieGoalMode.gain,
      targetWeightKg: 80,
    );
    expect(_way(77, 0.2, profile: gain).state, ProgressWayState.towards);
    expect(_way(77, -0.2, profile: gain).state, ProgressWayState.away);
    expect(_way(80.1, -0.2, profile: gain).state, ProgressWayState.reached);
  });

  test('F5: keeping the weight and no goal have no way', () {
    final keep = tilesProfile.copyWith(goalMode: CalorieGoalMode.maintain);
    expect(_way(77, 0.2, profile: keep).state, ProgressWayState.maintain);
    expect(_way(77, 0.2, profile: null).state, ProgressWayState.noGoal);
  });

  for (final (kg, low, high) in [
    (77.5, 73.3, 74.7),
    (84.0, 72.0, 76.0),
    (74.5, 73.9, 74.1),
  ]) {
    test('F7: from $kg kg the wedge ends at $low to $high kg', () {
      final way = _way(kg, -0.7);
      expect(74 - way.spreadKg, closeTo(low, .001));
      expect(74 + way.spreadKg, closeTo(high, .001));
    });
  }

  test('F7: away from the goal there is no wedge', () {
    expect(_way(79, 0.2).spreadKg, 0);
  });

  for (final (width, days, certainty) in [
    (250.0, 0, ProgressCertainty.fairlySure),
    (251.0, 0, ProgressCertainty.gettingSurer),
    (350.0, 6, ProgressCertainty.gettingSurer),
    (351.0, 0, ProgressCertainty.unsure),
    (200.0, 7, ProgressCertainty.notWeighed),
  ]) {
    test('F8: $width kcal, $days days without a weigh-in: '
        '${certainty.name}', () {
      expect(
        ProgressCertainty.of(halfWidthKcal: width, daysWithoutWeighIn: days),
        certainty,
      );
    });
  }
}
