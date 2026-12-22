import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_save_button.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_value_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The bottom of the collected list: in the diary "Zusammen" with F, KH and E
/// and the button with the kcal of all, in the Vorrat only the button.
class ProductSearchCollectionFooter extends StatelessWidget {
  /// Creates the footer of [foods].
  const new({
    required this.foods,
    required this.isDiary,
    required this.onSave,
    super.key,
  });

  /// Key of the save button.
  static const saveKey = Key('product_search_collection_list_save');

  /// The collected foods.
  final List<CollectedFood> foods;

  /// Whether they go into the diary, not into the Vorrat.
  final bool isDiary;

  /// Saves everything; null while it cannot be saved.
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final kcal = collectedSum(foods, (food) => food.kcal)?.round();
    final label = !isDiary
        ? l10n.productSearchSaveStock
        : kcal == null
        ? l10n.productSearchSaveDiary
        : l10n.productSearchListSaveDiaryKcal('$kcal');
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (isDiary)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  l10n.productSearchTotal,
                  style: textTheme.bodySmall?.copyWith(
                    color: FoodLabelColors.of(context).muted,
                  ),
                ),
                ProductSearchMacros(
                  fat: collectedSum(foods, (food) => food.fat),
                  carbs: collectedSum(foods, (food) => food.carbs),
                  protein: collectedSum(foods, (food) => food.protein),
                ),
              ],
            ),
          ProductSearchSaveButton(
            key: saveKey,
            label: label,
            onPressed: onSave,
          ),
        ],
      ),
    );
  }
}
