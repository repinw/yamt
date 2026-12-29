import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_save_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The bottom of the collected list: the save button, in the diary with the
/// kcal of all.
class ProductSearchCollectionFooter extends StatelessWidget {
  /// Creates the footer of [foods].
  const new({
    required this.foods,
    required this.isDiary,
    required this.onSave,
    this.plans = false,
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

  /// Whether saving plans the foods, as for a later day (K53).
  final bool plans;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kcal = collectedSum(foods, (food) => food.kcal);
    final label = !isDiary
        ? l10n.productSearchSaveStock
        : plans
        ? l10n.eatPagePlanAction
        : kcal == null
        ? l10n.productSearchSaveDiary
        : l10n.productSearchListSaveDiaryKcal(
            productSearchKcalNumber(l10n, kcal),
          );
    return AppSnackBarFloor(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xs,
          AppSpacing.xl,
          AppSpacing.md,
        ),
        child: SizedBox(
          width: double.infinity,
          child: ProductSearchSaveButton(
            key: saveKey,
            label: label,
            onPressed: onSave,
          ),
        ),
      ),
    );
  }
}
