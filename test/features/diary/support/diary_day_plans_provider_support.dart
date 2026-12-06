// Harness for the tests of `diaryDayPlansProvider`.
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_balance_provider.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_balance_loaded_metrics.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_card_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';

import 'diary_dashboard_test_support.dart';

final dayPlansDay = DateTime(2026, 4, 27);

const DiaryDailyBalanceMetrics dayPlansDaily = DiaryDailyBalanceMetrics(
  bufferAdjustmentKcal: 0,
  realEatenKcal: 0,
  eatenKcal: 0,
  realDayLeftKcal: 2000,
  dayLeftKcal: 2000,
  targetKcal: 2000,
);

CalorieEntry dayPlansEntry(double kcal) => CalorieEntry.create(
  id: 'plan-$kcal',
  userId: 'user-1',
  name: 'Plan',
  mealType: MealType.lunch,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: kcal,
  per100Protein: 10,
  per100Carbs: 20,
  per100Fat: 5,
  loggedAt: dayPlansDay.add(const Duration(hours: 12)),
  createdAt: dayPlansDay,
  updatedAt: dayPlansDay,
);

class DayPlansDashboard extends DiaryDayDashboardController {
  new(this._status);

  final DiaryDayStatus _status;

  @override
  DiaryDayDashboardState build(DateTime selectedDay) =>
      diaryDashboardLoadedStateForTest(
        selectedDay: selectedDay,
        plannedEntries: [dayPlansEntry(300), dayPlansEntry(200)],
        status: _status,
      );
}

final dayPlansNotCounting = DiaryBalanceNotCountingDayData(
  day: dayPlansDay,
  startDate: dayPlansDay,
  daily: dayPlansDaily,
);

DiaryBalanceCardData dayPlansLoadedCard() => DiaryBalanceCardData.loaded(
  loadedMetrics: DiaryBalanceLoadedMetrics(
    selectedDay: dayPlansDay,
    status: DiaryDayStatus.today,
    daily: dayPlansDaily,
    state: const DiaryBalanceLoadedState(
      isPauseDay: false,
      showGameControls: false,
      runWeekNumber: 1,
    ),
  ),
);

ProviderContainer dayPlansContainer({
  DateTime? now,
  DiaryDayStatus status = DiaryDayStatus.today,
  DiaryBalanceCardData? card,
}) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => now ?? DateTime(2026, 4, 27, 12)),
      diaryDayDashboardControllerProvider(dayPlansDay)
          .overrideWith(() => DayPlansDashboard(status)),
      diaryBalanceCardProvider(dayPlansDay)
          .overrideWithValue(card ?? dayPlansLoadedCard()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}
