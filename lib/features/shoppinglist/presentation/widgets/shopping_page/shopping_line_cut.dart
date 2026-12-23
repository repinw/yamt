import 'package:material_ui/material_ui.dart';

/// Tells how wide and how high a text is in one line, in the given style and
/// at [textScaler], else at the text size of the phone, and in bold when the
/// phone draws text bold. Call the returned `dispose` when done.
({
  double Function(String text) width,
  double Function(String text) height,
  VoidCallback dispose,
})
shoppingMeasure(
  BuildContext context,
  TextStyle? style, {
  TextScaler? textScaler,
}) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: textScaler ?? MediaQuery.textScalerOf(context),
    maxLines: 1,
  );
  var full = DefaultTextStyle.of(context).style.merge(style);
  if (MediaQuery.boldTextOf(context)) {
    full = full.copyWith(fontWeight: FontWeight.bold);
  }
  void layOut(String text) => painter
    ..text = TextSpan(text: text, style: full)
    ..layout();
  return (
    width: (text) {
      layOut(text);
      return painter.width;
    },
    height: (text) {
      layOut(text);
      return painter.height;
    },
    dispose: painter.dispose,
  );
}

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
