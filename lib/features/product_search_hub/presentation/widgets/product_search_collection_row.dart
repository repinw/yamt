import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_picture.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_value_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One collected food in the list (K26, K34): picture, name and brand, the
/// amount that a tap changes, and the "x" that takes it out.
class ProductSearchCollectionRow extends StatelessWidget {
  /// Creates the row of [food].
  new({
    required this.food,
    required this.isDiary,
    required this.onAmountPressed,
    required this.onRemove,
    this.listed = const [],
  }) : super(key: ValueKey<String>('collected_row_${food.key}'));

  /// Key of the amount button of the row of the food [foodKey].
  static Key amountKey(String foodKey) => Key('collected_amount_$foodKey');

  /// The collected food.
  final CollectedFood food;

  /// Whether it goes into the diary, not into the Vorrat.
  final bool isDiary;

  /// Changes the amount.
  final VoidCallback onAmountPressed;

  /// Takes the food out.
  final VoidCallback onRemove;

  /// The values of all foods of the list, whose columns line up (K64).
  final List<ProductSearchMacroGrams> listed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // What the search row showed: the picture of the product or Vorrat item.
    final picture = ProductSearchRowPicture(
      name: food.name,
      imageUrl: food.imageUrl,
      item: switch (food.source) {
        CollectedNewFood(:final result) => result.item,
        CollectedStockFood(:final packs) => packs.first,
      },
    );
    final names = _Names(food: food, isDiary: isDiary, listed: listed);
    final amount = _Amount(
      food: food,
      isDiary: isDiary,
      onPressed: onAmountPressed,
    );
    final remove = IconButton(
      onPressed: onRemove,
      color: FoodLabelColors.of(context).muted,
      icon: Icon(
        Icons.close_rounded,
        semanticLabel: l10n.productSearchLabelRemove(food.name),
      ),
    );
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >
        AppProductSearch.largeTextScale;
    final head = Row(
      children: [
        picture,
        const SizedBox(width: AppSpacing.md),
        Expanded(child: names),
        if (!isLargeText) ...[
          const SizedBox(width: AppSpacing.xs),
          amount,
          const SizedBox(width: AppSpacing.xs),
        ],
        remove,
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      // Large text moves the amount below, so the name keeps its width.
      child: isLargeText
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [head, amount],
            )
          : head,
    );
  }
}

class _Names extends StatelessWidget {
  const new({required this.food, required this.isDiary, required this.listed});

  final CollectedFood food;
  final bool isDiary;
  final List<ProductSearchMacroGrams> listed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final brand = food.brand?.trim() ?? '';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.tight,
      children: [
        Text(
          food.name,
          style: textTheme.titleSmall?.copyWith(color: colors.ink),
        ),
        if (brand.isNotEmpty)
          Text(
            brand,
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
        if (isDiary)
          ProductSearchMacros(
            fat: food.fat,
            carbs: food.carbs,
            protein: food.protein,
            listed: listed,
          ),
      ],
    );
  }
}

/// The amount with its unit, underlined as a value to change, and below it
/// what it means.
class _Amount extends StatelessWidget {
  const new({
    required this.food,
    required this.isDiary,
    required this.onPressed,
  });

  final CollectedFood food;
  final bool isDiary;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = FoodLabelColors.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: colors.muted);
    final (text, value) = _amountText(l10n);
    final below = _below(l10n);
    final limit = food.stockLimit;
    final unit = switch (food.amount) {
      CollectedMeasure(:final unit) || CollectedPieces(:final unit) => unit,
      CollectedPacks() => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextButton(
          key: ProductSearchCollectionRow.amountKey(food.key),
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
        ),
        if (below != null) _underAmount(Text(below, style: muted)),
        if (food.isOverStock && limit != null)
          _underAmount(
            Text(
              l10n.productSearchOnlyLeft(
                productSearchAmountText(l10n, limit, unit),
              ),
              style: muted?.copyWith(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }

  /// [child] ending on the right edge of the amount above it (K59).
  Widget _underAmount(Widget child) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.tight),
    child: child,
  );

  /// "90 g", "6 Stück", "1 Packung", and the number in it.
  (String, String?) _amountText(AppLocalizations l10n) {
    switch (food.amount) {
      case CollectedPacks(:final count):
        return (l10n.productSearchListPackages(count), '$count');
      case CollectedPieces(:final count):
        return (l10n.productSearchListPieces(count), '$count');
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

  /// The kcal of the amount in the diary; in the Vorrat what a piece weighs
  /// or a pack holds.
  String? _below(AppLocalizations l10n) {
    if (isDiary) {
      final kcal = food.amount.isEmpty ? null : food.kcal;
      return kcal == null ? null : l10n.productSearchKcal('${kcal.round()}');
    }
    return switch (food.amount) {
      CollectedPacks(:final count, :final size?) => _perPack(
        l10n,
        count,
        productSearchSizeText(l10n, size),
      ),
      CollectedPacks(:final count, :final pieces?) => _perPack(
        l10n,
        count,
        productSearchAmountText(
          l10n,
          pieces.toDouble(),
          InventoryAmountUnit.piece,
        ),
      ),
      CollectedPieces(:final pieceWeight, :final unit) =>
        l10n.productSearchListPerAmount(
          productSearchAmountText(l10n, pieceWeight, unit),
        ),
      CollectedPacks() || CollectedMeasure() => null,
    };
  }

  /// [size] of one of [count] packs: "500 g", or "je 500 g" for several.
  String _perPack(AppLocalizations l10n, int count, String size) =>
      count == 1 ? size : l10n.productSearchListPerAmount(size);
}
