import 'package:material_ui/material_ui.dart';

/// [text] as one line of [width]: whole when it fits, else its start and "…".
String shoppingOneLine(
  String text,
  double width,
  double Function(String text) measure,
) {
  if (measure(text) <= width) return text;
  final letters = text.characters;
  var count = letters.length - 1;
  String cut() => '${letters.take(count).string.trimRight()}…';
  while (count > 1 && measure(cut()) > width) {
    count--;
  }
  return cut();
}
