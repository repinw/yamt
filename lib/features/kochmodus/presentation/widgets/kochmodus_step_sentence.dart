import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_texts.dart';

/// A sentence of a page of the guide: the step's, as the recipe writes it, or
/// one of the hint above it. A number stays on one line with its next word
/// where the two fit the line.
class KochmodusStepSentence extends StatelessWidget {
  /// Creates the sentence [text] in [style].
  const new({required this.text, required this.style, super.key});

  /// The sentence; the step's as the recipe writes it.
  final String text;

  /// The style of the sentence.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Text(
      kochmodusNumberText(
        text,
        fits: (pair) =>
            measureTextWidth(context, pair, style) <= constraints.maxWidth,
      ),
      style: style,
    ),
  );
}
