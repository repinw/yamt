import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_amount.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_picture.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_value_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One collected food in the list (K26, K34): picture, in the diary with the
/// kcal of the amount below it (K89), name and brand, the amount that a tap
/// changes, and the "x" that takes it out.
class ProductSearchCollectionRow extends StatelessWidget {
  /// Creates the row of [food].
  new({
    required this.food,
    required this.isDiary,
    required this.onAmountPressed,
    required this.onRemove,
    this.listed = const [],
    this.largestKcal = 0,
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

  /// The largest kcal of the foods of the list, which sets the one width of
  /// their pictures (K89).
  final double largestKcal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // What the search row showed: the picture of the product or Vorrat item.
    final foodPicture = ProductSearchRowPicture(
      name: food.name,
      fillsFrame: isDiary,
      imageUrl: food.imageUrl,
      item: switch (food.source) {
        CollectedNewFood(:final result) => result.item,
        CollectedStockFood(:final packs) => packs.first,
      },
    );
    final kcal = food.amount.isEmpty ? null : food.kcal;
    final picture = isDiary
        ? AppKcalPicture(
            picture: foodPicture,
            kcal: kcal == null ? null : _kcalText(l10n, kcal),
            width: AppKcalPicture.widthFor(context, [
              _kcalText(l10n, largestKcal),
            ], barHeight: AppProductSearch.kcalBarHeight),
            pictureHeight: AppProductSearch.kcalPictureHeight,
            barHeight: AppProductSearch.kcalBarHeight,
            radius: AppProductSearch.kcalPictureRadius,
          )
        : foodPicture;
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >
        AppProductSearch.largeTextScale;
    final macros = ProductSearchMacros(
      fat: food.fat,
      carbs: food.carbs,
      protein: food.protein,
      listed: listed,
    );
    final amount = ProductSearchCollectionAmount(
      amountKey: ProductSearchCollectionRow.amountKey(food.key),
      food: food,
      isDiary: isDiary,
      onPressed: onAmountPressed,
    );
    final below = _below(l10n);
    final belowAmount = below == null ? null : _UnderAmount(below);
    final limit = food.stockLimit;
    final onlyLeft = food.isOverStock && limit != null
        ? _UnderAmount(
            l10n.productSearchOnlyLeft(
              productSearchAmountText(l10n, limit, _unit),
            ),
            color: Theme.of(context).colorScheme.error,
          )
        : null;
    final remove = IconButton(
      onPressed: onRemove,
      color: FoodLabelColors.of(context).muted,
      icon: Icon(
        Icons.close_rounded,
        semanticLabel: l10n.productSearchLabelRemove(food.name),
      ),
    );

    // In the diary F, KH and E have the last line for themselves (K26). Large
    // text moves the amount below, so the name keeps its width.
    final Widget content;
    if (isDiary && !isLargeText) {
      content = Row(
        children: [
          picture,
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  spacing: AppSpacing.xs,
                  children: [
                    Expanded(child: _Names(food: food)),
                    amount,
                  ],
                ),
                ?onlyLeft,
                Align(alignment: Alignment.centerLeft, child: macros),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          remove,
        ],
      );
    } else {
      final amountColumn = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [amount, ?belowAmount, ?onlyLeft],
      );
      final head = Row(
        children: [
          picture,
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _Names(food: food, macros: isDiary ? macros : null),
          ),
          if (!isLargeText) ...[
            const SizedBox(width: AppSpacing.xs),
            amountColumn,
            const SizedBox(width: AppSpacing.xs),
          ],
          remove,
        ],
      );
      content = isLargeText
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [head, amountColumn],
            )
          : head;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: content,
    );
  }

  static String _kcalText(AppLocalizations l10n, double kcal) =>
      l10n.productSearchKcal(productSearchKcalNumber(l10n, kcal));

  InventoryAmountUnit? get _unit => switch (food.amount) {
    CollectedMeasure(:final unit) || CollectedPieces(:final unit) => unit,
    CollectedUnweighedPieces() => InventoryAmountUnit.piece,
    CollectedPacks() => null,
  };

  /// What a piece weighs or a pack holds, in the Vorrat.
  String? _below(AppLocalizations l10n) {
    if (isDiary) return null;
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
      CollectedPacks() ||
      CollectedMeasure() ||
      CollectedUnweighedPieces() => null,
    };
  }

  /// [size] of one of [count] packs: "500 g", or "je 500 g" for several.
  String _perPack(AppLocalizations l10n, int count, String size) =>
      count == 1 ? size : l10n.productSearchListPerAmount(size);
}

class _Names extends StatelessWidget {
  const new({required this.food, this.macros});

  final CollectedFood food;

  /// F, KH and E where they stand below the name, not on the last line.
  final Widget? macros;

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
        ?macros,
      ],
    );
  }
}

/// A line below the amount, ending on its right edge (K59).
class _UnderAmount extends StatelessWidget {
  const new(this.text, {this.color});

  final String text;

  /// The color of the text; muted without one.
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.tight),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: color ?? FoodLabelColors.of(context).muted),
    ),
  );
}
