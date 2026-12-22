import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// The text of a diary food row: [details] (the name, the macros, a tag) on
/// the left, the kcal over the amount on the right, each whole on one line.
///
/// Both columns start at the same top, so the kcal stand in line with the
/// first name line. Where the kcal and the amount leave the name less than
/// [AppSizes.foodRowNameMinWidth] (scaled with the text), they stand under
/// [details] at the right end instead, and nothing overflows.
class DiaryFoodRowText extends StatelessWidget {
  /// Creates the text of a row.
  const new({
    required this.details,
    required this.kcalText,
    required this.amount,
    this.figuresGap = AppSpacing.md,
    super.key,
  });

  /// The name column.
  final Widget details;

  /// Calories text, such as "190 kcal".
  final String kcalText;

  /// Small text under the kcal, such as the amount.
  final String? amount;

  /// The room between [details] and the kcal and amount.
  final double figuresGap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final kcalStyle = context
        .graphitNameOn(theme.textTheme.bodyMedium)
        ?.copyWith(color: colors.onSurface);
    final amountStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final figures = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(kcalText, softWrap: false, style: kcalStyle),
        if (amount case final amount?)
          Text(amount, softWrap: false, style: amountStyle),
      ],
    );
    final figuresWidth = [
      measureTextWidth(context, kcalText, kcalStyle),
      if (amount case final amount?)
        measureTextWidth(context, amount, amountStyle),
    ].reduce((a, b) => a > b ? a : b);
    final nameMin = MediaQuery.textScalerOf(context)
        .scale(AppSizes.foodRowNameMinWidth);

    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth - figuresGap - figuresWidth >= nameMin) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: details),
              SizedBox(width: figuresGap),
              figures,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            details,
            Align(alignment: Alignment.centerRight, child: figures),
          ],
        );
      },
    );
  }
}
