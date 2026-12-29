import 'package:flutter_riverpod/misc.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/progress/application/progress_intake_provider.dart';
import 'package:yamt/features/progress/application/progress_trends_provider.dart';
import 'package:yamt/features/progress/domain/progress_day.dart';
import 'package:yamt/features/progress/domain/progress_intake.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/domain/progress_way.dart';

import 'tiles_harness.dart';

/// Today of the examples.
final examplesToday = DateTime(2026, 12, 29);

/// One day, [back] days before today.
ProgressTrendDay trendDay(
  int back, {
  double? weightKg,
  double? trendKg = 78,
  double? eatenKcal,
  ProgressMacros macros = (fat: 80, carbs: 240, protein: 160),
  bool isPauseDay = false,
  double? tdeeKcal = 2585,
  double? halfWidthKcal = 205,
}) => ProgressTrendDay(
  day: DateTime(2026, 12, 29 - back),
  weightKg: weightKg,
  trendKg: trendKg,
  eatenKcal: eatenKcal,
  macros: eatenKcal == null ? null : macros,
  isPauseDay: isPauseDay,
  tdeeKcal: tdeeKcal,
  tdeeHalfWidthKcal: halfWidthKcal,
);

/// Trends of [days], oldest first, with the way from the last trend weight at
/// [pace].
ProgressTrends trendsOf(
  List<ProgressTrendDay> days, {
  double? pace = -0.3,
  CalorieCalculatorProfile? profile = tilesProfile,
  int? daysWithoutWeighIn = 0,
  bool isCheckInOpen = false,
}) {
  final trendKg = days.last.trendKg;
  return ProgressTrends(
    days: days,
    way: trendKg == null
        ? null
        : ProgressWay.of(
            trendKg: trendKg,
            paceKgPerWeek: pace,
            profile: profile,
            today: examplesToday,
          ),
    daysWithoutWeighIn: daysWithoutWeighIn,
    nextCheckInDay: DateTime(2027),
    isCheckInOpen: isCheckInOpen,
    today: examplesToday,
    daysSinceWeighInBefore: null,
  );
}

/// Shows [trends] for the running goal.
Override trendsOverride(ProgressTrends trends) =>
    progressTrendsProvider(ProgressScope.goal)
        .overrideWith((ref) async => trends);

/// One day of the week from 25 to 31 December; `null` kcal is no entry.
ProgressDay weekDay(
  int dayOfMonth,
  double? eaten,
  double goal, {
  bool isPause = false,
  DateTime? today,
}) => ProgressDay(
  day: DateTime(2026, 12, dayOfMonth),
  eatenKcal: eaten ?? 0,
  proteinGrams: eaten == null ? 0 : 156,
  carbsGrams: eaten == null ? 0 : 232,
  fatGrams: eaten == null ? 0 : 78,
  goalKcal: goal,
  proteinGoalGrams: 158,
  carbsGoalGrams: 238,
  fatGoalGrams: 75,
  isTrainingDay: goal > 2200,
  isPauseDay: isPause,
  hasEntries: eaten != null,
  isFuture: DateTime(2026, 12, dayOfMonth).isAfter(today ?? examplesToday),
);

/// The week of the table in F11.
List<ProgressDay> weekExample() => [
  weekDay(25, 2310, 2400),
  weekDay(26, 2105, 2120),
  weekDay(27, 2420, 2400),
  weekDay(28, 2190, 2120),
  weekDay(29, 1480, 2400),
  weekDay(30, null, 2120),
  weekDay(31, null, 2400),
];

/// Shows the week of [days], which are also the days of the comparison.
Override weekOverride(
  List<ProgressDay> days, {
  bool isGaining = false,
  DateTime? today,
}) => progressIntakeProvider(ProgressScope.goal).overrideWith(
  (ref) async => ProgressIntake.fromDays(
    days: days,
    weekStart: DateTime(2026, 12, 25),
    weekEnd: DateTime(2026, 12, 31),
    comparisonStart: tilesGoalStart,
    comparisonEnd: today ?? examplesToday,
    today: today ?? examplesToday,
    isGaining: isGaining,
  ),
);
