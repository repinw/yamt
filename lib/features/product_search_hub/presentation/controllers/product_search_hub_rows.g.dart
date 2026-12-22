// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_search_hub_rows.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The rows of "Zuletzt", with what the Vorrat holds of each.

@ProviderFor(productSearchHubRecentRows)
final productSearchHubRecentRowsProvider =
    ProductSearchHubRecentRowsProvider._();

/// The rows of "Zuletzt", with what the Vorrat holds of each.

final class ProductSearchHubRecentRowsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProductSearchRow>>,
          AsyncValue<List<ProductSearchRow>>,
          AsyncValue<List<ProductSearchRow>>
        >
    with $Provider<AsyncValue<List<ProductSearchRow>>> {
  /// The rows of "Zuletzt", with what the Vorrat holds of each.
  ProductSearchHubRecentRowsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productSearchHubRecentRowsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productSearchHubRecentRowsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ProductSearchRow>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ProductSearchRow>> create(Ref ref) {
    return productSearchHubRecentRows(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ProductSearchRow>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<ProductSearchRow>>>(
        value,
      ),
    );
  }
}

String _$productSearchHubRecentRowsHash() =>
    r'949a584339bbd11d4f172fe36a1d997ecfe963f0';
