import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_save_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The strip at the bottom that shows the collection (K24): the count, the
/// food collected last, and the save button. A tap on the left part opens the
/// list (K25). Compact, it is one line without the food and the kcal (S72).
class ProductSearchCollectionBar extends StatelessWidget {
  /// Creates the bar of [foods], which holds at least one.
  const new({
    required this.foods,
    required this.latest,
    required this.isDiary,
    required this.onOpenList,
    required this.onSave,
    required this.isCompact,
    super.key,
  });

  /// Key of the left part, which opens the list.
  static const openListKey = Key('product_search_collection_open_list');

  /// Key of the save button.
  static const saveKey = Key('product_search_collection_save');

  /// The collected foods.
  final List<CollectedFood> foods;

  /// The food collected last, which the bar names.
  final CollectedFood latest;

  /// Whether they go into the diary, not into the Vorrat.
  final bool isDiary;

  /// Opens the list.
  final VoidCallback onOpenList;

  /// Saves everything; null while it cannot be saved.
  final VoidCallback? onSave;

  /// Whether the page has too little room for the food collected last.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >
        AppProductSearch.largeTextScale;
    final summary = _Summary(
      foods: foods,
      latest: latest,
      isDiary: isDiary,
      isCompact: isCompact,
      onPressed: onOpenList,
    );
    final save = ProductSearchSaveButton(
      key: saveKey,
      label: isDiary
          ? l10n.productSearchSaveDiary
          : l10n.productSearchSaveStock,
      onPressed: onSave,
    );
    return Material(
      color: colors.tile,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        // Large text puts the button below, so name and amount keep room.
        child: isCompact
            ? Row(
                spacing: AppSpacing.xs,
                children: [
                  summary,
                  Expanded(child: save),
                ],
              )
            : isLargeText
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [summary, save],
              )
            : Row(
                spacing: AppSpacing.xs,
                children: [
                  Expanded(child: summary),
                  save,
                ],
              ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const new({
    required this.foods,
    required this.latest,
    required this.isDiary,
    required this.isCompact,
    required this.onPressed,
  });

  final List<CollectedFood> foods;
  final CollectedFood latest;
  final bool isDiary;
  final bool isCompact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final (title, below) = _lines(l10n);
    return TextButton(
      key: ProductSearchCollectionBar.openListKey,
      style: TextButton.styleFrom(
        foregroundColor: colors.ink,
        minimumSize: const Size.square(AppSizes.minTapTarget),
        padding: const EdgeInsets.all(AppSpacing.xxs),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      onPressed: onPressed,
      child: Semantics(
        label: l10n.productSearchLabelOpenList(foods.length),
        excludeSemantics: true,
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            _Count(count: foods.length),
            if (!isCompact)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleSmall),
                    if (below.isNotEmpty)
                      Text(
                        below,
                        style: context
                            .graphitRegularNumberOn(textTheme.bodySmall)
                            ?.copyWith(color: colors.muted),
                      ),
                  ],
                ),
              ),
            const Icon(Icons.expand_less_rounded),
          ],
        ),
      ),
    );
  }

  /// The food collected last with its amount, and below it the kcal of all
  /// in the diary, its amount in the Vorrat.
  (String, String) _lines(AppLocalizations l10n) {
    final amount = productSearchBarAmountText(l10n, latest.amount);
    if (!isDiary) return (latest.name, amount);
    final kcal = collectedSum(foods, (food) => food.kcal)?.round();
    return (
      amount.isEmpty
          ? latest.name
          : l10n.productSearchBarItem(latest.name, amount),
      kcal == null
          ? ''
          : foods.length == 1
          ? l10n.productSearchKcal('$kcal')
          : l10n.productSearchBarTotal('$kcal'),
    );
  }
}

/// The number of collected foods in a circle.
class _Count extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.ink, shape: BoxShape.circle),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppProductSearch.countSize,
          minHeight: AppProductSearch.countSize,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              '$count',
              style: context
                  .graphitNumberOn(Theme.of(context).textTheme.labelLarge)
                  ?.copyWith(color: colors.paper),
            ),
          ),
        ),
      ),
    );
  }
}
