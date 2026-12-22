import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

/// What the plans of one diary day mean for what the screen shows: whether
/// they are on offer to count ("Nach Plan") and whether the user counts them.
/// The offer follows the day's status, which the dashboard data computes
/// once. Everything that adds open plans to a number reads this value, so the
/// meal headings and the budget card agree.
///
/// A planned day never offers them: its plans are the day itself, and the
/// dashboard already counts them in its meal totals, bars and balance.
class DiaryDayPlans {
  /// Creates the plans of a day.
  const new({
    required this.isOffered,
    required this.counted,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  /// The plans of [data]. [offerable] is false for a day without a "Nach
  /// Plan" chip; [userCounts] is the user's choice to count the plans.
  ///
  /// The plans are on offer on today and on a day after a closed one, when
  /// they carry kcal. A past day's plans are overdue and a planned day's
  /// plans are the day itself. A pause day offers them too, though nothing
  /// counts there.
  factory of(
    DiaryDayDashboardData data, {
    required bool offerable,
    required bool userCounts,
  }) {
    // Reminders of meals with open rows have no kcal to count.
    final plans = [
      for (final plan in data.plannedEntries)
        if (!plan.nutritionPending) plan,
    ];
    final isOffered =
        offerable &&
        plans.isNotEmpty &&
        switch (data.status) {
          DiaryDayStatus.past || DiaryDayStatus.planned => false,
          DiaryDayStatus.today || DiaryDayStatus.afterClosedDay => true,
        };
    var kcal = 0.0;
    var protein = 0.0;
    var carbs = 0.0;
    var fat = 0.0;
    if (isOffered) {
      for (final plan in plans) {
        kcal += plan.totalKcal;
        protein += plan.totalProtein;
        carbs += plan.totalCarbs;
        fat += plan.totalFat;
      }
    }
    return DiaryDayPlans(
      isOffered: isOffered,
      counted: isOffered && userCounts,
      kcal: kcal,
      protein: protein,
      carbs: carbs,
      fat: fat,
    );
  }

  /// Whether the head offers to count the plans of the day.
  final bool isOffered;

  /// Whether the user counts the offered plans, so what is left is shown
  /// after them. Never true unless [isOffered].
  final bool counted;

  /// Whether a meal page starts with its plans counted: as "Nach Plan" stands
  /// where it is shown, and on where it is not.
  bool get startsMealPageWithPlans => !isOffered || counted;

  /// Planned kcal on offer; zero when none are offered.
  final double kcal;

  /// Planned protein in grams on offer.
  final double protein;

  /// Planned carbs in grams on offer.
  final double carbs;

  /// Planned fat in grams on offer.
  final double fat;
}

/// The meal page's start of the switch, for a day whose plans may not be
/// loaded yet.
extension DiaryDayPlansMealPage on DiaryDayPlans? {
  /// Whether the page of [section] starts with its plans counted: never
  /// without plans, always with only plans, otherwise as the day's plans do.
  bool startsMealPageWithPlansOf(DiaryMealSection section) =>
      section.plannedEntries.isNotEmpty &&
      (section.entries.isEmpty || (this?.startsMealPageWithPlans ?? true));
}
