import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/application/diary_today_provider.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_queries.dart';
import 'package:yamt/features/calories/domain/calorie_week_balance.dart';
import 'package:yamt/features/diary/application/diary_balance_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_day_dashboard_controller.dart';

part 'diary_balance_card_provider.g.dart';

/// The resolved balance of [day], read by the budget card and the home
/// widget, so both show the same numbers and move to the new day together.
/// The card adds today's open plans on top when the user counts them
/// (`diaryDayPlansProvider`); the home widget shows what was eaten. `null`
/// while the day's dashboard has not loaded yet.
///
/// Lives in `presentation/` because it derives from the dashboard
/// controller's state.
@riverpod
DiaryBalanceCardData? diaryBalanceCard(Ref ref, DateTime day) {
  final data = ref.watch(
    diaryDayDashboardControllerProvider(day).select((s) => s.data),
  );
  if (data == null) {
    return null;
  }
  return DiaryBalanceSource.fromDashboardData(data)
      .resolve(now: ref.watch(diaryTodayProvider));
}

/// First day of the run week that [day] belongs to, or null while the day's
/// balance has not loaded or the day has no run.
@riverpod
DateTime? diaryRunWeekStart(Ref ref, DateTime day) => ref.watch(
  diaryBalanceCardProvider(day)
      .select((card) => card?.loadedMetrics?.runWeekStart),
);

/// The week balance of the run that holds [day], or null while the day's
/// balance has not loaded or the day has no run.
@riverpod
WeekBalance? diaryWeekBalance(Ref ref, DateTime day) => ref.watch(
  diaryBalanceCardProvider(day)
      .select((card) => card?.loadedMetrics?.weekBalance),
);

/// Whether going over a target on [day] is a miss, which shows in orange: for
/// every weight goal but gaining (K22, K23). A day that belongs to no run,
/// such as a practice day, takes the weight goal from the goal settings.
@riverpod
bool diaryOverIsMiss(Ref ref, DateTime day) {
  final balance = ref.watch(diaryWeekBalanceProvider(day));
  if (balance != null) return balance.overIsMiss;
  return ref.watch(
    calorieGoalControllerProvider.select(
      (settings) =>
          settings.value?.weightGoalForDay(day) != CalorieGoalMode.gain,
    ),
  );
}
