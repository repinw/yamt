import 'package:yamt/core/utils/date_utils.dart';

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
