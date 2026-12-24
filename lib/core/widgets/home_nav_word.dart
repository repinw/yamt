import 'package:material_ui/material_ui.dart';

/// A word of the bottom bar at its final size in a line of the reserved
/// [height].
///
/// The height is the scaled line height, so it grows with large text like
/// any text container; the word itself may be smaller to fit its tab.
class HomeNavWord extends StatelessWidget {
  /// Creates the word [label] in [style].
  const new({
    required this.label,
    required this.height,
    required this.style,
    super.key,
  });

  /// The word.
  final String label;

  /// Height of its line.
  final double height;

  /// Style of the word, at its final size.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          style: style,
        ),
      ),
    );
  }
}
