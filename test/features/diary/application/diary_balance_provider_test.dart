import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_provider.dart';
import 'package:yamt/features/calories/application/daily_nutrition_target_resolver_service.dart';
import 'package:yamt/features/calories/application/day_budget.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_week_balance.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/calories/domain/week_balance_mode.dart';
import 'package:yamt/features/diary/application/diary_balance_provider.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_mappers.dart';
import 'package:yamt/features/diary/domain/diary_macro_targets.dart';

import '../../../helpers/memory_app_preferences.dart';

void main() {
  test(
    'resolve returns scheduled restart for live day with future run start',
    () async {
      final selectedDay = DateTime(2026, 4, 27);
      final restartDate = addLocalDays(selectedDay, 1);

      final data = await _resolveBalanceData(
        selectedDay: selectedDay,
        now: selectedDay.add(const Duration(hours: 12)),
        runState: const BurnWeekRunState.initial().copyWith(
          currentWeekStartDayKey: localDayKey(restartDate),
        ),
        weekOverview: _weekOverview(selectedDay: selectedDay),
      );

      expect(data.scheduledRestart?.startDate, restartDate);
      expect(data.scheduledRestart?.daily.targetKcal, 2000);
      expect(data.practiceDay, isNull);
      expect(data.loadedMetrics, isNull);
    },
  );

  test('resolve returns practice day before future goal start', () async {
    final selectedDay = DateTime(2026, 4, 27);
    final startDate = addLocalDays(selectedDay, 2);

    final data = await _resolveBalanceData(
      selectedDay: selectedDay,
      now: selectedDay.add(const Duration(hours: 12)),
      runState: const BurnWeekRunState.initial(),
      weekOverview: _weekOverview(
        selectedDay: selectedDay,
        goalStartsInFuture: true,
        nextGoalStartDate: startDate,
        futureGoalKcal: 2150,
      ),
    );

    expect(data.scheduledRestart, isNull);
    expect(data.practiceDay?.startDate, startDate);
    expect(data.practiceDay?.daily.targetKcal, 2150);
    expect(data.loadedMetrics, isNull);
  });

  test(
    'resolve returns loaded metrics when no pre-start state applies',
    () async {
      final selectedDay = DateTime(2026, 4, 27);
      final data = await _resolveBalanceData(
        selectedDay: selectedDay,
        now: selectedDay.add(const Duration(hours: 12)),
        runState: const BurnWeekRunState.initial().copyWith(
          currentWeekStartDayKey: localDayKey(selectedDay),
          runWeekNumber: 2,
        ),
        weekOverview: _weekOverview(
          selectedDay: selectedDay,
          dayTotals: const <double>[0, 0, 0, 0, 0, 0, 800],
        ),
        entries: <CalorieEntry>[
          _entry(
            id: 'breakfast',
            day: selectedDay,
            mealType: MealType.breakfast,
            totalKcal: 800,
          ),
        ],
      );

      expect(data.scheduledRestart, isNull);
      expect(data.practiceDay, isNull);
      expect(data.loadedMetrics?.selectedDay, selectedDay);
      expect(data.loadedMetrics?.daily.realEatenKcal, 800);
      expect(data.loadedMetrics?.state.runWeekNumber, 2);
    },
  );

  test('the budget details and the run week follow the goal run, not a '
      'stored Burn Week start', () async {
    final selectedDay = DateTime(2026, 4, 15);
    final staleBurnWeekStart = DateTime(2026, 4, 8);
    // The goal run starts on the selected day.
    final weekBalance = WeekBalance.resolve(
      mode: WeekBalanceMode.carryover,
      weightGoal: CalorieGoalMode.lose,
      today: selectedDay,
      days: [
        for (var index = 0; index < 7; index += 1)
          (
            date: addLocalDays(selectedDay, index),
            goalKcal: 2600,
            eatenKcal: 0,
            hasEntries: false,
            isPauseDay: false,
          ),
      ],
    );
    final weekOverview = _weekOverview(
      selectedDay: selectedDay,
      balanceStartDate: staleBurnWeekStart,
      dayTotals: const <double>[2500, 2600, 2550, 2700, 2600, 2830, 0],
      goalKcal: 2600,
      weekBalance: weekBalance,
    );
    final data = await _resolveBalanceData(
      selectedDay: selectedDay,
      now: selectedDay.add(const Duration(hours: 12)),
      runState: const BurnWeekRunState.initial().copyWith(
        currentWeekStartDayKey: localDayKey(staleBurnWeekStart),
        runWeekNumber: 2,
      ),
      weekOverview: weekOverview,
    );

    final loaded = data.loadedMetrics;
    expect(loaded?.runWeekStart, selectedDay);
    expect(loaded?.budgetDetails?.previousDays, isEmpty);
  });

  group('DiaryBalanceCardData', () {
    final selectedDay = DateTime(2026, 4, 27);
    final now = selectedDay.add(const Duration(hours: 12));

    test('a loaded day counts, with the carryover in its target', () async {
      final data = await _resolveBalanceData(
        selectedDay: selectedDay,
        now: now,
        runState: const BurnWeekRunState.initial().copyWith(
          currentWeekStartDayKey: localDayKey(selectedDay),
          runWeekNumber: 2,
        ),
        weekOverview: _weekOverview(
          selectedDay: selectedDay,
          flexibleGoalKcal: 2300,
        ),
      );

      expect(data.day, selectedDay);
      expect(data.counts, isTrue);
      expect(data.isPauseDay, isFalse);
      expect(data.daily, same(data.loadedMetrics!.daily));
      expect(data.daily.targetKcal, 2300);
    });

    test('a pause day counts and is a pause day', () async {
      final data = await _resolveBalanceData(
        selectedDay: selectedDay,
        now: now,
        runState: const BurnWeekRunState.initial().copyWith(
          currentWeekStartDayKey: localDayKey(selectedDay),
          runWeekNumber: 2,
        ),
        weekOverview: _weekOverview(
          selectedDay: selectedDay,
          lastDayIsPause: true,
        ),
      );

      expect(data.counts, isTrue);
      expect(data.isPauseDay, isTrue);
    });

    test(
      'a practice day does not count and has the goal without carryover',
      () async {
        final data = await _resolveBalanceData(
          selectedDay: selectedDay,
          now: now,
          runState: const BurnWeekRunState.initial(),
          weekOverview: _weekOverview(
            selectedDay: selectedDay,
            flexibleGoalKcal: 1500,
            goalStartsInFuture: true,
            nextGoalStartDate: addLocalDays(selectedDay, 2),
            futureGoalKcal: 2150,
          ),
        );

        expect(data.day, selectedDay);
        expect(data.counts, isFalse);
        expect(data.isPauseDay, isFalse);
        expect(data.daily, same(data.practiceDay!.daily));
        expect(data.daily.targetKcal, 2150);
      },
    );

    test('a day before a restart does not count and has the goal without '
        'carryover', () async {
      final data = await _resolveBalanceData(
        selectedDay: selectedDay,
        now: now,
        runState: const BurnWeekRunState.initial().copyWith(
          currentWeekStartDayKey: localDayKey(addLocalDays(selectedDay, 1)),
        ),
        weekOverview: _weekOverview(
          selectedDay: selectedDay,
          flexibleGoalKcal: 2300,
        ),
      );

      expect(data.day, selectedDay);
      expect(data.counts, isFalse);
      expect(data.isPauseDay, isFalse);
      expect(data.daily, same(data.scheduledRestart!.daily));
      expect(data.daily.targetKcal, 2000);
    });
  });

  group('diaryDayBudgetKcal', () {
    final day = DateTime(2026, 11, 13);

    Future<double?> budget(CalorieWeekOverview week) {
      final container = ProviderContainer(
        overrides: [
          calorieWeekOverviewForWindowProvider(day)
              .overrideWith((ref) async => week),
        ],
      );
      addTearDown(container.dispose);
      return container.read(diaryDayBudgetKcalProvider(day).future);
    }

    test('is the goal of an ordinary day', () async {
      expect(await budget(_weekOverview(selectedDay: day)), 2000);
    });

    test('is null on a pause day', () async {
      expect(
        await budget(_weekOverview(selectedDay: day, lastDayIsPause: true)),
        isNull,
      );
    });

    test('is the goal that starts later on a practice day', () async {
      final week = _weekOverview(
        selectedDay: day,
        goalStartsInFuture: true,
        nextGoalStartDate: addLocalDays(day, 2),
        futureGoalKcal: 2150,
      );

      expect(await budget(week), 2150);
    });

    test('carries the carryover into the budget', () async {
      final week = _weekOverview(selectedDay: day, flexibleGoalKcal: 1743);

      expect(await budget(week), 1743);
    });
  });
}

