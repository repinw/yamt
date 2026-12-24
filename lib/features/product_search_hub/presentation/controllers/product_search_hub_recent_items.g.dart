// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_search_hub_recent_items.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recently selected manual products, newest first, without the food
/// [withoutItemId] that is being replaced (K70).
///
/// The hub and the focused search both watch it, so the focused search shows
/// the list the hub already loaded.

@ProviderFor(productSearchHubRecentItems)
final productSearchHubRecentItemsProvider =
    ProductSearchHubRecentItemsFamily._();

/// Recently selected manual products, newest first, without the food
/// [withoutItemId] that is being replaced (K70).
///
/// The hub and the focused search both watch it, so the focused search shows
/// the list the hub already loaded.

final class ProductSearchHubRecentItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InventoryItem>>,
          List<InventoryItem>,
          FutureOr<List<InventoryItem>>
        >
    with
        $FutureModifier<List<InventoryItem>>,
        $FutureProvider<List<InventoryItem>> {
  /// Recently selected manual products, newest first, without the food
  /// [withoutItemId] that is being replaced (K70).
  ///
  /// The hub and the focused search both watch it, so the focused search shows
  /// the list the hub already loaded.
  ProductSearchHubRecentItemsProvider._({
    required ProductSearchHubRecentItemsFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'productSearchHubRecentItemsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$productSearchHubRecentItemsHash();

  @override
  String toString() {
    return r'productSearchHubRecentItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<InventoryItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<InventoryItem>> create(Ref ref) {
    final argument = this.argument as String?;
    return productSearchHubRecentItems(ref, withoutItemId: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProductSearchHubRecentItemsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$productSearchHubRecentItemsHash() =>
    r'5b58f3316dc3f276e0b0453eb40875c09f50b084';

/// Recently selected manual products, newest first, without the food
/// [withoutItemId] that is being replaced (K70).
///
/// The hub and the focused search both watch it, so the focused search shows
/// the list the hub already loaded.

final class ProductSearchHubRecentItemsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<InventoryItem>>, String?> {
  ProductSearchHubRecentItemsFamily._()
    : super(
        retry: null,
        name: r'productSearchHubRecentItemsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Recently selected manual products, newest first, without the food
  /// [withoutItemId] that is being replaced (K70).
  ///
  /// The hub and the focused search both watch it, so the focused search shows
  /// the list the hub already loaded.

  ProductSearchHubRecentItemsProvider call({String? withoutItemId}) =>
      ProductSearchHubRecentItemsProvider._(
        argument: withoutItemId,
        from: this,
      );

  @override
  String toString() => r'productSearchHubRecentItemsProvider';
}
