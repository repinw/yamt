import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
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
    final accents = MetricAccentColors.of(context);
    final muted = textTheme.bodySmall?.copyWith(color: colors.muted);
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
      return _ValueText(
        text: label(text),
        value: text,
        style: muted,
        valueStyle: number?.copyWith(color: color),
      );
    }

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
            Wrap(
              spacing: AppSpacing.md,
              children: [
                macro(
                  l10n.productSearchMacroFat,
                  row.nutrition?.per100Fat,
                  accents.fat,
                ),
                macro(
                  l10n.productSearchMacroCarbs,
                  row.nutrition?.per100Carbs,
                  accents.carbs,
                ),
                macro(
                  l10n.productSearchMacroProtein,
                  row.nutrition?.per100Protein,
                  accents.protein,
                ),
              ],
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
    return _ValueText(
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
      final size => _sizeText(l10n, size),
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
            l10n.productSearchStock(_stockText(l10n, stock)),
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

/// A localized [text] with its [value] in [valueStyle].
class _ValueText extends StatelessWidget {
  const new({
    required this.text,
    required this.value,
    required this.style,
    required this.valueStyle,
  });

  final String text;
  final String? value;
  final TextStyle? style;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final at = value == null ? -1 : text.indexOf(value);
    if (value == null || at < 0) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, at)),
          TextSpan(text: value, style: valueStyle),
          TextSpan(text: text.substring(at + value.length)),
        ],
      ),
      style: style,
    );
  }
}

String _sizeText(AppLocalizations l10n, ProductSearchPackageSize size) {
  final value = _plainNumber(l10n, size.value);
  final count = size.count;
  return l10n.inventoryEatSheetAmountWithUnit(
    count == null ? value : '$count × $value',
    size.symbol,
  );
}

/// What is left as the Vorrat holds it: "450 g", "600 ml", "6 Stück". A food
/// the Vorrat counts without a unit counts in pieces, as on the Vorrat page.
String _stockText(AppLocalizations l10n, ProductSearchStock stock) =>
    l10n.inventoryEatSheetAmountWithUnit(
      _plainNumber(l10n, stock.amount),
      switch (stock.unit) {
        InventoryAmountUnit.gram => l10n.inventoryUnitGram,
        InventoryAmountUnit.milliliter => l10n.inventoryUnitMilliliter,
        InventoryAmountUnit.piece || null => l10n.productSearchUnitPieces,
      },
    );

/// A number without grouping, so "1000 g" stays "1000 g".
String _plainNumber(AppLocalizations l10n, double value) =>
    NumberFormat('0.###', l10n.localeName).format(value);
