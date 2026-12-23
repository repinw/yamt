import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

/// One macro of a portion, such as "21 g Fett", in [style], with [amount]
/// inside [text] large in [color], a text color of the macros
/// (`MacroGrams.textColors`).
class MacroAmountText extends StatelessWidget {
  /// Creates the text of one macro.
  const new({
    required this.text,
    required this.amount,
    required this.color,
    required this.style,
    super.key,
  });

  /// The whole text.
  final String text;

  /// The part of [text] that stands out.
  final String amount;

  /// The color of [amount].
  final Color color;

  /// The style of the rest of [text].
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final start = text.indexOf(amount);
    if (start < 0) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: amount,
            style: context
                .graphitNumberOn(Theme.of(context).textTheme.titleMedium)
                ?.copyWith(color: color),
          ),
          TextSpan(text: text.substring(start + amount.length)),
        ],
      ),
      style: style,
    );
  }
}
