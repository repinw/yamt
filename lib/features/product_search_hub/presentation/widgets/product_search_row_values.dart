import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_value_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The name and values of a food row: kcal at the top right, below the name
/// F, KH and E, and at the right the stock text or else the size.
///
/// Everything shows whole: what does not fit beside another moves below it.
class ProductSearchRowValues extends StatelessWidget {
  /// Creates the values of [row].
  const new({required this.row, super.key});

  /// The food row.
  final ProductSearchRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            Text(
              row.name ?? l10n.productSearchNoBrand,
              style: textTheme.titleSmall?.copyWith(color: colors.ink),
            ),
            _Kcal(kcal: row.kcal),
          ],
        ),
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.tight,
          children: [
            ProductSearchMacros(
              fat: row.nutrition?.per100Fat,
              carbs: row.nutrition?.per100Carbs,
              protein: row.nutrition?.per100Protein,
            ),
            _Amounts(row: row),
          ],
        ),
      ],
    );
  }
}

class _Kcal extends StatelessWidget {
  const new({required this.kcal});

  final double? kcal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final value = kcal?.round().toString();
    return ProductSearchValueText(
      text: value == null
          ? l10n.productSearchKcalMissing
          : l10n.productSearchKcal(value),
      value: value,
      style: textTheme.bodySmall?.copyWith(color: colors.muted),
      valueStyle: context
          .graphitNumberOn(textTheme.titleSmall)
          ?.copyWith(color: colors.ink),
    );
  }
}

/// The right of the second line (K12, K17): an own pack or a food in stock
/// says what is left, else the package size; per 100 ml is named on the row.
class _Amounts extends StatelessWidget {
  const new({required this.row});

  final ProductSearchRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final muted = textTheme.bodySmall?.copyWith(color: colors.muted);
    final size = switch (row.size) {
      null => null,
      final size => productSearchSizeText(l10n, size),
    };

    // A brand hit says size and basis in one.
    if (row.source is ProductSearchHitSource) {
      final text = switch ((size, row.per100Ml)) {
        (null, false) => null,
        (null, true) => l10n.productSearchPer100ml,
        (final size?, true) => l10n.productSearchSizePer100ml(size),
        (final size?, false) => size,
      };
      return text == null ? const SizedBox.shrink() : Text(text, style: muted);
    }

    final stock = row.stock;
    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        if (stock != null)
          Text(
            l10n.productSearchStock(
              productSearchMeasureText(l10n, stock.amount, stock.unit),
            ),
            style: context
                .graphitRegularNumberOn(textTheme.bodySmall)
                ?.copyWith(color: colors.accentText),
          )
        else if (size != null)
          Text(size, style: muted),
        if (row.per100Ml) Text(l10n.productSearchPer100ml, style: muted),
      ],
    );
  }
}
