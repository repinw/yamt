// The budget details read the carryover from the week balance of the run and
// only add the day's own numbers; the carryover rule itself is tested in
// test/features/calories/domain/calorie_week_balance_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_week_balance.dart';
import 'package:yamt/features/calories/domain/week_balance_mode.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_budget_details_data.dart';
import 'package:yamt/features/diary/domain/diary_macro_targets.dart';

/// Monday, the first day of the run.
final DateTime _monday = DateTime(2026, 4, 13);

DateTime _day(int index) => addLocalDays(_monday, index);

const _noMacroDelta = DiaryMacroTargets(carbs: 0, protein: 0, fat: 0);

/// The run with today at [todayIndex]; [eaten] maps a day index to its kcal,
/// a missing day has no entries.
WeekBalance _run({
  required int todayIndex,
  Map<int, double> eaten = const {},
  Set<int> pauseDays = const {},
  WeekBalanceMode mode = WeekBalanceMode.carryover,
  bool isTodayClosed = false,
}) => WeekBalance.resolve(
  mode: mode,
  weightGoal: CalorieGoalMode.lose,
  today: _day(todayIndex).add(const Duration(hours: 10)),
  isTodayClosed: isTodayClosed,
  days: [
    for (var index = 0; index < 7; index += 1)
      (
        date: _day(index),
        goalKcal: 2000,
        eatenKcal: eaten[index] ?? 0,
        hasEntries: eaten.containsKey(index),
        isPauseDay: pauseDays.contains(index),
      ),
  ],
);

/// The details of the day at [index] of [weekBalance], with metrics that
/// take its carryover as the week overview does.
DiaryDailyBudgetDetailsData _details(
  WeekBalance? weekBalance,
  int index, {
  bool isPauseDay = false,
  double baseGoalKcal = 2000,
  double unadjustedBaseGoalKcal = 0,
}) {
  final carryover = weekBalance?.dayOf(_day(index))?.carryoverKcal ?? 0;
  return DiaryDailyBudgetDetailsData.from(
    weekBalance: weekBalance,
    selectedDayOverview: CalorieWeekDayOverview(
      date: _day(index),
      totalKcal: 500,
      goalKcal: baseGoalKcal,
      baseGoalKcal: unadjustedBaseGoalKcal,
      entryCount: 1,
    ),
    metrics: DiaryDailyBalanceMetrics(
      bufferAdjustmentKcal: 0,
      realEatenKcal: 500,
      eatenKcal: 500,
      realDayLeftKcal: baseGoalKcal + carryover - 500,
      dayLeftKcal: baseGoalKcal + carryover - 500,
      targetKcal: baseGoalKcal + carryover,
      baseGoalKcal: baseGoalKcal,
      carryoverKcal: carryover,
    ),
    isPauseDay: isPauseDay,
    carryoverMacroDelta: _noMacroDelta,
  );
}

