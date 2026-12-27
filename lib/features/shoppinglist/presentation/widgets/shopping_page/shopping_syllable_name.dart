import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/syllable_lines.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// A product name in at most two lines of [width], broken at syllables with a
/// hyphen; a name that needs more lines ends the second one in "…". Screen
/// readers get the whole name.
class ShoppingSyllableName extends StatelessWidget {
  /// Creates the name.
  const new({
    required this.name,
    required this.width,
    required this.style,
    this.textAlign = TextAlign.center,
    super.key,
  });

  /// The name.
  final String name;

  /// The room of one line.
  final double width;

  /// How the name looks.
  final TextStyle? style;

  /// Where the lines stand.
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final lines = syllableLines(context, name, width: width, style: style);
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Text(
        _joined(lines),
        maxLines: lines.length,
        textAlign: textAlign,
        style: style,
      ),
    );
  }

  /// [lines] as one text that the paragraph breaks where they end: after a
  /// hyphen in a word, else at a space, also after a dash between words. A
  /// line break of our own would count as a line of its own to the text
  /// layout.
  String _joined(List<String> lines) {
    if (lines.length < 2) return lines.join();
    final first = lines.first;
    final isInWord =
        first.endsWith('-') &&
        !first.endsWith(' -') &&
        !name.startsWith('$first ');
    return lines.join(isInWord ? '' : ' ');
  }
}

/// A text in one line of the room it is given; one too long ends in "…" by
/// the rule of [ShoppingSyllableName]. Screen readers get the whole text.
class ShoppingOneLineText extends StatelessWidget {
  /// Creates the text.
  const new({
    required this.text,
    required this.width,
    required this.style,
    this.textAlign = TextAlign.center,
    super.key,
  });

  /// The text.
  final String text;

  /// The room of the line.
  final double width;

  /// How the text looks.
  final TextStyle? style;

  /// Where the line stands.
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final measure = lineMeasure(context, style);
    final line = germanSyllables.oneLineOf(
      text,
      width: width,
      measure: measure.width,
    );
    measure.dispose();
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Text(
        line,
        maxLines: 1,
        softWrap: false,
        textAlign: textAlign,
        style: style,
      ),
    );
  }
}
