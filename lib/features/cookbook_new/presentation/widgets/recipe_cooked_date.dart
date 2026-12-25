import 'package:intl/intl.dart';

/// The day of the cooking that ended [at], such as "22. Dez.", with the year
/// when it is not the year of [now].
String recipeCookedDate(String localeName, DateTime at, DateTime now) {
  final day = at.toLocal();
  return (day.year == now.year
          ? DateFormat.MMMd(localeName)
          : DateFormat.yMMMd(localeName))
      .format(day);
}
