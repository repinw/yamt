import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// The line of [name] that fits on one line of [width] in [style]: a name too
/// long for it is cut at its end with "…", as the bars of the search do (S89,
/// K72). [line] writes what stands around the name, which is never cut.
String productSearchCutLine(
  BuildContext context, {
  required String name,
  required double width,
  required TextStyle? style,
  String Function(String name)? line,
}) {
  String lineOf(String name) => line?.call(name) ?? name;
  bool fits(String text) => measureTextWidth(context, text, style) <= width;
  String cut(int length) =>
      lineOf('${name.characters.take(length).toString().trimRight()}…');

  final whole = lineOf(name);
  if (fits(whole)) return whole;
  // The longest start of the name that fits.
  var (low, high) = (1, name.characters.length - 1);
  while (low < high) {
    final middle = (low + high + 1) ~/ 2;
    if (fits(cut(middle))) {
      low = middle;
    } else {
      high = middle - 1;
    }
  }
  return cut(low);
}
