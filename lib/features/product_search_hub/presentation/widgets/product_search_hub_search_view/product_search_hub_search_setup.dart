import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_generic_rows.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_hit_order.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_service.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_typed_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_coordinator.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_lookup.dart';

/// The search of one search page: the lookup of its way in, the order of the
/// hits, and the rows of its brand hits. [args] and [lookupProducts] are read
/// at each search.
ProductSearchHubSearchCoordinator productSearchHubSearchCoordinator({
  required WidgetRef ref,
  required ProductSearchHubRouteArgs Function() args,
  required ProductSearchHubSearchLookup? Function() lookupProducts,
  required VoidCallback onStateChanged,
}) {
  List<InventoryItem> vorrat() =>
      ref.read(inventoryItemsProvider).value ?? const [];
  Set<String> milliliterFoods() => productSearchMilliliterFoods(vorrat());
  // Only the ways in with a plus read a typed amount (K62).
  ProductSearchTypedQuery typed(String text) =>
      productSearchTypedQuery(text, takesAmount: args().offersPlus);
  return ProductSearchHubSearchCoordinator(
    onStateChanged: onStateChanged,
    searchWords: (text) => typed(text).words,
    searchLookup: ({required query, required limit, store, brand, weight}) {
      return lookupProductSearchHubRouteProducts(
        service: ref.read(productSearchServiceProvider),
        lookupProducts: lookupProducts(),
        args: args(),
        query: query,
        limit: limit,
      );
    },
    orderHits: (results, query, genericFoods) => productSearchOrderHits(
      results,
      query: query,
      milliliterFoods: milliliterFoods(),
      generic: productSearchOrderFood(genericFoods),
    ),
    // The recipe view draws its own rows.
    buildRows: (results, query, genericFoods) => args().isRecipe
        ? const []
        : productSearchBrandRows(
            results,
            query: query,
            milliliterFoods: milliliterFoods(),
            genericFoods: genericFoods,
            isDiary: args().isDiary,
          ),
    arrangeRows: (text, brandRows, genericFoods) {
      final (words: query, :amount) = typed(text);
      return productSearchShownRows(
        // The recipe view draws the Vorrat's foods itself. A code finds own
        // packs only where the foods are picked to eat or to buy (K51). The
        // food being replaced is no food to pick (K70).
        vorrat:
            args().isRecipe ||
                (!args().offersPlus && productSearchBarcode(query) != null)
            ? const []
            : [
                for (final item in vorrat())
                  if (item.id != args().replacedItemId) item,
              ],
        query: query,
        brandRows: brandRows,
        genericFoods: genericFoods,
        typed: amount,
        isDiary: args().isDiary,
      );
    },
  );
}
