import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

/// The large number of a tile with its small [unit].
class ProgressTileNumber extends StatelessWidget {
  /// Creates the number.
  const new({
    required this.value,
    required this.unit,
    this.isLead = false,
    super.key,
  });

  /// The number as text.
  final String value;

  /// Unit after the number, such as "kcal".
  final String unit;

  /// Whether this is the leading number of the page.
  final bool isLead;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ink = FoodLabelColors.of(context).ink;
    return Text.rich(
      TextSpan(
        text: value,
        style: context
            .graphitNumberOn(
              isLead ? textTheme.displaySmall : textTheme.headlineSmall,
            )
            ?.copyWith(color: ink),
        children: [
          TextSpan(
            text: ' $unit',
            style: textTheme.bodyMedium?.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}