void main() {
  group('DiaryDailyBudgetDetailsData.from', () {
    test('lists the finished days of the run and spreads their balance', () {
      final data = _details(
        _run(todayIndex: 2, eaten: {0: 1800, 1: 1900, 2: 500}),
        2,
      );

      expect(data.carriesOver, isTrue);
      expect(
        [for (final day in data.previousDays) day.date],
        [_day(0), _day(1)],
      );
      expect(
        [for (final day in data.previousDays) day.finishedBalanceKcal],
        [200, 100],
      );
      expect(data.totalCarryoverBeforeTodayKcal, 300);
      expect(data.remainingRunDays, 5);
      expect(data.carryoverKcal, 60);
      expect(data.wasSafetyCapActive, isFalse);
    });

    test('a pause day and a day without entries add nothing', () {
      final data = _details(
        _run(todayIndex: 2, eaten: {0: 2500, 2: 500}, pauseDays: {0}),
        2,
      );

      expect(data.previousDays, hasLength(2));
      expect(data.previousDays[0].isPauseDay, isTrue);
      expect(
        [for (final day in data.previousDays) day.finishedBalanceKcal],
        [0, 0],
      );
      expect(data.totalCarryoverBeforeTodayKcal, 0);
      expect(data.remainingRunDays, 5);
    });

    test('the first day of the run has no previous days', () {
      final data = _details(_run(todayIndex: 0, eaten: {0: 500}), 0);

      expect(data.previousDays, isEmpty);
      expect(data.totalCarryoverBeforeTodayKcal, 0);
      expect(data.remainingRunDays, 7);
    });

    test('the formula equals the carryover of the day, also in a run that a '
        'new goal cut short', () {
      final fullRun = _run(todayIndex: 2, eaten: {0: 2300, 1: 2300, 2: 500});
      // A new goal from Thursday: the run keeps the budgets of the full run
      // and holds only its own days.
      final cutRun = WeekBalance(
        mode: fullRun.mode,
        weightGoal: fullRun.weightGoal,
        days: fullRun.days.take(3).toList(),
      );

      for (final weekBalance in [fullRun, cutRun]) {
        final data = _details(weekBalance, 2);
        expect(
          (data.totalCarryoverBeforeTodayKcal / data.remainingRunDays).round(),
          data.carryoverKcal,
        );
      }
      expect(_details(cutRun, 2).remainingRunDays, 5);
    });

    test('a closed tomorrow lists today among the finished days', () {
      final data = _details(
        _run(
          todayIndex: 3,
          eaten: {0: 1800, 1: 2300, 3: 1500},
          isTodayClosed: true,
        ),
        4,
      );

      expect(data.previousDays.last.date, _day(3));
      expect(
        data.previousDays.fold<double>(
          0,
          (sum, day) => sum + day.finishedBalanceKcal,
        ),
        data.totalCarryoverBeforeTodayKcal,
      );
      expect(data.totalCarryoverBeforeTodayKcal, 400);
      expect(data.remainingRunDays, 3);
      expect(
        (data.totalCarryoverBeforeTodayKcal / data.remainingRunDays).round(),
        data.carryoverKcal,
      );
    });

    test('without the carryover mode there is no safety rule', () {
      final data = _details(
        _run(todayIndex: 2, eaten: {0: 4000}, mode: WeekBalanceMode.show),
        2,
      );

      expect(data.carriesOver, isFalse);
      expect(data.wasSafetyCapActive, isFalse);
    });

    test('a cut of a negative balance shows the safety rule', () {
      final data = _details(_run(todayIndex: 5, eaten: {0: 4000, 5: 500}), 5);

      expect(data.totalCarryoverBeforeTodayKcal, -2000);
      expect(data.remainingRunDays, 2);
      expect(data.carryoverKcal, -350);
      expect(data.wasSafetyCapActive, isTrue);
    });

    test('a pause day shows no safety rule', () {
      final data = _details(
        _run(todayIndex: 5, eaten: {0: 4000}, pauseDays: {5}),
        5,
        isPauseDay: true,
      );

      expect(data.wasSafetyCapActive, isFalse);
    });

    test('without a run there is nothing to explain', () {
      final data = _details(null, 2);

      expect(data.carriesOver, isFalse);
      expect(data.previousDays, isEmpty);
      expect(data.totalCarryoverBeforeTodayKcal, 0);
      expect(data.wasSafetyCapActive, isFalse);
    });

    test('populates calorie cycling fields for a rest day', () {
      final data = _details(
        _run(todayIndex: 0, eaten: {0: 500}, mode: WeekBalanceMode.show),
        0,
        baseGoalKcal: 2403,
        unadjustedBaseGoalKcal: 2553,
      );

      expect(data.unadjustedBaseGoalKcal, 2553);
      expect(data.cyclingAdjustmentKcal, -150);
      expect(data.hasCyclingAdjustment, isTrue);
      expect(data.isTrainingDay, isFalse);
      expect(data.baseGoalKcal, 2403);
    });

    test('populates calorie cycling fields for a training day', () {
      final data = _details(
        _run(todayIndex: 0, eaten: {0: 500}, mode: WeekBalanceMode.show),
        0,
        baseGoalKcal: 2753,
        unadjustedBaseGoalKcal: 2553,
      );

      expect(data.cyclingAdjustmentKcal, 200);
      expect(data.hasCyclingAdjustment, isTrue);
      expect(data.isTrainingDay, isTrue);
    });

    test('without an unadjusted base goal there is no cycling', () {
      final data = _details(_run(todayIndex: 0, eaten: {0: 500}), 0);

      expect(data.unadjustedBaseGoalKcal, isNull);
      expect(data.cyclingAdjustmentKcal, 0);
      expect(data.hasCyclingAdjustment, isFalse);
    });
  });
}
