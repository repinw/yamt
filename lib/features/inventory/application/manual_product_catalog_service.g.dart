// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_product_catalog_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The manual product catalog service provider.

@ProviderFor(manualProductCatalogService)
final manualProductCatalogServiceProvider =
    ManualProductCatalogServiceProvider._();

/// The manual product catalog service provider.

final class ManualProductCatalogServiceProvider
    extends
        $FunctionalProvider<
          ManualProductCatalogService,
          ManualProductCatalogService,
          ManualProductCatalogService
        >
    with $Provider<ManualProductCatalogService> {
  /// The manual product catalog service provider.
  ManualProductCatalogServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'manualProductCatalogServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$manualProductCatalogServiceHash();

  @$internal
  @override
  $ProviderElement<ManualProductCatalogService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ManualProductCatalogService create(Ref ref) {
    return manualProductCatalogService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ManualProductCatalogService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ManualProductCatalogService>(value),
    );
  }
}

String _$manualProductCatalogServiceHash() =>
    r'06e281d07056de963e97564d1388262bf3c0c0b1';

/// The catalog products that "Erstellen" wrote in this app run (#940).

@ProviderFor(createdCatalogProducts)
final createdCatalogProductsProvider = CreatedCatalogProductsProvider._();

/// The catalog products that "Erstellen" wrote in this app run (#940).

final class CreatedCatalogProductsProvider
    extends
        $FunctionalProvider<
          CreatedCatalogProducts,
          CreatedCatalogProducts,
          CreatedCatalogProducts
        >
    with $Provider<CreatedCatalogProducts> {
  /// The catalog products that "Erstellen" wrote in this app run (#940).
  CreatedCatalogProductsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createdCatalogProductsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createdCatalogProductsHash();

  @$internal
  @override
  $ProviderElement<CreatedCatalogProducts> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreatedCatalogProducts create(Ref ref) {
    return createdCatalogProducts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreatedCatalogProducts value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreatedCatalogProducts>(value),
    );
  }
}

String _$createdCatalogProductsHash() =>
    r'89a9b5419378e2c6f5c26e4481d699fc7e12c6af';
