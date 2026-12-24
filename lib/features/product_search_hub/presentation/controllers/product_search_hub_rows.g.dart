// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_search_hub_rows.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The rows of "Zuletzt", with what the Vorrat holds of each. The food
/// [withoutItemId] is neither one of them nor part of their stock (K70).

@ProviderFor(productSearchHubRecentRows)
final productSearchHubRecentRowsProvider = ProductSearchHubRecentRowsFamily._();

/// The rows of "Zuletzt", with what the Vorrat holds of each. The food
/// [withoutItemId] is neither one of them nor part of their stock (K70).

final class ProductSearchHubRecentRowsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProductSearchRow>>,
          AsyncValue<List<ProductSearchRow>>,
          AsyncValue<List<ProductSearchRow>>
        >
    with $Provider<AsyncValue<List<ProductSearchRow>>> {
  /// The rows of "Zuletzt", with what the Vorrat holds of each. The food
  /// [withoutItemId] is neither one of them nor part of their stock (K70).
  ProductSearchHubRecentRowsProvider._({
    required ProductSearchHubRecentRowsFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'productSearchHubRecentRowsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$productSearchHubRecentRowsHash();

  @override
  String toString() {
    return r'productSearchHubRecentRowsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ProductSearchRow>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ProductSearchRow>> create(Ref ref) {
    final argument = this.argument as String?;
    return productSearchHubRecentRows(ref, withoutItemId: argument);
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

  @override
  bool operator ==(Object other) {
    return other is ProductSearchHubRecentRowsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$productSearchHubRecentRowsHash() =>
    r'a6310078dd2a590936ca411b492facf7bfd1c6cc';

/// The rows of "Zuletzt", with what the Vorrat holds of each. The food
/// [withoutItemId] is neither one of them nor part of their stock (K70).

final class ProductSearchHubRecentRowsFamily extends $Family
    with
        $FunctionalFamilyOverride<AsyncValue<List<ProductSearchRow>>, String?> {
  ProductSearchHubRecentRowsFamily._()
    : super(
        retry: null,
        name: r'productSearchHubRecentRowsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The rows of "Zuletzt", with what the Vorrat holds of each. The food
  /// [withoutItemId] is neither one of them nor part of their stock (K70).

  ProductSearchHubRecentRowsProvider call({String? withoutItemId}) =>
      ProductSearchHubRecentRowsProvider._(argument: withoutItemId, from: this);

  @override
  String toString() => r'productSearchHubRecentRowsProvider';
}
