import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collect_page_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_sheet.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_footer.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The list of everything collected (K26, K34), over the search. It closes
/// with true when the cook saves there, and by itself when nothing is left.
class ProductSearchCollectionPage extends ConsumerWidget {
  /// Creates the list of the search [args].
  const new({required this.args, super.key});

  /// Key of the row that goes back to the search for more.
  static const moreKey = Key('product_search_collection_more');

  /// Route args of the search.
  final ProductSearchHubRouteArgs args;

  /// Opens the list; true means that the cook wants to save.
  static Future<bool> open(
    BuildContext context,
    ProductSearchHubRouteArgs args,
  ) async {
    final save = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ProductSearchCollectionPage(args: args),
      ),
    );
    return save ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    ref.listen(
      productSearchCollectionControllerProvider.select((c) => c.isEmpty),
      (_, isEmpty) {
        if (isEmpty && (ModalRoute.of(context)?.isCurrent ?? false)) {
          Navigator.of(context).pop(false);
        }
      },
    );
    final collection = ref.watch(productSearchCollectionControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    color: colors.ink,
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      semanticLabel: l10n.productSearchLabelBackToSearch,
                    ),
                  ),
                  if (args.isDiary) Flexible(child: _When(args: args)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                children: [
                  for (final food in collection.foods) ...[
                    ProductSearchCollectionRow(
                      food: food,
                      isDiary: args.isDiary,
                      onAmountPressed: () => _changeAmount(context, ref, food),
                      onRemove: () => ref
                          .read(
                            productSearchCollectionControllerProvider.notifier,
                          )
                          .remove(food.key),
                    ),
                    Divider(height: 1, color: colors.rule),
                  ],
                  ListTile(
                    key: moreKey,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.add_rounded),
                    title: Text(l10n.productSearchMoreRow),
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  if (args.isDiary)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      child: EatMealTable(
                        meal: EatMealNutrition.combine([
                          for (final food in collection.foods) food.mealFood,
                        ]),
                      ),
                    ),
                ],
              ),
            ),
            ProductSearchCollectionFooter(
              foods: collection.foods,
              isDiary: args.isDiary,
              onSave: collection.canSave
                  ? () => Navigator.of(context).pop(true)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeAmount(
    BuildContext context,
    WidgetRef ref,
    CollectedFood food,
  ) async {
    final controller = ref.read(
      productSearchCollectionControllerProvider.notifier,
    );
    final amount = await showProductSearchAmountSheet(
      context,
      food: food.name,
      amount: food.amount,
      // An amount of the diary may be taken away; saving then waits (K30).
      allowsEmpty: args.isDiary,
    );
    if (amount != null) controller.changeAmount(food.key, amount);
  }
}

/// The day and meal the foods go to, to change them (#523).
class _When extends ConsumerWidget {
  const new({required this.args});

  final ProductSearchHubRouteArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final when = productSearchCollectionWhen(
      ref.watch(productSearchCollectionControllerProvider),
      args,
      now,
    );
    ProductSearchCollectionController controller() =>
        ref.read(productSearchCollectionControllerProvider.notifier);
    return EatWhenMenu(
      loggedAt: when.loggedAt,
      today: now,
      mealType: when.mealType,
      allowsPlanDays: true,
      onMealTypeChanged: (mealType) =>
          controller().changeWhen(mealType: mealType),
      onDayPicked: (day) =>
          controller().changeWhen(loggedAt: loggedAtOnDay(day, now: now)),
    );
  }
}
