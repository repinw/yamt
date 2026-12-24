import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A localized [text] with its [value] in [valueStyle].
class ProductSearchValueText extends StatelessWidget {
  /// Creates the text.
  const new({
    required this.text,
    required this.value,
    required this.style,
    required this.valueStyle,
    this.semanticsLabel,
    super.key,
  });

  /// The whole text.
  final String text;

  /// The part of [text] that [valueStyle] marks.
  final String? value;

  /// The style of the text.
  final TextStyle? style;

  /// The style of [value].
  final TextStyle? valueStyle;

  /// What the screen reader reads instead of [text].
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Text.rich(
    _span(text, value, valueStyle),
    style: style,
    semanticsLabel: semanticsLabel,
  );
}

/// [text] with its [value] in [valueStyle].
TextSpan _span(String text, String? value, TextStyle? valueStyle) {
  final at = value == null ? -1 : text.indexOf(value);
  if (value == null || at < 0) return TextSpan(text: text);
  return TextSpan(
    children: [
      TextSpan(text: text.substring(0, at)),
      TextSpan(text: value, style: valueStyle),
      TextSpan(text: text.substring(at + value.length)),
    ],
  );
}

/// The width of [span] in [style] at the text size of [context].
double _spanWidth(BuildContext context, TextSpan span, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(
      style: DefaultTextStyle.of(context).style.merge(style),
      children: [span],
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// The F, KH and E of one row, in grams.
typedef ProductSearchMacroGrams = ({
  double? fat,
  double? carbs,
  double? protein,
});

/// "F", "KH" and "E" with their values, the numbers in the macro colours; a
/// missing value reads "–". Each stands in a column as wide as its widest
/// value, so the values of the rows stand under each other (K57).
class ProductSearchMacros extends StatelessWidget {
  /// Creates the three values.
  const new({
    required this.fat,
    required this.carbs,
    required this.protein,
    this.listed = const [],
    super.key,
  });

  /// Grams of fat.
  final double? fat;

  /// Grams of carbs.
  final double? carbs;

  /// Grams of protein.
  final double? protein;

  /// The values of all rows of a list whose values can be wider than the
  /// widest of a food per 100 g, such as totals; they widen the columns (K64).
  final List<ProductSearchMacroGrams> listed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final accents = MetricAccentColors.of(context);
    final muted = textTheme.bodySmall?.copyWith(
      color: FoodLabelColors.of(context).muted,
    );
    final number = context.graphitRegularNumberOn(textTheme.bodySmall);
    final grams = NumberFormat('0.#', l10n.localeName);
    Widget macro(
      String Function(String value) label,
      double? value,
      Iterable<double?> column,
      Color color,
    ) {
      final text = value == null
          ? l10n.productSearchNoValue
          : grams.format(value);
      double width(double value) {
        final text = grams.format(value);
        return _spanWidth(context, _span(label(text), text, number), muted);
      }

      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: [
            AppProductSearch.widestMacroValue,
            ...column.nonNulls,
          ].map(width).reduce(math.max),
        ),
        child: ProductSearchValueText(
          text: label(text),
          value: text,
          style: muted,
          valueStyle: number?.copyWith(color: color),
        ),
      );
    }

    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        macro(
          l10n.productSearchMacroFat,
          fat,
          listed.map((row) => row.fat),
          accents.fat,
        ),
        macro(
          l10n.productSearchMacroCarbs,
          carbs,
          listed.map((row) => row.carbs),
          accents.carbs,
        ),
        macro(
          l10n.productSearchMacroProtein,
          protein,
          listed.map((row) => row.protein),
          accents.protein,
        ),
      ],
    );
  }
}
