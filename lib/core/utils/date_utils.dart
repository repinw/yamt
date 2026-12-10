import 'package:intl/intl.dart';

/// Returns the localized short weekday label for [day].
String calendarWeekdayLabel(DateTime day, String localeName) {
  return DateFormat.E(localeName).format(day).replaceFirst(RegExp(r'\.$'), '');
}

/// Normalizes [day] to date-only precision.
DateTime dateOnly(DateTime day) {
  return DateTime(day.year, day.month, day.day);
}

/// Returns the Monday that starts the calendar week for [day].
DateTime startOfCalendarWeek(DateTime day) {
  final normalized = dateOnly(day);
  // Counts calendar days, so a 23-hour day in the week does not land on
  // the evening before.
  return DateTime(
    normalized.year,
    normalized.month,
    normalized.day - (normalized.weekday - 1),
  );
}

/// Compares two days at date-only precision.
bool isSameCalendarDay(DateTime left, DateTime right) {
  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}

/// The days to plan on for the picked [days]: a day before [today] becomes
/// [today], and each day shows once, in the order of [days].
List<DateTime> planDaysFrom(Iterable<DateTime> days, DateTime today) {
  final first = dateOnly(today);
  final planned = <DateTime>[];
  for (final day in days.map(dateOnly)) {
    final onOrAfterToday = day.isBefore(first) ? first : day;
    if (!planned.contains(onOrAfterToday)) {
      planned.add(onOrAfterToday);
    }
  }
  return planned;
}

/// Places a meal log on [day] at the current time of day from [now].
DateTime loggedAtOnDay(DateTime day, {required DateTime now}) {
  return DateTime(day.year, day.month, day.day, now.hour, now.minute);
}
