import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/syllable_lines.dart';
import 'package:yamt/core/utils/text_measure.dart';

final _breaks = RegExp(r'\s+|(?<=-)');

/// A name shown whole, wrapped as [Text] wraps it, except that a word wider
/// than its line breaks at a syllable with a hyphen. Screen readers get the
/// plain name.
///
/// Without a [width] it reads its room with a [LayoutBuilder], so it has no
/// intrinsic size: it cannot stand under [IntrinsicHeight] or
/// [IntrinsicWidth]. With one it can.
class AppSyllableText extends StatelessWidget {
  /// Creates the name.
  const new(this.text, {required this.style, this.width, super.key});

  /// The name.
  final String text;

  /// How the name looks.
  final TextStyle? style;

  /// The room of a line, when the parent knows it.
  final double? width;

  @override
  Widget build(BuildContext context) => switch (width) {
    final width? => _wrapped(context, width),
    null => LayoutBuilder(
      builder: (context, constraints) =>
          _wrapped(context, constraints.maxWidth),
    ),
  };

  Widget _wrapped(BuildContext context, double width) {
    final measure = lineMeasure(context, style);
    // [Text] breaks after a hyphen by itself.
    final breaksWord = text
        .split(_breaks)
        .any((word) => measure.width(word) > width);
    measure.dispose();
    if (!breaksWord) return Text(text, style: style);
    final lines = syllableLines(
      context,
      text,
      width: width,
      style: style,
      allLines: true,
    );
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Text(lines.join('\n'), style: style),
    );
  }
}
