import 'package:yamt/features/inventory/presentation/models/'
    'inventory_manual_add_quick_eat_config.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

/// Builds product-search child quick-eat config for the way in. [collects]
/// says that the food joins the collection (K52).
InventoryManualAddQuickEatConfig productSearchHubQuickEatConfig(
  ProductSearchHubRouteArgs args, {
  bool collects = false,
}) {
  return InventoryManualAddQuickEatConfig(
    quickEatOnly: args.isDiary,
    preselectedMealType: args.preselectedMealType,
    preselectedLoggedAt: args.preselectedLoggedAt,
    collects: collects,
    replaces: args.opensAsSheet,
    fillsReceiptLine: args.isReceiptLine,
    offersMore: args.offersPlus && !collects,
  );
}
