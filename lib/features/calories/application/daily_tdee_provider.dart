import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/application/daily_tdee_series.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_extensions.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/daily_tdee_estimator.dart';
import 'package:yamt/features/health/application/weight_series_provider.dart';
import 'package:yamt/features/health/domain/weight_trend_calculator.dart';

part 'daily_tdee_provider.g.dart';

/// The inputs of the daily TDEE from the first goal through today, and the
/// daily TDEE they give.
@immutable
class DailyTdee {
  /// Creates the daily TDEE of [settings] through [today].
  const new({
    required this.settings,
    required this.today,
    required this.startDay,
    required this.entriesByDay,
    required this.weights,
    required this.byDay,
  });

  /// The stored goal settings.
  final CalorieGoalSettings settings;

  /// Today's diary day.
  final DateTime today;

  /// The first day of the daily TDEE, or `null` without a counting goal.
  final DateTime? startDay;

  /// The diary entries from [startDay] on, by diary day key; empty without a
  /// [startDay].
  final Map<String, List<CalorieEntry>> entriesByDay;

  /// Every weight of the user.
  final DailyWeightSeries weights;

  /// The daily TDEE from [startDay] through [today], by diary day key.
  final Map<String, DailyTdeeEstimate> byDay;

  /// The daily TDEE from [startDay] through [endDay], by diary day key. Days
  /// from [today] on hold the last value.
  Map<String, DailyTdeeEstimate> through(DateTime endDay) {
    final startDay = this.startDay;
    if (startDay == null || !endDay.isAfter(today)) return byDay;
    return DailyTdeeSeries.estimate(
      startDate: startDay,
      endDate: endDay,
      today: today,
      settings: settings,
      entriesByDay: entriesByDay,
      weights: weights,
    );
  }
}

/// The daily TDEE and its inputs, loaded once for every reader.
///
/// The diary entries come live from the local cache first, so a reader sees
/// an unsynced entry at once, and may see an incomplete cache before the
/// server answered.
@riverpod
Future<DailyTdee> dailyTdee(Ref ref) {
  return _loadDailyTdee(
    ref,
    (startDay) => ref.watch(calorieEntriesFromProvider(startDay).future),
  );
}

/// The same daily TDEE as [dailyTdeeProvider], from a server read of the diary
/// entries, for the weekly check-in, which saves what it computes.
///
/// A local entry save recomputes it through the overview revision. A failed
/// read is an error, never an empty diary.
@riverpod
Future<DailyTdee> confirmedDailyTdee(Ref ref) {
  ref.watch(calorieOverviewRevisionProvider);
  return _loadDailyTdee(
    ref,
    (startDay) => ref
        .watch(calorieLogRepositoryProvider)
        .readEntriesInRange(
          startInclusive: startDay,
          endExclusive: nextLocalDay(ref.watch(diaryTodayProvider)),
        ),
  );
}

Future<DailyTdee> _loadDailyTdee(
  Ref ref,
  Future<List<CalorieEntry>> Function(DateTime startDay) readEntries,
) async {
  final today = ref.watch(diaryTodayProvider);
  final settings = await ref.watch(calorieGoalControllerProvider.future);
  if (!ref.mounted) {
    throw StateError('Daily TDEE provider was disposed.');
  }
  final startDay = DailyTdeeSeries.startDay(settings, today);
  final entriesRead = startDay == null
      ? Future.value(const <CalorieEntry>[])
      : readEntries(startDay);
  final weightsRead = ref.watch(weightSeriesProvider.future);
  // `Future.wait` waits for both reads and throws the first original error,
  // which Riverpod retries; the record `.wait` wraps it in an `Error`, which
  // Riverpod never retries.
  final reads = await Future.wait<Object>([entriesRead, weightsRead]);
  final entries = reads[0] as List<CalorieEntry>;
  final weights = reads[1] as DailyWeightSeries;
  if (!ref.mounted) {
    throw StateError('Daily TDEE provider was disposed.');
  }
  final entriesByDay = entries.groupByDiaryDayKey();
  return DailyTdee(
    settings: settings,
    today: today,
    startDay: startDay,
    entriesByDay: entriesByDay,
    weights: weights,
    byDay: startDay == null
        ? const {}
        : DailyTdeeSeries.estimate(
            startDate: startDay,
            endDate: today,
            today: today,
            settings: settings,
            entriesByDay: entriesByDay,
            weights: weights,
          ),
  );
}

/// The diary entries from [startDay] on, from the local cache first.
@riverpod
Stream<List<CalorieEntry>> calorieEntriesFrom(Ref ref, DateTime startDay) {
  return ref.watch(calorieLogRepositoryProvider).watchEntriesFrom(startDay);
}
