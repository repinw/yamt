import 'package:meta/meta.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';

/// First and last day of a 7-day section of the goal.
typedef DiaryRunningSection = ({DateTime start, DateTime end});

/// What the diary calendar shows of one month, apart from the plans.
@immutable
class DiaryCalendarMonth {
  /// Creates the month.
  const new({
    this.hitDays = const {},
    this.countedDayCount = 0,
    this.trainingDays = const {},
    this.pauseDays = const {},
  });

  /// The past days whose kcal hit their budget.
  final Set<DateTime> hitDays;

  /// How many past days count: with entries, a goal, and no pause.
  final int countedDayCount;

  /// The training days up to today.
  final Set<DateTime> trainingDays;

  /// The pause days up to today.
  final Set<DateTime> pauseDays;

  /// What [day] is, as far as the calendar shows it.
  DiaryDayType typeOf(DateTime day) => pauseDays.contains(day)
      ? DiaryDayType.pause
      : trainingDays.contains(day)
      ? DiaryDayType.training
      : DiaryDayType.normal;
}
