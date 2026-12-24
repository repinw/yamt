import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collection_save_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_replace_bar.dart';

/// The bar below the two actions of the search page: what is collected (K24),
/// or in "Produkt ersetzen" what replaces what (K72). Nothing without either.
class ProductSearchHubBottomBar extends ConsumerWidget {
  /// Creates the bar.
  const new({
    required this.args,
    required this.collection,
    required this.picked,
    required this.isCompact,
    required this.hasActionsAbove,
    required this.onOpenList,
    required this.onSaveCollection,
    required this.onReplace,
    super.key,
  });

  /// Route args of the search.
  final ProductSearchHubRouteArgs args;

  /// The collected foods.
  final ProductSearchCollection collection;

  /// The plain food picked to replace with.
  final ProductSearchRow? picked;

  /// Whether the page has too little room for more than one line (S72).
  final bool isCompact;

  /// Whether the two actions stand right above.
  final bool hasActionsAbove;

  /// Opens the list of the collected foods.
  final VoidCallback onOpenList;

  /// Saves the collected foods.
  final VoidCallback onSaveCollection;

  /// Replaces with the food of the picked row.
  final ValueChanged<ProductSearchRow> onReplace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Widget bar;
    if (!collection.isEmpty) {
      // For a later day the bar plans instead (K53).
      final plans = productSearchCollectionPlans(
        collection,
        args,
        ref.watch(clockProvider)(),
      );
      final canSave = plans ? collection.canPlan : collection.canSave;
      bar = ProductSearchCollectionBar(
        foods: collection.foods,
        latest: collection.latest!,
        isDiary: args.isDiary,
        isCompact: isCompact,
        plans: plans,
        onOpenList: onOpenList,
        onSave: canSave ? onSaveCollection : null,
      );
    } else if ((picked, picked?.genericFood, args.item) case (
      final row?,
      final food?,
      final replaced?,
    )) {
      bar = ProductSearchReplaceBar(
        args: args,
        replaced: replaced,
        row: row,
        food: food,
        onReplace: () => onReplace(row),
      );
    } else {
      return const SizedBox.shrink();
    }
    return Padding(
      // 8 pixels between the buttons and the bar (K58).
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        hasActionsAbove ? 0 : AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.xs,
      ),
      child: bar,
    );
  }
}
