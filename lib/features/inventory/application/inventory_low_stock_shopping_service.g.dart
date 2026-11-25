// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_low_stock_shopping_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The question after an eat from the Vorrat that leaves the food running
/// low: should it go on the shopping list?

@ProviderFor(inventoryLowStockShoppingService)
final inventoryLowStockShoppingServiceProvider =
    InventoryLowStockShoppingServiceProvider._();

/// The question after an eat from the Vorrat that leaves the food running
/// low: should it go on the shopping list?

final class InventoryLowStockShoppingServiceProvider
    extends
        $FunctionalProvider<
          InventoryLowStockShoppingService,
          InventoryLowStockShoppingService,
          InventoryLowStockShoppingService
        >
    with $Provider<InventoryLowStockShoppingService> {
  /// The question after an eat from the Vorrat that leaves the food running
  /// low: should it go on the shopping list?
  InventoryLowStockShoppingServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryLowStockShoppingServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryLowStockShoppingServiceHash();

  @$internal
  @override
  $ProviderElement<InventoryLowStockShoppingService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InventoryLowStockShoppingService create(Ref ref) {
    return inventoryLowStockShoppingService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InventoryLowStockShoppingService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InventoryLowStockShoppingService>(
        value,
      ),
    );
  }
}

String _$inventoryLowStockShoppingServiceHash() =>
    r'2d8252bab512bb2a1514ef6ab8f4dbc400366dd9';
