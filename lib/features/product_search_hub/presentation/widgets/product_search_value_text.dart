import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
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

final _figure = RegExp(r'\d');

// The wider of two values of a column. The figures are tabular and a comma is
// narrower than a figure, so more figures are wider, and then a comma.
String _wider(String a, String b) {
  final more = _figure.allMatches(a).length - _figure.allMatches(b).length;
  return (more == 0 ? a.length >= b.length : more > 0) ? a : b;
}

/// Grams as a row writes them, with at most one decimal.
String productSearchGramsText(AppLocalizations l10n, double grams) =>
    NumberFormat('0.#', l10n.localeName).format(grams);

/// The F, KH and E of one row, in grams.
typedef ProductSearchMacroGrams = ({
  double? fat,
  double? carbs,
  double? protein,
});

// What one of the three columns says, and how wide it is.
typedef _Column = ({
  String text,
  String value,
  TextStyle? style,
  TextStyle? valueStyle,
  double width,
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

  /// The width the three columns take on one line.
  static double widthOf(
    BuildContext context, {
    required ProductSearchMacroGrams values,
    List<ProductSearchMacroGrams> listed = const [],
  }) => _columns(
    context,
    values,
    listed,
  ).fold(AppSpacing.xs * 2, (width, column) => width + column.width);

  @override
  Widget build(BuildContext context) {
    final columns = _columns(context, (
      fat: fat,
      carbs: carbs,
      protein: protein,
    ), listed);
    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        for (final column in columns)
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: column.width),
            child: ProductSearchValueText(
              text: column.text,
              value: column.value,
              style: column.style,
              valueStyle: column.valueStyle,
            ),
          ),
      ],
    );
  }

  static List<_Column> _columns(
    BuildContext context,
    ProductSearchMacroGrams values,
    List<ProductSearchMacroGrams> listed,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final accents = MetricAccentColors.of(context);
    final muted = textTheme.bodySmall?.copyWith(
      color: FoodLabelColors.of(context).muted,
    );
    final number = context.graphitRegularNumberOn(textTheme.bodySmall);
    _Column column(
      String Function(String value) label,
      double? value,
      Iterable<double?> others,
      Color color,
    ) {
      String textOf(double grams) => productSearchGramsText(l10n, grams);
      final shown = value == null ? l10n.productSearchNoValue : textOf(value);
      // Every row does this for all rows, so it measures one text only.
      final widest = [
        shown,
        textOf(AppProductSearch.widestMacroValue),
        ...others.nonNulls.map(textOf),
      ].reduce(_wider);
      return (
        text: label(shown),
        value: shown,
        style: muted,
        valueStyle: number?.copyWith(color: color),
        width: measureLineWidth(
          context,
          TextSpan(
            style: muted,
            children: [_span(label(widest), widest, number)],
          ),
        ),
      );
    }

    return [
      column(
        l10n.productSearchMacroFat,
        values.fat,
        listed.map((row) => row.fat),
        accents.fat,
      ),
      column(
        l10n.productSearchMacroCarbs,
        values.carbs,
        listed.map((row) => row.carbs),
        accents.carbs,
      ),
      column(
        l10n.productSearchMacroProtein,
        values.protein,
        listed.map((row) => row.protein),
        accents.protein,
      ),
    ];
  }
}
