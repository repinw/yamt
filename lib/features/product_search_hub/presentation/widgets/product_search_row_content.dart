import 'dart:math' as math;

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
    'product_search_row_name.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_picture.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_value_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A text at the right of the name of a row, in `color`.
typedef ProductSearchRowNote = ({String text, Color color});

/// What a food row shows (K85): the picture with the kcal in a bar below it,
/// beside it the name with the stock text, and level with the bar F, KH and E
/// with [end] behind them. A food that lacks a value says so instead (K19).
/// At large text the name stands above the picture, over the whole width (K87).
///
/// Everything shows whole: a long name wraps, and where a line has no room for
/// its right end, that goes below (K86, K87). It is read as one text (K40).
class ProductSearchRowContent extends StatelessWidget {
  /// Creates the content of [row].
  const new({
    required this.row,
    required this.end,
    required this.listed,
    this.note,
    super.key,
  });

  /// The food row.
  final ProductSearchRow row;

  /// What stands at the right end of the second line (K50).
  final ProductSearchRowEnd? end;

  /// The rows of the page, which share one width of the kcal bars (K85) and
  /// of the columns (K57).
  final List<ProductSearchRow> listed;

  /// The text at the right of the name in place of the stock of [row].
  final ProductSearchRowNote? note;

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
    final stock = switch ((note, row.shownStock)) {
      (final note?, _) => note.text,
      (_, final stock?) => l10n.productSearchStock(
        productSearchStockAmountText(l10n, stock.amount, stock.unit),
      ),
      _ => null,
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

    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >
        AppProductSearch.largeTextScale;

    return Semantics(
      label: _spoken(l10n, name: name, kcal: kcal, stock: stock, end: endText),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth - barWidth - AppSpacing.md;
          final valuesWidth = row.hasPlusValues
              ? ProductSearchMacros.widthOf(
                  context,
                  values: macros,
                  listed: columns,
                )
              : measureTextWidth(
                  context,
                  l10n.productSearchNutritionMissing,
                  muted,
                );
          final endsBelow =
              endText != null &&
              valuesWidth +
                      AppSpacing.tight +
                      measureTextWidth(context, endText, endStyle) >
                  width;
          // Values that wrap at large text stand higher than the picture.
          final valuesWrap = isLargeText && valuesWidth > width;
          final nameLine = ProductSearchRowName(
            name: name,
            stock: stock,
            stockColor: note?.color,
            width: isLargeText ? constraints.maxWidth : width,
            // As high as the picture, so line 2 starts where the bar does.
            minHeight: isLargeText ? 0 : AppProductSearch.kcalPictureHeight,
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isLargeText) ...[
                nameLine,
                const SizedBox(height: AppSpacing.tight),
              ],
              Row(
                // They start at the top of the picture; one line of values
                // stays level with the bar.
                crossAxisAlignment: valuesWrap
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end,
                children: [
                  AppKcalPicture(
                    picture: ProductSearchFoodPicture(
                      row: row,
                      fillsFrame: true,
                    ),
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
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!isLargeText) nameLine,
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
                        if (valuesWrap) ?shownEnd,
                      ],
                    ),
                  ),
                ],
              ),
              if (!valuesWrap && endsBelow) ?shownEnd,
            ],
          );
        },
      ),
    );
  }

  String _kcalText(AppLocalizations l10n, double kcal) =>
      l10n.productSearchKcal(productSearchKcalNumber(l10n, kcal));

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
      // The plus takes less than typed, so both amounts are read.
      if (this.end case ProductSearchAmountEnd(isTyped: false))
        if (row.typedView?.forAmount case final typed?)
          l10n.productSearchForAmount(
            productSearchAmountText(l10n, typed.value, typed.unit),
          ),
      if (end != null)
        if (this.end case ProductSearchAmountEnd(isTyped: true))
          l10n.productSearchForAmount(end)
        else
          end,
      ?stock,
    ].reduce(l10n.productSearchBarItem);
  }
}
