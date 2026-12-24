import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_picture.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_value_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Where a name may break: at a space, or behind a hyphen.
final _wordBreak = RegExp(' |(?<=-)');

/// What a food row shows (K85): the picture with the kcal in a bar below it,
/// beside it the name with the stock text, and level with the bar F, KH and E
/// with [end] behind them. A food that lacks a value says so instead (K19).
///
/// Everything shows whole: a long name wraps, and where a line has no room for
/// its right end, that goes below (K86, K87). It is read as one text (K40).
class ProductSearchRowContent extends StatelessWidget {
  /// Creates the content of [row].
  const new({
    required this.row,
    required this.end,
    required this.listed,
    super.key,
  });

  /// The food row.
  final ProductSearchRow row;

  /// What stands at the right end of the second line (K50).
  final ProductSearchRowEnd? end;

  /// The rows of the page, which share one width of the kcal bars (K85) and
  /// of the columns (K57).
  final List<ProductSearchRow> listed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final muted = textTheme.bodySmall?.copyWith(color: colors.muted);
    // Only the largest is measured: the figures are tabular, so no smaller
    // number is wider.
    final largestKcal = [...listed, row]
        .map((other) => other.shownKcal)
        .nonNulls
        .fold(AppProductSearch.widestKcal, math.max);
    final barWidth = AppKcalPicture.widthFor(context, [
      _kcalText(l10n, largestKcal),
    ], barHeight: AppProductSearch.kcalBarHeight);
    final name = row.name ?? l10n.productSearchNoBrand;
    final kcal = switch (row.shownKcal) {
      null => null,
      final kcal => _kcalText(l10n, kcal),
    };
    final stock = switch (row.shownStock) {
      null => null,
      final stock => l10n.productSearchStock(
        productSearchStockAmountText(l10n, stock.amount, stock.unit),
      ),
    };
    final endText = switch (end) {
      null => null,
      ProductSearchAmountEnd(:final value, :final unit) =>
        productSearchAmountText(l10n, value, unit),
      ProductSearchSizeEnd(:final size) => productSearchSizeText(l10n, size),
      ProductSearchBasisEnd(:final per100Ml) =>
        per100Ml ? l10n.productSearchPer100ml : l10n.productSearchPer100g,
    };
    // What the plus takes stands out; "je 100 ml" is only a note.
    final endStyle = end is ProductSearchBasisEnd
        ? muted
        : context
              .graphitNumberOn(textTheme.bodySmall)
              ?.copyWith(color: colors.ink);
    final shownEnd = endText == null ? null : Text(endText, style: endStyle);
    final columns = [
      for (final other in listed)
        if (other.hasPlusValues) other.shownMacros,
    ];
    final macros = row.shownMacros;
    final values = row.hasPlusValues
        ? ProductSearchMacros(
            fat: macros.fat,
            carbs: macros.carbs,
            protein: macros.protein,
            listed: columns,
          )
        : Text(l10n.productSearchNutritionMissing, style: muted);

    return Semantics(
      label: _spoken(l10n, name: name, kcal: kcal, stock: stock, end: endText),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth - barWidth - AppSpacing.md;
          final endsBelow =
              endText != null &&
              (row.hasPlusValues
                          ? ProductSearchMacros.widthOf(
                              context,
                              values: macros,
                              listed: columns,
                            )
                          : measureTextWidth(
                              context,
                              l10n.productSearchNutritionMissing,
                              muted,
                            )) +
                      AppSpacing.tight +
                      measureTextWidth(context, endText, endStyle) >
                  width;
          final body = Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppKcalPicture(
                picture: ProductSearchFoodPicture(row: row, fillsFrame: true),
                kcal: kcal,
                width: barWidth,
                pictureHeight: AppProductSearch.kcalPictureHeight,
                barHeight: AppProductSearch.kcalBarHeight,
                radius: AppProductSearch.kcalPictureRadius,
                readsKcal: false,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Name(name: name, stock: stock, width: width),
                    // Level with the kcal bar, whose height it takes.
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppProductSearch.kcalBarHeight,
                      ),
                      child: Row(
                        spacing: AppSpacing.tight,
                        children: [
                          Expanded(child: values),
                          if (!endsBelow) ?shownEnd,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          if (!endsBelow) return body;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [body, ?shownEnd],
          );
        },
      ),
    );
  }

  // With the thousands dot, as elsewhere in the app.
  String _kcalText(AppLocalizations l10n, double kcal) =>
      l10n.productSearchKcal(
        NumberFormat('#,##0', l10n.localeName).format(kcal.round()),
      );

  // In the order of the pack (K40). The line above the group is not part of
  // the row, so a typed amount is read as "für 200 g".
  String _spoken(
    AppLocalizations l10n, {
    required String name,
    required String? kcal,
    required String? stock,
    required String? end,
  }) {
    final macros = row.shownMacros;
    return [
      name,
      ?kcal,
      if (row.hasPlusValues)
        for (final (label, grams) in [
          (l10n.caloriesFatLabel, macros.fat),
          (l10n.caloriesCarbsLabel, macros.carbs),
          (l10n.caloriesProteinLabel, macros.protein),
        ])
          l10n.productSearchLabelMacro(
            label,
            productSearchGramsText(l10n, grams!),
          )
      else
        l10n.productSearchNutritionMissing,
      if (end != null)
        if (this.end case ProductSearchAmountEnd(isTyped: true))
          l10n.productSearchForAmount(end)
        else
          end,
      ?stock,
    ].reduce(l10n.productSearchBarItem);
  }
}

/// Line 1: the name, at its right end the stock text. That goes below the name
/// where [width] has no room for it beside a whole word.
class _Name extends StatelessWidget {
  const new({required this.name, required this.stock, required this.width});

  final String name;
  final String? stock;
  final double width;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final nameStyle = textTheme.titleSmall?.copyWith(color: colors.ink);
    final stockStyle = context
        .graphitRegularNumberOn(textTheme.bodySmall)
        ?.copyWith(color: colors.accentText);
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
    // As high as the picture, so the line below starts where the bar does.
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppProductSearch.kcalPictureHeight,
      ),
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
