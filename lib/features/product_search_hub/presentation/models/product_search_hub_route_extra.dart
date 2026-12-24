import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_search_request.dart';
import 'package:yamt/features/product_search_hub/domain/product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

/// Resolves route args from go_router extra.
ProductSearchHubRouteArgs resolveProductSearchHubRouteArgs(Object? extra) {
  if (extra is ProductSearchHubRouteArgs) {
    return extra;
  }
  if (extra is InventoryManualProductSearchRequest) {
    return ProductSearchHubRouteArgs.selection(
      item: extra.item,
      initialIntent: extra.startsWithAi
          ? ProductSearchHubInitialIntent.ai
          : ProductSearchHubInitialIntent.launcher,
      reestimates: extra.startsWithAi,
      replacesPlainFood: extra.replacesPlainFood,
      replacesProduct: true,
      includeStoreInSearch: extra.includeStoreInSearch,
      includeWeightInSearch: extra.includeWeightInSearch,
    );
  }
  if (extra is ProductSearchHubMode) {
    return ProductSearchHubRouteArgs(mode: extra);
  }
  return const ProductSearchHubRouteArgs.inventory();
}
