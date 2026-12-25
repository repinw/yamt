import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_value_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The amount with its unit, underlined as a value to change.
class ProductSearchCollectionAmount extends StatelessWidget {
  /// Creates the amount of [food].
  const new({
    required this.food,
    required this.isDiary,
    required this.onPressed,
    this.amountKey,
    super.key,
  });

  /// The collected food.
  final CollectedFood food;

  /// Whether it goes into the diary, not into the Vorrat.
  final bool isDiary;

  /// Changes the amount.
  final VoidCallback onPressed;

  /// The key of the button.
  final Key? amountKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = FoodLabelColors.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: colors.muted);
    final (text, value) = _amountText(l10n);
    return TextButton(
      key: amountKey,
      style: TextButton.styleFrom(
        foregroundColor: colors.ink,
        minimumSize: const Size.square(AppSizes.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
        alignment: Alignment.centerRight,
      ),
      onPressed: onPressed,
      child: Semantics(
        label: isDiary
            ? l10n.productSearchLabelChangeAmount(food.name)
            : l10n.productSearchLabelChangeCount(food.name),
        excludeSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.ink)),
          ),
          child: ProductSearchValueText(
            text: text,
            value: value,
            style: muted,
            valueStyle: context
                .graphitNumberOn(theme.textTheme.titleMedium)
                ?.copyWith(color: colors.ink),
          ),
        ),
      ),
    );
  }

  /// "90 g", "6 Stück", "1 Packung", and the number in it.
  (String, String?) _amountText(AppLocalizations l10n) {
    switch (food.amount) {
      case CollectedPacks(:final count):
        return (l10n.productSearchListPackages(count), '$count');
      case CollectedPieces(:final count):
        return (l10n.productSearchListPieces(count), '$count');
      case CollectedUnweighedPieces(:final count):
        final parts = productSearchAmountParts(
          l10n,
          count,
          InventoryAmountUnit.piece,
        );
        return (parts.text, parts.number);
      case CollectedMeasure(:final value, :final unit) && final measure:
        if (measure.isEmpty) {
          return (productSearchUnitText(l10n, unit), null);
        }
        final parts = productSearchAmountParts(l10n, value, unit);
        return switch (food.eatenPieces) {
          null => (parts.text, parts.number),
          final pieces => (
            productSearchBarAmountText(l10n, measure, pieces: pieces),
            parts.number,
          ),
        };
    }
  }
}
