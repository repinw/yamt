import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/application/calorie_week_overview_models.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/diary/application/diary_nutrition_bars_data.dart';
import 'package:yamt/features/diary/domain/diary_macro_targets.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_card_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/'
    'diary_home_widget_summary_provider.dart';

import '../../../helpers/auth_user_data_key_session.dart';
import '../support/diary_dashboard_test_support.dart';

void main() {
  final now = DateTime(2026, 9, 22, 12);
  final normalizedDay = normalizeLocalDay(now);

  ProviderContainer containerWith(DiaryDayDashboardState state) {
    final container = ProviderContainer(
      overrides: [
        userDataCipherProvider.overrideWithValue(testUserDataCipher),
        clockProvider.overrideWithValue(() => now),
        diaryDayDashboardControllerProvider(normalizedDay)
            .overrideWith(() => FakeDiaryDayDashboardController(state)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test("is null while today's dashboard has not loaded yet", () {
    final container = containerWith(
      diaryDashboardErrorStateForTest(Exception('boom')),
    );

    expect(container.read(diaryHomeWidgetSummaryProvider), isNull);
  });

  test('uses the daily balance card metrics and the macro bars', () {
    const macros = DiaryNutritionBarsData(
      carbs: 100,
      protein: 80,
      fat: 40,
      goals: DiaryMacroTargets(carbs: 200, protein: 150, fat: 70),
    );
    final container = containerWith(
      diaryDashboardLoadedStateForTest(
        selectedDay: normalizedDay,
        weekOverview: diaryWeekOverviewForTest(
          selectedDay: normalizedDay,
          dayTotals: [0, 0, 0, 0, 0, 0, 1200],
        ),
        nutritionBars: macros,
      ),
    );

    final summary = container.read(diaryHomeWidgetSummaryProvider)!;

    expect(summary.eatenKcal, 1200);
    expect(summary.targetKcal, 2000);
    expect(summary.macros, same(macros));
  });

  test('moves to the new day when the diary day changes at midnight', () {
    final tomorrow = nextLocalDay(normalizedDay);
    var clock = now;
    DiaryDayDashboardState loaded(DateTime day, double eatenKcal) =>
        diaryDashboardLoadedStateForTest(
          selectedDay: day,
          weekOverview: diaryWeekOverviewForTest(
            selectedDay: day,
            dayTotals: [0, 0, 0, 0, 0, 0, eatenKcal],
          ),
        );
    final container = ProviderContainer(
      overrides: [
        userDataCipherProvider.overrideWithValue(testUserDataCipher),
        clockProvider.overrideWithValue(() => clock),
        diaryDayDashboardControllerProvider(normalizedDay).overrideWith(
          () => FakeDiaryDayDashboardController(loaded(normalizedDay, 1200)),
        ),
        diaryDayDashboardControllerProvider(tomorrow).overrideWith(
          () => FakeDiaryDayDashboardController(loaded(tomorrow, 300)),
        ),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(diaryHomeWidgetSummaryProvider, (_, _) {});
    expect(sub.read()!.eatenKcal, 1200);

    clock = tomorrow.add(const Duration(minutes: 1));
    container.read(diaryTodayProvider.notifier).refresh();

    expect(sub.read()!.eatenKcal, 300);
  });

  test('on a day before a scheduled restart it shows the target of the card, '
      'without the carryover', () {
    final base = diaryWeekOverviewForTest(selectedDay: normalizedDay);
    final week = CalorieWeekOverview(
      isPreviousDayClosed: base.isPreviousDayClosed,
      days: base.days,
      totalConsumedKcal: base.totalConsumedKcal,
      totalGoalKcal: base.totalGoalKcal,
      remainingKcal: base.remainingKcal,
      balanceStartDate: base.balanceStartDate,
      carryoverBeforeTodayKcal: 300,
      todayFlexibleGoalKcal: 2300,
      goalStartsInFuture: false,
      nextGoalStartDate: null,
      futureGoalKcal: null,
    );
    final container = containerWith(
      diaryDashboardLoadedStateForTest(
        selectedDay: normalizedDay,
        weekOverview: week,
        runState: const BurnWeekRunState.initial().copyWith(
          currentWeekStartDayKey: localDayKey(nextLocalDay(normalizedDay)),
        ),
      ),
    );

    final summary = container.read(diaryHomeWidgetSummaryProvider)!;
    final card = container.read(diaryBalanceCardProvider(normalizedDay))!;

    expect(card.scheduledRestart, isNotNull);
    expect(summary.targetKcal, card.daily.targetKcal);
    expect(summary.targetKcal, 2000);
  });
}
