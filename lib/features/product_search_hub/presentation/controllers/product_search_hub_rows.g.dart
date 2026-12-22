// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_search_hub_rows.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The rows of the own packs for [query], from the Vorrat the app loads.

@ProviderFor(productSearchHubOwnRows)
final productSearchHubOwnRowsProvider = ProductSearchHubOwnRowsFamily._();

/// The rows of the own packs for [query], from the Vorrat the app loads.

final class ProductSearchHubOwnRowsProvider
    extends
        $FunctionalProvider<
          List<ProductSearchRow>,
          List<ProductSearchRow>,
          List<ProductSearchRow>
        >
    with $Provider<List<ProductSearchRow>> {
  /// The rows of the own packs for [query], from the Vorrat the app loads.
  ProductSearchHubOwnRowsProvider._({
    required ProductSearchHubOwnRowsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'productSearchHubOwnRowsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$productSearchHubOwnRowsHash();

  @override
  String toString() {
    return r'productSearchHubOwnRowsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<ProductSearchRow>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<ProductSearchRow> create(Ref ref) {
    final argument = this.argument as String;
    return productSearchHubOwnRows(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ProductSearchRow> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ProductSearchRow>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProductSearchHubOwnRowsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$productSearchHubOwnRowsHash() =>
    r'9c5957443d9673f9e674e5ff07be092613b54ab1';

/// The rows of the own packs for [query], from the Vorrat the app loads.

final class ProductSearchHubOwnRowsFamily extends $Family
    with $FunctionalFamilyOverride<List<ProductSearchRow>, String> {
  ProductSearchHubOwnRowsFamily._()
    : super(
        retry: null,
        name: r'productSearchHubOwnRowsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The rows of the own packs for [query], from the Vorrat the app loads.

  ProductSearchHubOwnRowsProvider call(String query) =>
      ProductSearchHubOwnRowsProvider._(argument: query, from: this);

  @override
  String toString() => r'productSearchHubOwnRowsProvider';
}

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
