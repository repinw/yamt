import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

/// Search lookup result for the product search hub.
class ProductSearchHubSearchLookupResult {
  const new _({required this.results, required this.hasFailed});

  /// Successful lookup.
  factory success(List<OffProductSearchResult> results) {
    return ProductSearchHubSearchLookupResult._(
      results: results,
      hasFailed: false,
    );
  }

  /// Failed lookup.
  const new failed()
    : this._(results: const <OffProductSearchResult>[], hasFailed: true);

  /// Visible results.
  final List<OffProductSearchResult> results;

  /// Whether lookup failed.
  final bool hasFailed;
}
