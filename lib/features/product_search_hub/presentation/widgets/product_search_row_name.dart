import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// Where a name may break: at a space, or behind a hyphen.
final _wordBreak = RegExp(' |(?<=-)');

/// Line 1: the name, at its right end the stock text. That goes below the name
/// where [width] has no room for it beside a whole word.
class ProductSearchRowName extends StatelessWidget {
  /// Creates line 1 of a row.
  const new({
    required this.name,
    required this.stock,
    required this.width,
    required this.minHeight,
    this.stockColor,
    super.key,
  });

  /// The name of the food.
  final String name;

  /// What the Vorrat holds of it, if anything.
  final String? stock;

  /// The width of the line.
  final double width;

  /// The least height of the line, which centres its text.
  final double minHeight;

  /// The colour of [stock]; `null` for the accent colour.
  final Color? stockColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final nameStyle = textTheme.titleSmall?.copyWith(color: colors.ink);
    final stockStyle = context
        .graphitRegularNumberOn(textTheme.bodySmall)
        ?.copyWith(color: stockColor ?? colors.accentText);
    final title = Text(name, style: nameStyle);
    final stock = this.stock;
    final Widget line;
    if (stock == null) {
      line = title;
    } else {
      final longestWord = name
          .split(_wordBreak)
          .map((word) => measureTextWidth(context, word, nameStyle))
          .reduce(math.max);
      final fits =
          longestWord +
              AppSpacing.xs +
              measureTextWidth(context, stock, stockStyle) <=
          width;
      final shownStock = Text(stock, style: stockStyle);
      line = fits
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: AppSpacing.xs,
              children: [
                Expanded(child: title),
                shownStock,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                title,
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: shownStock,
                ),
              ],
            );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.tight,
              bottom: AppSpacing.xxs,
            ),
            child: line,
          ),
        ],
      ),
    );
  }
}
