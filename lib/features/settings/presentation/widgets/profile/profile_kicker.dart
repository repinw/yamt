import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

/// A small caption above a value, in sentence case.
class ProfileKicker extends StatelessWidget {
  /// Creates a caption.
  const new({required this.text, super.key});

  /// The caption.
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: context.graphitHeadingStyle);
}
