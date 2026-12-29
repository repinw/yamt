import 'package:flutter/foundation.dart';

/// Keys used by the diary calendar overview sheet.
abstract final class DiaryCalendarOverviewKeys {
  /// Name of the shown month.
  static const month = ValueKey<String>('diary-calendar-month');

  /// Previous month button.
  static const previousMonth = ValueKey<String>('diary-calendar-prev-month');

  /// Next month button.
  static const nextMonth = ValueKey<String>('diary-calendar-next-month');

  /// Month page view.
  static const pageView = ValueKey<String>('diary-calendar-month-pages');

  /// Today button.
  static const today = ValueKey<String>('diary-calendar-today');

  /// Close button.
  static const close = ValueKey<String>('diary-calendar-close');
}
