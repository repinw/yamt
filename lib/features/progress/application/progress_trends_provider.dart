import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/application/daily_tdee_provider.dart';
import 'package:yamt/features/calories/domain/calorie_balance_cycle.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_extensions.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/health/domain/recent_weight_trend.dart';
import 'package:yamt/features/health/domain/weight_trend_calculator.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_tdee_range.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/domain/progress_way.dart';
import 'package:yamt/features/progress/domain/progress_weight_rate.dart';

part 'progress_trends_provider.g.dart';

/// Weight, Verbrauch, and its probable range per day of [scope], with the way
/// to the goal.
@riverpod
Future<ProgressTrends> progressTrends(Ref ref, ProgressScope scope) async {
  final tdee = await ref.watch(dailyTdeeProvider.future);
  final settings = tdee.settings;
  final today = normalizeLocalDay(tdee.today);
  final period = ProgressPeriod.of(
    settings: settings,
    scope: scope,
    today: today,
  );
  // Without a goal, or before a goal that starts later, the days before
  // today show.
  final firstDay = period.start.isAfter(period.end)
      ? period.chartStart
      : period.start;
  if (!ref.mounted) {
    throw StateError('Progress trends provider was disposed.');
  }
  // The Verbrauch reads the diary from the first goal on; the days may start
  // before it.
  final startDay = tdee.startDay;
  final entriesByDay = startDay != null && !firstDay.isBefore(startDay)
      ? tdee.entriesByDay
      : (await ref.watch(calorieEntriesFromProvider(firstDay).future))
            .groupByDiaryDayKey();
  final weights = tdee.weights;
  final lastTrendKg = weights.trendOnOrBefore(period.end);
  final isPast = scope is ProgressPastGoalScope;
  final lastWeighIn = _lastWeighIn(weights, upTo: period.end);
  final weighInBefore = _lastWeighIn(weights, upTo: previousLocalDay(firstDay));
  return ProgressTrends(
    days: _days(
      tdee,
      entriesByDay: entriesByDay,
      firstDay: firstDay,
      lastDay: period.end,
    ),
    way: lastTrendKg == null
        ? null
        : ProgressWay.of(
            trendKg: lastTrendKg,
            // The way to the goal goes on at the pace of now; earlier goals
            // and all goals only look back.
            paceKgPerWeek: scope == ProgressScope.goal
                ? _paceOfNow(tdee, today)
                : ProgressWeightRate.of(
                    weights,
                    start: period.start,
                    end: period.end,
                  )?.kgPerWeek,
            profile: scope == ProgressScope.goal
                ? settings.calculatorProfile
                : null,
            today: today,
          ),
    daysWithoutWeighIn: lastWeighIn == null
        ? null
        : localDaysBetween(lastWeighIn, period.end),
    nextCheckInDay: isPast || !settings.hasGoal
        ? null
        : addLocalDays(
            resolveCalorieGoalRunStartDate(settings: settings, day: today),
            calorieGoalRunLengthDays,
          ),
    isCheckInOpen: !isPast && settings.pendingWeeklyCheckIn != null,
    today: today,
    daysSinceWeighInBefore: weighInBefore == null
        ? null
        : localDaysBetween(weighInBefore, firstDay),
  );
}

/// The day of the last weigh-in up to [upTo], also when it lies before the
/// chosen goal.
DateTime? _lastWeighIn(DailyWeightSeries weights, {required DateTime upTo}) {
  final last = weights.lastDay;
  if (last == null || weights.trendOnOrBefore(upTo) == null) return null;
  // A trend on or before the day means that a weigh-in lies there, too.
  var day = last.isAfter(upTo) ? upTo : last;
  while (weights.rawByDay[localDayKey(day)] == null) {
    day = previousLocalDay(day);
  }
  return day;
}

/// The pace of the last days, or `null` while the weights cover too few days
/// or the last weigh-in lies before them.
double? _paceOfNow(DailyTdee tdee, DateTime today) {
  final weights = tdee.weights;
  final lastWeighIn = weights.lastDay;
  if (lastWeighIn == null ||
      localDaysBetween(lastWeighIn, today) >=
          WeightTrendCalculator.slopeWindowDays ||
      ProgressWeightRate.of(
            weights,
            start: addLocalDays(
              lastWeighIn,
              1 - WeightTrendCalculator.slopeWindowDays,
            ),
            end: today,
          ) ==
          null) {
    return null;
  }
  return RecentWeightTrend.fromSeries(weights, today: today).trendKgPerWeek;
}

/// The days from [firstDay] to [lastDay].
///
/// The probable range narrows from the first day of the Verbrauch on, so it
/// is worked out from there, also when the chosen goal started later.
List<ProgressTrendDay> _days(
  DailyTdee tdee, {
  required Map<String, List<CalorieEntry>> entriesByDay,
  required DateTime firstDay,
  required DateTime lastDay,
}) {
  final weights = tdee.weights;
  final eatenByDay = {
    for (final MapEntry(:key, value: entries) in entriesByDay.entries)
      if (entries.isNotEmpty) key: _eaten(entries),
  };
  Iterable<DateTime> range(DateTime from) sync* {
    for (var day = from; !day.isAfter(lastDay); day = nextLocalDay(day)) {
      yield day;
    }
  }

  final withTdee = [
    for (final day in range(tdee.startDay ?? firstDay))
      if (tdee.byDay[localDayKey(day)] != null) day,
  ];
  final halfWidths = progressTdeeHalfWidths([
    for (final day in withTdee)
      if (localDayKey(day) case final key)
        (
          eatenKcal: tdee.settings.isPauseDay(day)
              ? null
              : eatenByDay[key]?.kcal,
          weightKg: weights.rawByDay[key],
          tdeeKcal: tdee.byDay[key]?.tdeeKcal,
          measuredKcal: tdee.byDay[key]?.measuredTdeeKcal,
        ),
  ]);
  final widthByDay = {
    for (final (index, day) in withTdee.indexed)
      localDayKey(day): halfWidths[index],
  };
  return List.unmodifiable([
    for (final day in range(firstDay))
      if (localDayKey(day) case final key)
        ProgressTrendDay(
          day: day,
          weightKg: weights.rawByDay[key],
          trendKg: weights.trendOnOrBefore(day),
          eatenKcal: eatenByDay[key]?.kcal,
          macros: eatenByDay[key]?.macros,
          isPauseDay: tdee.settings.isPauseDay(day),
          tdeeKcal: tdee.byDay[key]?.tdeeKcal,
          tdeeHalfWidthKcal: widthByDay[key],
        ),
  ]);
}

({double kcal, ProgressMacros macros}) _eaten(List<CalorieEntry> entries) {
  double sum(double Function(CalorieEntry entry) value) =>
      entries.fold<double>(0, (total, entry) => total + value(entry));
  return (
    kcal: sum((entry) => entry.totalKcal),
    macros: (
      fat: sum((entry) => entry.totalFat),
      carbs: sum((entry) => entry.totalCarbs),
      protein: sum((entry) => entry.totalProtein),
    ),
  );
}
