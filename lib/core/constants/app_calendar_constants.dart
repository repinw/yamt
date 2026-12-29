/// Sizes of the diary calendar.
abstract final class AppCalendar {
  /// Height of a week.
  static const double weekHeight = 48;

  /// Most weeks a month touches.
  static const int maxWeeks = 6;

  /// Edge length of a day's disc or ring.
  static const double day = 40;

  /// Icon under the number of a day, as large as the one beside the words.
  static const double daySign = leadSign;

  /// Space between that icon and the lower edge of the disc.
  static const double daySignBottom = 2;

  /// Space under the number of every day, which lifts it above that icon.
  static const double dayNumberBottom = 9;

  /// Dashes of the ring around a planned day.
  static const int dayRingDashes = 16;

  /// Largest text scale of the numbers in the grid; a day is one seventh of
  /// the width, so its number cannot grow further.
  static const double maxDayTextScale = 1.15;

  /// Font size of the number that leads the calendar.
  static const double leadNumber = 52;

  /// Disc and icon beside the words under that number.
  static const double leadSign = 16;

  /// Edge length of a ring in the legend.
  static const double legendRing = 14;

  /// Dashes of such a ring.
  static const int legendRingDashes = 8;

  /// Width of the surface that stands for the running section in the legend.
  static const double legendSectionWidth = 22;
}
