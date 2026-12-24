import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_top_row_layout.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collect_page_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collection_save_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_footer.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the list of the collected foods shows (K26, K34): the top row, the
/// foods, and the save button. While [isBusy], nothing in it can be tapped.
class ProductSearchCollectionView extends ConsumerWidget {
  /// Creates the view of [foods].
  const new({
    required this.args,
    required this.foods,
    required this.isBusy,
    this.onBack,
    this.onAmountPressed,
    this.onRemove,
    this.onSave,
    this.onPlan,
    this.onPlanDays,
    super.key,
  });

  /// Key of the row that goes back to the search for more.
  static const moreKey = Key('product_search_collection_more');

  /// Route args of the search.
  final ProductSearchHubRouteArgs args;

  /// The collected foods.
  final List<CollectedFood> foods;

  /// Whether the foods are being saved.
  final bool isBusy;

  /// Goes back to the search.
  final VoidCallback? onBack;

  /// Changes the amount of a food.
  final ValueChanged<CollectedFood>? onAmountPressed;

  /// Takes a food out.
  final ValueChanged<CollectedFood>? onRemove;

  /// Saves everything; null while it cannot be saved.
  final VoidCallback? onSave;

  /// Plans everything for the day at the top (K53).
  final VoidCallback? onPlan;

  /// Plans everything on several days.
  final VoidCallback? onPlanDays;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    // A later day has no "Planen" part: saving plans it (K53).
    final collection = ref.watch(productSearchCollectionControllerProvider);
    final plans = productSearchCollectionPlans(
      collection,
      args,
      ref.watch(clockProvider)(),
    );
    final back = IconButton(
      onPressed: isBusy ? null : onBack,
      color: colors.ink,
      icon: Icon(
        Icons.arrow_back_rounded,
        semanticLabel: l10n.productSearchLabelBackToSearch,
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: IgnorePointer(
                ignoring: isBusy,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: args.isDiary
                          ? EatTopRowLayout(
                              close: back,
                              when: _When(args: args),
                              whenAtStart: true,
                              plan: plans
                                  ? null
                                  : EatPagePlanButton(
                                      onPlan: onPlan,
                                      // The arrow stays, also in the
                                      // view that nothing can be tapped in.
                                      onPlanDays: onPlanDays ?? () {},
                                      enabled: !isBusy && collection.canPlan,
                                    ),
                            )
                          : Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: back,
                            ),
                    ),
                    Expanded(child: _list(context)),
                  ],
                ),
              ),
            ),
            ProductSearchCollectionFooter(
              foods: foods,
              isDiary: args.isDiary,
              plans: plans,
              onSave: isBusy ? null : onSave,
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final listed = [
      for (final food in foods)
        (fat: food.fat, carbs: food.carbs, protein: food.protein),
    ];
    final largestKcal = [for (final food in foods) food.kcal].nonNulls
        .fold<double>(0, math.max);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      children: [
        for (final food in foods) ...[
          ProductSearchCollectionRow(
            food: food,
            isDiary: args.isDiary,
            onAmountPressed: () => onAmountPressed?.call(food),
            onRemove: () => onRemove?.call(food),
            listed: listed,
            largestKcal: largestKcal,
          ),
          Divider(height: 1, color: colors.rule),
        ],
        ListTile(
          key: moreKey,
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.add_rounded),
          title: Text(l10n.productSearchMoreRow),
          onTap: onBack,
        ),
        if (args.isDiary)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: EatMealTable(
              meal: EatMealNutrition.combine([
                for (final food in foods) food.mealFood,
              ]),
            ),
          ),
      ],
    );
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
