// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_search_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the product search service.

@ProviderFor(productSearchService)
final productSearchServiceProvider = ProductSearchServiceProvider._();

/// Provides the product search service.

final class ProductSearchServiceProvider
    extends
        $FunctionalProvider<
          ProductSearchService,
          ProductSearchService,
          ProductSearchService
        >
    with $Provider<ProductSearchService> {
  /// Provides the product search service.
  ProductSearchServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productSearchServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productSearchServiceHash();

  @$internal
  @override
  $ProviderElement<ProductSearchService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProductSearchService create(Ref ref) {
    return productSearchService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProductSearchService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProductSearchService>(value),
    );
  }
}

String _$productSearchServiceHash() =>
    r'7956e7b539782233cae049485a592cb74d02794b';
