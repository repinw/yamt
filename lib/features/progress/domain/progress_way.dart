import 'package:meta/meta.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';

/// Longest way to the goal, in days, for which a day is named.
const int progressMaxForecastDays = 365;

/// A pace below this, in kg per week, shows as 0.0 and is no movement.
const double progressMinPaceKgPerWeek = 0.05;

/// Share of the way left that the forecast may be off at the goal day.
const double progressForecastShare = 0.2;

/// How the trend weight stands to the goal weight.
enum ProgressWayState {
  /// The trend moves to the goal weight.
  towards,

  /// The trend stands still.
  still,

  /// The trend moves away from the goal weight.
  away,

  /// The trend reached the goal weight.
  reached,

  /// The goal is to keep the weight.
  maintain,

  /// There is a goal weight, but no pace yet.
  noPace,

  /// There is no goal weight to go to.
  noGoal,
}

/// The way from the trend weight of today to the goal weight.
@immutable
class ProgressWay {
  const new _({
    required this.state,
    required this.paceKgPerWeek,
    this.targetKg,
    this.kgLeft,
    this.daysLeft,
    this.arrival,
  });

  /// Works out the way from [trendKg] at [paceKgPerWeek] to the goal of
  /// [profile], counted from [today].
  factory of({
    required double trendKg,
    required double? paceKgPerWeek,
    required CalorieCalculatorProfile? profile,
    required DateTime today,
  }) {
    final target = profile?.targetWeightKg;
    final mode = profile?.goalMode;
    if (mode == CalorieGoalMode.maintain) {
      return ProgressWay._(
        state: ProgressWayState.maintain,
        paceKgPerWeek: paceKgPerWeek,
      );
    }
    if (target == null || mode == null) {
      return ProgressWay._(
        state: ProgressWayState.noGoal,
        paceKgPerWeek: paceKgPerWeek,
      );
    }
    final direction = mode == CalorieGoalMode.lose ? -1 : 1;
    final kgLeft = (target - trendKg) * direction;
    ProgressWay way(ProgressWayState state, {double? days}) => ProgressWay._(
      state: state,
      paceKgPerWeek: paceKgPerWeek,
      targetKg: target,
      kgLeft: kgLeft,
      daysLeft: days,
      arrival: days == null || days > progressMaxForecastDays
          ? null
          : addLocalDays(today, days.round()),
    );
    if (kgLeft <= 0) return way(ProgressWayState.reached);
    if (paceKgPerWeek == null) return way(ProgressWayState.noPace);
    if (paceKgPerWeek.abs() < progressMinPaceKgPerWeek) {
      return way(ProgressWayState.still);
    }
    final towards = paceKgPerWeek * direction;
    if (towards < 0) return way(ProgressWayState.away);
    return way(
      ProgressWayState.towards,
      days: kgLeft / towards * DateTime.daysPerWeek,
    );
  }

  /// How the trend stands to the goal.
  final ProgressWayState state;

  /// How fast the trend changes now, or `null` with too few weights.
  final double? paceKgPerWeek;

  /// The goal weight, or `null` without one to go to.
  final double? targetKg;

  /// Kilograms left to [targetKg]; not above 0 once it is reached.
  final double? kgLeft;

  /// Days left at the pace of now while the trend moves to the goal.
  final double? daysLeft;

  /// Day on which the trend reaches the goal, or `null` when it does not move
  /// there or takes longer than [progressMaxForecastDays].
  final DateTime? arrival;

  /// How far the weight may be off on the goal day, up and down.
  double get spreadKg => state == ProgressWayState.towards
      ? (kgLeft ?? 0) * progressForecastShare
      : 0;
}
