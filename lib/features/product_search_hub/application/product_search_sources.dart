import 'dart:developer' show log;

import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';

/// Log name of the product search hub search.
const productSearchHubSearchLogName = 'ProductSearchHubSearchPage';

/// Results of one search source. A failed source counts as empty, so the
/// other source can still show its products; `failed` marks an empty result
/// that proves nothing.
typedef ProductSearchSourceResults<T> = ({List<T> results, bool failed});

/// Searches the catalog of shared foods, by [barcode] when the query is one.
Future<ProductSearchSourceResults<GlobalFoodItem>> lookupCatalogSearchSource({
  required GlobalFoodItemRepository? repository,
  required String query,
  required String? barcode,
  required String? store,
  required int limit,
}) async {
  if (repository == null) {
    return (results: const <GlobalFoodItem>[], failed: false);
  }
  try {
    final items = barcode != null
        ? await repository.searchCandidates(barcode: barcode, limit: limit)
        : await repository.searchCandidates(
            normalizedName: normalizeGlobalFoodText(query),
            normalizedStoreName: store != null
                ? normalizeGlobalFoodText(store)
                : null,
            searchTokens: buildGlobalFoodSearchTokens(name: query),
            limit: limit,
          );
    return (results: items, failed: false);
  } on Object catch (error, stackTrace) {
    _logFailure('Global food item search', query, error, stackTrace);
    return (results: const <GlobalFoodItem>[], failed: true);
  }
}

/// Searches Open Food Facts. A [barcode] that the search does not find, or
/// whose search failed, is looked up at the barcode endpoint.
Future<ProductSearchSourceResults<OffProductSearchResult>>
lookupOffSearchSource({
  required OffProductSearchRepository repository,
  required String query,
  required String? barcode,
  required String? store,
  required String? brand,
  required String? weight,
  required int limit,
}) async {
  try {
    var results = const <OffProductSearchResult>[];
    try {
      results = await repository.search(
        query: query,
        limit: limit,
        store: store,
        brand: brand,
        weight: weight,
      );
    } on Object catch (error, stackTrace) {
      // The barcode endpoint can still answer, and it reports its own failure.
      if (barcode == null) rethrow;
      _logFailure('Open Food Facts search', query, error, stackTrace);
    }
    if (results.isNotEmpty || barcode == null) {
      return (results: results, failed: false);
    }
    final candidates = await repository.lookupCandidatesByBarcode(
      barcode: barcode,
    );
    return (results: candidates, failed: false);
  } on Object catch (error, stackTrace) {
    _logFailure('Open Food Facts search', query, error, stackTrace);
    return (results: const <OffProductSearchResult>[], failed: true);
  }
}

void _logFailure(
  String source,
  String query,
  Object error,
  StackTrace stackTrace,
) {
  log(
    '$source failed for query "$query".',
    name: productSearchHubSearchLogName,
    error: error,
    stackTrace: stackTrace,
  );
}
