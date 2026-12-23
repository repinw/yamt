import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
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
  const new({required this.row, required this.isDiary, super.key});

  /// The food row.
  final ProductSearchRow row;

  /// Whether the search eats, where no package size shows (K50).
  final bool isDiary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >
        AppProductSearch.largeTextScale;
    final name = Text(
      row.name ?? l10n.productSearchNoBrand,
      style: textTheme.titleSmall?.copyWith(color: colors.ink),
    );
    final kcal = switch (row.kcal) {
      null => null,
      final kcal => _Kcal(kcal: kcal),
    };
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
        if (!row.hasPlusValues)
          Text(
            l10n.productSearchNutritionMissing,
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          )
        else
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.tight,
            runSpacing: AppSpacing.tight,
            children: [
              ProductSearchMacros(
                fat: row.nutrition?.per100Fat,
                carbs: row.nutrition?.per100Carbs,
                protein: row.nutrition?.per100Protein,
              ),
              _RowEnd(row: row, isDiary: isDiary),
            ],
          ),
      ],
    );
  }
}

class _Kcal extends StatelessWidget {
  const new({required this.kcal});

  final double kcal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final value = kcal.round().toString();
    return ProductSearchValueText(
      text: l10n.productSearchKcal(value),
      value: value,
      style: textTheme.bodySmall?.copyWith(color: colors.muted),
      valueStyle: context
          .graphitNumberOn(textTheme.titleSmall)
          ?.copyWith(color: colors.ink),
    );
  }
}

/// The right end of the second line (K50). A plain food on top says its basis
/// instead, the first one only (K17), unless it shows the typed amount (K62).
class _RowEnd extends StatelessWidget {
  const new({required this.row, required this.isDiary});

  final ProductSearchRow row;
  final bool isDiary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final muted = textTheme.bodySmall?.copyWith(color: colors.muted);

    final end = row.end(isDiary: isDiary);
    if (row.source case ProductSearchGenericSource(:final namesBasis)
        when end is! ProductSearchTypedEnd) {
      if (!namesBasis) return const SizedBox.shrink();
      return Text(
        row.per100Ml ? l10n.productSearchPer100ml : l10n.productSearchPer100g,
        style: muted,
      );
    }

    return switch (end) {
      null => const SizedBox.shrink(),
      ProductSearchTypedEnd(:final amount) => Text(
        productSearchAmountText(l10n, amount.value, amount.unit),
        style: muted,
      ),
      ProductSearchStockEnd(:final stock) => Text(
        l10n.productSearchStock(
          productSearchAmountText(l10n, stock.amount, stock.unit),
        ),
        style: context
            .graphitRegularNumberOn(textTheme.bodySmall)
            ?.copyWith(color: colors.accentText),
      ),
      ProductSearchSizeEnd(:final size) => Text(
        productSearchSizeText(l10n, size),
        style: muted,
      ),
      ProductSearchMilliliterEnd() => Text(
        l10n.inventoryUnitMilliliter,
        style: muted,
      ),
    };
  }
}
