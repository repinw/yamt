import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_day_plans.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_card_provider.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';

part 'diary_after_plan_controller.g.dart';

/// Whether the head counts the open plans of today, so it shows what is
/// left after them ("Nach Plan"). On whenever the diary opens; turning it
/// off is not saved.
@riverpod
class DiaryAfterPlanController extends _$DiaryAfterPlanController {
  @override
  bool build() => true;

  /// Switches between counting the plans and leaving them out.
  void toggle() => state = !state;
}

/// The plans of [day], counted when the user counts them; null while the
/// day loads. A practice day and a scheduled restart have no "Nach Plan"
/// chip, so they offer none: the budget card and the meal headings both
/// follow this one answer.
@riverpod
DiaryDayPlans? diaryDayPlans(Ref ref, DateTime day) {
  final data = ref.watch(diaryDayDashboardControllerProvider(day)).data;
  if (data == null) return null;
  final card = ref.watch(diaryBalanceCardProvider(day));
  return DiaryDayPlans.of(
    data,
    status: DiaryDayStatus.of(
      day: data.selectedDay,
      today: ref.watch(clockProvider)(),
      isPreviousDayClosed: data.weekOverview.isPreviousDayClosed,
    ),
    // The plans of a day the dashboard holds as planned count already.
    offerable:
        !data.status.isPlanned &&
        card?.practiceDay == null &&
        card?.scheduledRestart == null,
    userCounts: ref.watch(diaryAfterPlanControllerProvider),
  );
}
