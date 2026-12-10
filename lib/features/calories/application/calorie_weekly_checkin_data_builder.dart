import 'dart:developer' show log;

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/'
    'calorie_weekly_checkin_build_models.dart';
import 'package:yamt/features/calories/application/'
    'calorie_weekly_checkin_daily_tdee.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_models.dart';
import 'package:yamt/features/calories/application/'
    'calorie_weekly_checkin_window_evaluator.dart';
import 'package:yamt/features/calories/application/'
    'calorie_weekly_checkin_window_resolver.dart';
import 'package:yamt/features/calories/application/daily_tdee_provider.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_weekly_checkin_snapshot_rules.dart';
import 'package:yamt/features/calories/domain/pending_calorie_goal_weekly_check_in.dart';

const _weeklyCheckInProviderLogName = 'CalorieWeeklyCheckInProvider';

/// Build calorie weekly check-in data.
///
/// With [previewLatestWindow], the latest completed window counts as pending
/// even when it was already decided, so a debug preview can show it.
Future<CalorieWeeklyCheckInData> buildCalorieWeeklyCheckInData(
  Ref ref, {
  bool previewLatestWindow = false,
}) async {
  final settingsFuture = ref.watch(calorieGoalControllerProvider.future);
  final clock = ref.watch(clockProvider);

  final settings = await settingsFuture;
  if (!ref.mounted) {
    throw StateError('Calorie weekly check-in disposed.');
  }
  final today = normalizeLocalDay(clock());
  final pendingWeeklyCheckIn = previewLatestWindow
      ? resolveLatestCompletedCalorieWeeklyCheckIn(
          settings: settings,
          today: today,
        )
      : resolvePendingCalorieWeeklyCheckIn(settings: settings, today: today);
  final freshness = resolveCalorieLearnedTdeeFreshness(
    settings: settings,
    today: today,
  );
  final shouldLoadPendingWindow =
      pendingWeeklyCheckIn != null && !pendingWeeklyCheckIn.isDismissed;
  final shouldRefreshStaleCache =
      pendingWeeklyCheckIn == null &&
      (freshness == CalorieLearnedTdeeFreshness.stale ||
          freshness == CalorieLearnedTdeeFreshness.urgent);
  final cacheWeeklyCheckIn = shouldLoadPendingWindow
      ? pendingWeeklyCheckIn
      : shouldRefreshStaleCache
      ? resolveLatestCompletedCalorieWeeklyCheckIn(
          settings: settings,
          today: today,
        )
      : null;

  if (cacheWeeklyCheckIn == null) {
    return _emptyWeeklyCheckInData(
      pendingWeeklyCheckIn: pendingWeeklyCheckIn,
      freshness: freshness,
      latestLearnedTdeeAt: settings.latestLearnedTdeeChangedAt,
    );
  }

  final loaded = await _loadWindowDayData(
    ref: ref,
    settings: settings,
    pendingWeeklyCheckIn: cacheWeeklyCheckIn,
    today: today,
  );
  final dayData = loaded.dayData;

  return CalorieWeeklyCheckInData(
    pendingWeeklyCheckIn: pendingWeeklyCheckIn,
    cacheWeeklyCheckIn: cacheWeeklyCheckIn,
    shouldAutoOpen: pendingWeeklyCheckIn?.isDismissed == false,
    days: dayData.days,
    calculation: dayData.calculation,
    blockedReason: dayData.blockedReason,
    missingIntakeDays: dayData.missingIntakeDays,
    missingWeightDays: dayData.missingWeightDays,
    freshness: freshness,
    latestLearnedTdeeAt: settings.latestLearnedTdeeChangedAt,
    lowConfidence: dayData.lowConfidence,
    goalBeforeKcal: loaded.goalBeforeKcal,
    inputHash: dayData.inputHash,
    macroWeightKg: dayData.macroWeightKg,
  );
}

CalorieWeeklyCheckInData _emptyWeeklyCheckInData({
  required PendingCalorieGoalWeeklyCheckIn? pendingWeeklyCheckIn,
  required CalorieLearnedTdeeFreshness freshness,
  required DateTime? latestLearnedTdeeAt,
}) {
  return CalorieWeeklyCheckInData(
    pendingWeeklyCheckIn: pendingWeeklyCheckIn,
    shouldAutoOpen: false,
    days: const <CalorieWeeklyCheckInWindowDay>[],
    calculation: null,
    blockedReason: null,
    missingIntakeDays: const <DateTime>[],
    missingWeightDays: const <DateTime>[],
    freshness: freshness,
    latestLearnedTdeeAt: latestLearnedTdeeAt,
    lowConfidence: false,
    goalBeforeKcal: null,
  );
}

/// The day data of the window and the goal before the check-in.
///
/// A ready check-in takes the goal of its calculation. A blocked one reads
/// the same corrected goal from the confirmed daily TDEE, so both show the goal
/// of the window end; without a daily TDEE for that day, the stored goal
/// stands.
Future<({CalorieWeeklyCheckInDayData dayData, double goalBeforeKcal})>
_loadWindowDayData({
  required Ref ref,
  required CalorieGoalSettings settings,
  required PendingCalorieGoalWeeklyCheckIn pendingWeeklyCheckIn,
  required DateTime today,
}) async {
  final dates = resolveCalorieWeeklyCheckInWindowDates(
    settings: settings,
    pendingWeeklyCheckIn: pendingWeeklyCheckIn,
  );
  final tdee = await ref.watch(confirmedDailyTdeeProvider.future);
  if (!ref.mounted) {
    throw StateError('Calorie weekly check-in disposed.');
  }
  final evaluation = evaluateWeeklyCheckInWindow(
    settings: settings,
    dates: dates,
    entriesByDay: tdee.entriesByDay,
    weights: tdee.weights,
  );
  final dayData = evaluation.dayData;
  final calculation = dayData.calculation;
  final windowEnd = pendingWeeklyCheckIn.windowEndDate;
  final goalBeforeKcal =
      calculation?.previousGoalKcal ??
      (tdee.byDay.containsKey(localDayKey(windowEnd))
          ? correctedBaseGoalAtWindowEnd(
              settings: settings,
              windowEnd: windowEnd,
              tdeeByDay: tdee.byDay,
            )
          : goalKcalBeforeWeeklyCheckIn(
              settings: settings,
              checkInWindowStartDate: pendingWeeklyCheckIn.windowStartDate,
            ));
  if (calculation == null) {
    return (dayData: dayData, goalBeforeKcal: goalBeforeKcal);
  }
  if (!kReleaseMode) {
    final daysLabel = dayData.days
        .map((day) {
          return '${localDayKey(day.day)}'
              ':logged=${day.loggedIntakeKcal.toStringAsFixed(2)}'
              ',resolved='
              '${day.resolvedIntakeKcal?.toStringAsFixed(2) ?? 'null'}'
              ',weight=${day.weightKg?.toStringAsFixed(2) ?? 'null'}'
              ',skipped=${day.isSkippedIntakeDay}';
        })
        .join(' | ');
    final message =
        'WEEKLY_TDEE_WINDOW_DEBUG '
        'window=${localDayKey(pendingWeeklyCheckIn.windowStartDate)}'
        '..${localDayKey(pendingWeeklyCheckIn.windowEndDate)} '
        'learningWindow=${localDayKey(dates.learningStartDate)}'
        '..${localDayKey(pendingWeeklyCheckIn.windowEndDate)} '
        'today=${localDayKey(today)} '
        'days=[$daysLabel]';
    log(message, name: _weeklyCheckInProviderLogName);
  }

  return (dayData: dayData, goalBeforeKcal: goalBeforeKcal);
}
