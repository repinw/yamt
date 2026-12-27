import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// [text] in [style] in [width], shrunk where one of its words is wider, so
/// that no word breaks.
class KochmodusWholeWords extends StatelessWidget {
  /// Creates the text.
  const new(
    this.text, {
    required this.style,
    required this.width,
    this.textAlign = TextAlign.center,
    super.key,
  });

  /// The words.
  final String text;

  /// Their style.
  final TextStyle? style;

  /// The room they have.
  final double width;

  /// Where the lines stand, centred or at the start.
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final word = [
      for (final part in text.split(RegExp('[ \n]')))
        measureTextWidth(context, part, style),
    ].reduce(math.max).ceilToDouble();
    final line = Text(
      text,
      textAlign: textAlign,
      // A wrapped text is as wide as its longest line, so what follows it
      // stands right after it.
      textWidthBasis: TextWidthBasis.longestLine,
      style: style,
    );
    if (word <= width) return line;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: textAlign == TextAlign.center
          ? Alignment.center
          : AlignmentDirectional.centerStart,
      child: SizedBox(width: word, child: line),
    );
  }
}
