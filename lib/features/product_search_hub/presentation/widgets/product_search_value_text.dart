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

  @override
  Widget build(BuildContext context) =>
      Text.rich(_span(text, value, valueStyle), style: style);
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

/// "F", "KH" and "E" with their values, the numbers in the macro colours; a
/// missing value reads "–". Each stands in a column as wide as its widest
/// value, so the values of the rows stand under each other (K57).
class ProductSearchMacros extends StatelessWidget {
  /// Creates the three values.
  const new({
    required this.fat,
    required this.carbs,
    required this.protein,
    super.key,
  });

  /// Grams of fat.
  final double? fat;

  /// Grams of carbs.
  final double? carbs;

  /// Grams of protein.
  final double? protein;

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
      Color color,
    ) {
      final text = value == null
          ? l10n.productSearchNoValue
          : grams.format(value);
      final widest = grams.format(AppProductSearch.widestMacroValue);
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: _spanWidth(
            context,
            _span(label(widest), widest, number),
            muted,
          ),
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
      spacing: AppSpacing.tight,
      children: [
        macro(l10n.productSearchMacroFat, fat, accents.fat),
        macro(l10n.productSearchMacroCarbs, carbs, accents.carbs),
        macro(l10n.productSearchMacroProtein, protein, accents.protein),
      ],
    );
  }
}
