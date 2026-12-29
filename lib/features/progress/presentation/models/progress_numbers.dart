import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Numbers and days of Fortschritt in the user's language.
class ProgressNumbers {
  /// Creates the formats for the language of [context].
  new(BuildContext context)
    : _locale = Localizations.localeOf(context).toLanguageTag();

  final String _locale;

  /// Whole number with separators, such as "2.585".
  String whole(double value) =>
      NumberFormat.decimalPattern(_locale).format(value.round());

  /// Number rounded to tens, for a value that is not exact.
  String wholeTen(double value) => whole((value / 10).round() * 10);

  /// Whole number with its sign, such as "+320".
  String signedWhole(double value) =>
      NumberFormat('+#,##0;−#,##0', _locale).format(value.round()).unsignZero();

  /// Weight with one decimal, such as "77,5".
  String kg(double value) => NumberFormat('0.0', _locale).format(value);

  /// Weight without a needless decimal, such as "74".
  String shortKg(double value) => NumberFormat('0.#', _locale).format(value);

  /// Change of a weight with its sign, such as "−0,3".
  String signedKg(double value) =>
      NumberFormat('+0.0;−0.0', _locale).format(roundedKg(value)).unsignZero();

  /// Day without a year, such as "11. Sept.".
  String day(DateTime day) => DateFormat.MMMd(_locale).format(day);

  /// Day, with the year when it is not that of [today].
  String dayFrom(DateTime day, {required DateTime today}) =>
      day.year == today.year ? this.day(day) : yearDay(day);

  /// Day with its year.
  String yearDay(DateTime day) => DateFormat.yMMMd(_locale).format(day);

  /// Day with its weekday, such as "Di., 24. Nov."; with the year when it is
  /// not that of [today].
  String weekdayDay(DateTime day, {required DateTime today}) =>
      (day.year == today.year
              ? DateFormat.MMMEd(_locale)
              : DateFormat.yMMMEd(_locale))
          .format(day);

  /// Short weekday, such as "Fr.".
  String weekday(DateTime day) => DateFormat.E(_locale).format(day);

  /// Time of day, such as "07:10".
  String time(DateTime at) => DateFormat.Hm(_locale).format(at);

  /// First and last day, such as "1. Okt. – 29. Dez."; with the years when
  /// one is not that of [today].
  String dayRange(DateTime first, DateTime last, {required DateTime today}) {
    final (from, to) = days(first, last, today: today);
    return '$from – $to';
  }

  /// First and last day, both with the year when one is not that of [today].
  (String, String) days(
    DateTime first,
    DateTime last, {
    required DateTime today,
  }) => first.year == today.year && last.year == today.year
      ? (day(first), day(last))
      : (yearDay(first), yearDay(last));

  /// Kilograms from [trendKg] to [targetKg], from the weights as they show,
  /// so the three numbers fit together.
  String kgLeft(double trendKg, double targetKg) =>
      kg((roundedKg(trendKg) - targetKg).abs());

  /// Month of [day], such as "Sept.", with the year on demand.
  String month(DateTime day, {required bool withYear}) => withYear
      ? DateFormat.yMMM(_locale).format(day)
      // The pattern for a month alone would leave out the dot of "Aug.".
      : DateFormat(null, _locale).dateSymbols.SHORTMONTHS[day.month - 1];
}

/// A weight as it shows, so a change fits the two weights beside it.
double roundedKg(double value) => (value * 10).round() / 10;

extension on String {
  /// Zero carries no sign.
  String unsignZero() =>
      RegExp(r'^[+−]0([.,]0)?$').hasMatch(this) ? substring(1) : this;
}
