// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_search_collection_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The collection of the open search (#940). One per search: it goes when the
/// search closes.

@ProviderFor(ProductSearchCollectionController)
final productSearchCollectionControllerProvider =
    ProductSearchCollectionControllerProvider._();

/// The collection of the open search (#940). One per search: it goes when the
/// search closes.
final class ProductSearchCollectionControllerProvider
    extends
        $NotifierProvider<
          ProductSearchCollectionController,
          ProductSearchCollection
        > {
  /// The collection of the open search (#940). One per search: it goes when the
  /// search closes.
  ProductSearchCollectionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productSearchCollectionControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$productSearchCollectionControllerHash();

  @$internal
  @override
  ProductSearchCollectionController create() =>
      ProductSearchCollectionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProductSearchCollection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProductSearchCollection>(value),
    );
  }
}

String _$productSearchCollectionControllerHash() =>
    r'eb4788f921e74a0344b08fd0923d139993a48e43';

/// The collection of the open search (#940). One per search: it goes when the
/// search closes.

abstract class _$ProductSearchCollectionController
    extends $Notifier<ProductSearchCollection> {
  ProductSearchCollection build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<ProductSearchCollection, ProductSearchCollection>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProductSearchCollection, ProductSearchCollection>,
              ProductSearchCollection,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
