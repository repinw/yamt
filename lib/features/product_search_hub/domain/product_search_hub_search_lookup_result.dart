import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';

/// Search lookup result for the product search hub.
class ProductSearchHubSearchLookupResult {
  const new _({
    required this.results,
    required this.genericFoods,
    required this.hasFailed,
  });

  /// Successful lookup.
  factory success(
    List<OffProductSearchResult> results, {
    List<GenericFood> genericFoods = const <GenericFood>[],
  }) {
    return ProductSearchHubSearchLookupResult._(
      results: results,
      genericFoods: genericFoods,
      hasFailed: false,
    );
  }

  /// Failed lookup.
  const new failed()
    : this._(
        results: const <OffProductSearchResult>[],
        genericFoods: const <GenericFood>[],
        hasFailed: true,
      );

  /// Visible results.
  final List<OffProductSearchResult> results;

  /// The plain foods of the search, in the order asked for; empty without a
  /// hit (#967).
  final List<GenericFood> genericFoods;

  /// Whether lookup failed.
  final bool hasFailed;
}