Future<DiaryBalanceCardData> _resolveBalanceData({
  required DateTime selectedDay,
  required DateTime now,
  required BurnWeekRunState runState,
  required CalorieWeekOverview weekOverview,
  List<CalorieEntry> entries = const <CalorieEntry>[],
}) async {
  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
    ],
  );
  addTearDown(container.dispose);
  final budget = resolveDayBudget(
    week: weekOverview,
    nutrition: container.read(dailyNutritionTargetResolverProvider),
  );
  final delta = budget.carryoverMacroDelta;
  return DiaryBalanceSource.fromDashboardData(
    DiaryDayDashboardData(
      selectedDay: normalizeLocalDay(selectedDay),
      refreshedAt: now,
      weekOverview: weekOverview,
      selectedDayEntries: entries,
      plannedEntries: const <CalorieEntry>[],
      status: DiaryDayStatus.of(
        day: selectedDay,
        today: now,
        isPreviousDayClosed: weekOverview.isPreviousDayClosed,
      ),
      runState: runState,
      mealSections: buildDiaryDashboardMealSections(
        entries,
        plannedEntries: const <CalorieEntry>[],
        countsPlans: false,
      ),
      nutritionBars: buildDiaryDashboardNutritionBars(
        entries,
        budget.goalKcal,
        macroTargets: DiaryMacroTargets(
          carbs: budget.target.carbsGrams,
          protein: budget.target.proteinGrams,
          fat: budget.target.fatGrams,
        ),
      ),
      carryoverMacroDelta: DiaryMacroTargets(
        carbs: delta.carbs,
        protein: delta.protein,
        fat: delta.fat,
      ),
    ),
  ).resolve(now: now);
}

