import 'package:feedback_admin/src/report.dart';
import 'package:intl/intl.dart';

/// The time [at] as "Heute, 18:42", or "28. Nov. 2026, 18:42".
String timeWords(DateTime at, {required DateTime now}) {
  final isToday =
      at.year == now.year && at.month == now.month && at.day == now.day;
  final day = isToday ? 'Heute' : DateFormat.yMMMd('de').format(at);
  return '$day, ${DateFormat.Hm('de').format(at)}';
}

/// The second line of a Meldung in the list.
String summaryWords(Report report, {required DateTime now}) => [
  timeWords(report.sentAt, now: now),
  if (report.pictures.length == 1) '1 Bild',
  if (report.pictures.length > 1) '${report.pictures.length} Bilder',
  report.appVersion,
].join(' · ');

/// The name of the platform [stored].
String platformWords(String stored) => switch (stored) {
  'android' => 'Android',
  _ => stored,
};

/// The name of the language [code].
String languageWords(String code) => switch (code) {
  'de' => 'Deutsch',
  'en' => 'Englisch',
  _ => code,
};

/// The name of the page with the address [pattern], or the address itself.
String pageWords(String pattern) => switch (pattern) {
  '/home/calories' => 'Tagebuch',
  '/home/inventory' => 'Vorrat',
  '/home/inventory/templates' => 'Kochbuch',
  '/home/progress' => 'Fortschritt',
  '/home/shopping' => 'Einkaufsliste',
  '/home/settings' => 'Einstellungen',
  _ => pattern,
};
