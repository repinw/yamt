import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_value_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The name and values of a food row: kcal at the top right, below the name
/// F, KH and E, and at the right what K50 says. A food that lacks one of the
/// four says so instead (K19).
///
/// Everything shows whole: a long name wraps beside the kcal; with large text
/// the kcal stand below it.
class ProductSearchRowValues extends StatelessWidget {
  /// Creates the values of [row].
  const new({
    required this.row,
    required this.isDiary,
    this.listed = const [],
    super.key,
  });

  /// The food row.
  final ProductSearchRow row;

  /// Whether the search eats, where no package size shows (K50).
  final bool isDiary;

  /// The values of all rows on the page, which widen the columns (K57).
  final List<ProductSearchMacroGrams> listed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >
        AppProductSearch.largeTextScale;
    final name = _Title(row: row, isDiary: isDiary);
    final kcal = switch (row.shownKcal) {
      null => null,
      final kcal => _Kcal(row: row, kcal: kcal),
    };
    final macros = row.shownMacros;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isLargeText || kcal == null) ...[
          name,
          ?kcal,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: name),
              const SizedBox(width: AppSpacing.xs),
              kcal,
            ],
          ),
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.tight,
          runSpacing: AppSpacing.tight,
          children: [
            if (row.hasPlusValues)
              ProductSearchMacros(
                fat: macros.fat,
                carbs: macros.carbs,
                protein: macros.protein,
                listed: listed,
              )
            else
              Text(
                l10n.productSearchNutritionMissing,
                style: textTheme.bodySmall?.copyWith(color: colors.muted),
              ),
            _RowEnd(row: row),
          ],
        ),
      ],
    );
  }
}

/// The name, and behind it small and grey the package size (K50). One text,
/// so both wrap together (K41), and the size takes the last word along (K82).
class _Title extends StatelessWidget {
  const new({required this.row, required this.isDiary});

  final ProductSearchRow row;
  final bool isDiary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final name = row.name ?? l10n.productSearchNoBrand;
    final style = textTheme.titleSmall?.copyWith(color: colors.ink);
    final size = row.titleSize(isDiary: isDiary);
    if (size == null) return Text(name, style: style);
    // No-break spaces keep the dot and the size on one line.
    final behind = l10n
        .productSearchTitleSize(productSearchSizeText(l10n, size))
        .replaceAll(' ', '\u00A0');
    final sizeStyle = textTheme.bodySmall?.copyWith(color: colors.muted);
    return LayoutBuilder(
      builder: (context, constraints) {
        // A last word that cannot share a line with the size would break
        // inside; then the size wraps without it (K41).
        final lastWord = name.substring(name.lastIndexOf(' ') + 1);
        final shared =
            measureTextWidth(context, '$lastWord\u00A0', style) +
                measureTextWidth(context, behind, sizeStyle) <=
            constraints.maxWidth;
        return Text.rich(
          TextSpan(
            text: name,
            children: [
              TextSpan(
                text: '${shared ? '\u00A0' : ' '}$behind',
                style: sizeStyle,
              ),
            ],
          ),
          style: style,
        );
      },
    );
  }
}

class _Kcal extends StatelessWidget {
  const new({required this.row, required this.kcal});

  final ProductSearchRow row;
  final double kcal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    // With the thousands dot, as elsewhere in the app.
    final value = NumberFormat('#,##0', l10n.localeName).format(kcal.round());
    return ProductSearchValueText(
      text: l10n.productSearchKcal(value),
      value: value,
      style: textTheme.bodySmall?.copyWith(color: colors.muted),
      valueStyle: context
          .graphitNumberOn(textTheme.titleSmall)
          ?.copyWith(color: colors.ink),
      semanticsLabel: _spoken(l10n, value),
    );
  }

  // The line above the group is not part of the row, so while an amount is
  // typed the row's kcal are read with what they are for (K40).
  String? _spoken(AppLocalizations l10n, String value) {
    final view = row.typedView;
    if (view == null) return null;
    if (view.forAmount case final amount?) {
      return l10n.productSearchLabelKcalFor(
        value,
        productSearchAmountText(l10n, amount.value, amount.unit),
      );
    }
    return row.per100Ml
        ? l10n.productSearchLabelKcalPer100ml(value)
        : l10n.productSearchLabelKcalPer100g(value);
  }
}

/// The right end of the second line (K50).
class _RowEnd extends StatelessWidget {
  const new({required this.row});

  final ProductSearchRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);

    return switch (row.end) {
      null => const SizedBox.shrink(),
      ProductSearchStockEnd(:final stock) => Text(
        l10n.productSearchStock(
          productSearchStockAmountText(l10n, stock.amount, stock.unit),
        ),
        style: context
            .graphitRegularNumberOn(textTheme.bodySmall)
            ?.copyWith(color: colors.accentText),
      ),
      ProductSearchBasisEnd(:final per100Ml) => Text(
        per100Ml ? l10n.productSearchPer100ml : l10n.productSearchPer100g,
        style: textTheme.bodySmall?.copyWith(color: colors.muted),
      ),
    };
  }
}