CalorieWeekOverview _weekOverview({
  required DateTime selectedDay,
  List<double> dayTotals = const <double>[0, 0, 0, 0, 0, 0, 0],
  double goalKcal = 2000,
  DateTime? balanceStartDate,
  bool goalStartsInFuture = false,
  DateTime? nextGoalStartDate,
  double? futureGoalKcal,
  bool lastDayIsPause = false,
  double? flexibleGoalKcal,
  WeekBalance? weekBalance,
}) {
  final normalizedSelectedDay = normalizeLocalDay(selectedDay);
  final days = [
    for (var offset = 6; offset >= 0; offset -= 1)
      CalorieWeekDayOverview(
        date: addLocalDays(normalizedSelectedDay, -offset),
        totalKcal: dayTotals[6 - offset],
        goalKcal: goalKcal,
        entryCount: dayTotals[6 - offset] > 0 ? 1 : 0,
        isPauseDay: lastDayIsPause && offset == 0,
      ),
  ];
  final totalConsumedKcal = days.fold<double>(
    0,
    (sum, day) => sum + day.totalKcal,
  );
  final totalGoalKcal = days.fold<double>(0, (sum, day) => sum + day.goalKcal);
  return CalorieWeekOverview(
    isPreviousDayClosed: false,
    days: days,
    totalConsumedKcal: totalConsumedKcal,
    totalGoalKcal: totalGoalKcal,
    remainingKcal: totalGoalKcal - totalConsumedKcal,
    balanceStartDate:
        balanceStartDate ?? addLocalDays(normalizedSelectedDay, -6),
    carryoverBeforeTodayKcal: 0,
    todayFlexibleGoalKcal: flexibleGoalKcal ?? goalKcal,
    goalStartsInFuture: goalStartsInFuture,
    nextGoalStartDate: nextGoalStartDate,
    futureGoalKcal: futureGoalKcal,
    weekBalance: weekBalance,
  );
}

CalorieEntry _entry({
  required String id,
  required DateTime day,
  required MealType mealType,
  required double totalKcal,
}) {
  final loggedAt = day.add(const Duration(hours: 8));
  return CalorieEntry(
    isQuickEntry: false,
    id: id,
    userId: 'user-1',
    name: id,
    mealType: mealType,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: totalKcal,
    per100Protein: 0,
    per100Carbs: 0,
    per100Fat: 0,
    totalKcal: totalKcal,
    totalProtein: 0,
    totalCarbs: 0,
    totalFat: 0,
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
}
