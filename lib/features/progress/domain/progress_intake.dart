import 'package:meta/meta.dart';
import 'package:yamt/features/progress/domain/progress_average.dart';
import 'package:yamt/features/progress/domain/progress_day.dart';

/// Intake of the current 7-day run and, by day type, of a longer period.
@immutable
class ProgressIntake {
  /// Creates the intake.
  const new({
    required this.weekDays,
    required this.runNumber,
    required this.week,
    required this.isWeekToday,
    required this.todayGoalKcal,
    required this.training,
    required this.rest,
    required this.comparisonStart,
    required this.comparisonEnd,
    required this.isGaining,
    required this.today,
  });

  /// Splits [days] into the run from [weekStart] to [weekEnd] and the
  /// comparison of the days from [comparisonStart] to [comparisonEnd], at
  /// the latest the day before [today].
  factory fromDays({
    required List<ProgressDay> days,
    required DateTime weekStart,
    required DateTime weekEnd,
    required DateTime comparisonStart,
    required DateTime comparisonEnd,
    required DateTime today,
    required int? runNumber,
    required bool isGaining,
  }) {
    final weekDays = days
        .where(
          (day) => !day.day.isBefore(weekStart) && !day.day.isAfter(weekEnd),
        )
        .toList(growable: false);
    final comparisonDays = days.where(
      (day) =>
          !day.day.isBefore(comparisonStart) &&
          !day.day.isAfter(comparisonEnd) &&
          day.day.isBefore(today),
    );
    final finished = ProgressAverage.of(
      weekDays.where((day) => day.day.isBefore(today)),
    );
    // Until a finished day counts, the week shows today.
    final isWeekToday = finished.dayCount == 0;
    final todayGoalKcal =
        weekDays.where((day) => day.day == today).firstOrNull?.goalKcal ?? 0;
    return ProgressIntake(
      weekDays: weekDays,
      runNumber: runNumber,
      week: isWeekToday ? ProgressAverage.of(weekDays) : finished,
      isWeekToday: isWeekToday,
      todayGoalKcal: todayGoalKcal,
      training: ProgressAverage.of(
        comparisonDays.where((day) => day.isTrainingDay),
      ),
      rest: ProgressAverage.of(
        comparisonDays.where((day) => !day.isTrainingDay),
      ),
      comparisonStart: comparisonStart,
      comparisonEnd: comparisonEnd.isBefore(today) ? comparisonEnd : null,
      isGaining: isGaining,
      today: today,
    );
  }

  /// The days of the current 7-day run, oldest first.
  final List<ProgressDay> weekDays;

  /// Number of the current run within the goal, or `null` without a goal.
  final int? runNumber;

  /// Averages of the finished days of the current run; of today while no
  /// day of it is finished.
  final ProgressAverage week;

  /// Whether [week] holds only today, because no finished day counts yet.
  final bool isWeekToday;

  /// Calorie goal of today, or 0 without a goal.
  final double todayGoalKcal;

  /// The daily calorie goal that belongs to [week], or 0 without a goal.
  double get weekDayGoalKcal => isWeekToday ? todayGoalKcal : week.goalKcal;

  /// Averages of the training days of the comparison period.
  final ProgressAverage training;

  /// Averages of the rest days of the comparison period.
  final ProgressAverage rest;

  /// First day of the comparison period.
  final DateTime comparisonStart;

  /// Last day of the comparison period, or `null` while it still runs.
  final DateTime? comparisonEnd;

  /// Whether the goal is to gain weight; then eating more is no warning.
  final bool isGaining;

  /// The current day.
  final DateTime today;

  /// Whether [week] is over its goal, which is no warning while gaining.
  bool get isWeekOver =>
      !isGaining &&
      weekDayGoalKcal > 0 &&
      week.eatenKcal.round() > weekDayGoalKcal.round();

  /// Whether [day] is over its goal, which is no warning while gaining.
  bool isDayOver(ProgressDay day) =>
      !isGaining && _countsAgainstGoal(day) && _overKcal(day) > 0;

  /// Whether [day] is finished and under its goal, which is a warning only
  /// while gaining.
  bool isDayShort(ProgressDay day) =>
      isGaining &&
      _countsAgainstGoal(day) &&
      day.day != today &&
      _overKcal(day) < 0;

  static bool _countsAgainstGoal(ProgressDay day) =>
      day.counts && day.goalKcal > 0;

  static int _overKcal(ProgressDay day) =>
      day.eatenKcal.round() - day.goalKcal.round();

  Iterable<ProgressDay> get _pastWeekDays =>
      weekDays.where((day) => !day.isFuture);

  double _sumPast(double Function(ProgressDay day) value) =>
      _pastWeekDays.fold<double>(0, (sum, day) => sum + value(day));

  /// The days of the week budget: a pause day and a past day without an entry
  /// neither add to it nor take from it.
  Iterable<ProgressDay> get _budgetDays => weekDays.where(
    (day) =>
        !day.isPauseDay && (day.hasEntries || day.isFuture || day.day == today),
  );

  /// Calorie goal of the whole run: the week budget.
  double get weekGoalKcal =>
      _budgetDays.fold<double>(0, (sum, day) => sum + day.goalKcal);

  /// Kilocalories eaten in the run so far.
  double get weekEatenKcal => _budgetDays
      .where((day) => !day.isFuture)
      .fold<double>(0, (sum, day) => sum + day.eatenKcal);

  /// Kilocalories from protein eaten in the run so far.
  double get weekProteinKcal => _sumPast((day) => day.proteinKcal);

  /// Kilocalories from carbohydrates eaten in the run so far.
  double get weekCarbsKcal => _sumPast((day) => day.carbsKcal);

  /// Kilocalories from fat eaten in the run so far.
  double get weekFatKcal => _sumPast((day) => day.fatKcal);

  /// Number of run days up to and including today.
  int get weekDayNumber => _pastWeekDays.length;
}
