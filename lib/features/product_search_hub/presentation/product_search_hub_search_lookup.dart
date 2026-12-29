import 'package:yamt/features/inventory/data/'
    'global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/'
    'off_product_search_repository.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_service.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_search_lookup_result.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_context.dart';

/// Product search lookup used by the focused hub search route.
typedef ProductSearchHubSearchLookup =
    Future<ProductSearchHubSearchLookupResult> Function({
      required String query,
      required int limit,
      String? store,
      String? brand,
      String? weight,
    });

/// Runs product search for a hub route, including route-provided hints.
Future<ProductSearchHubSearchLookupResult> lookupProductSearchHubRouteProducts({
  required ProductSearchHubRouteArgs args,
  required String query,
  required int limit,
  ProductSearchService? service,
  OffProductSearchRepository? repository,
  ProductSearchHubSearchLookup? lookupProducts,
  GlobalFoodItemRepository? globalFoodItemRepository,
}) {
  final store = productSearchHubSearchStore(args);
  final brand = productSearchHubSearchBrand(args);
  final weight = productSearchHubSearchWeight(args);
  if (lookupProducts != null) {
    return lookupProducts(
      query: query,
      limit: limit,
      store: store,
      brand: brand,
      weight: weight,
    );
  }
  if (service != null) {
    return service.search(
      query: query,
      limit: limit,
      store: store,
      brand: brand,
      weight: weight,
      genericFoods: args.genericFoodOrder,
      everyBarcodeSource: args.asksEveryBarcodeSource,
    );
  }
  if (repository != null) {
    return lookupProductSearchHubProducts(
      repository: repository,
      globalFoodItemRepository: globalFoodItemRepository,
      query: query,
      limit: limit,
      store: store,
      brand: brand,
      weight: weight,
      genericFoods: args.genericFoodOrder,
      everyBarcodeSource: args.asksEveryBarcodeSource,
    );
  }
  return Future.value(const ProductSearchHubSearchLookupResult.failed());
}
