import 'package:intl/intl.dart';

/// [text], such as a stored amount "133.3 g", with the decimal mark of the
/// language [localeName] in place of the point of its numbers.
String localizeDecimalMark(String text, String localeName) {
  final mark = NumberFormat.decimalPattern(localeName).symbols.DECIMAL_SEP;
  return text.replaceAll(RegExp(r'(?<=\d)\.(?=\d)'), mark);
}
