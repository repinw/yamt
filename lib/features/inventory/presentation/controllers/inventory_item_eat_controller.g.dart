// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_item_eat_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Eats Vorrat items for the eat flows: eats, logs a combined entry, asks
/// about a low stock, and undoes an eat or a plan.

@ProviderFor(InventoryItemEatController)
final inventoryItemEatControllerProvider =
    InventoryItemEatControllerProvider._();

/// Eats Vorrat items for the eat flows: eats, logs a combined entry, asks
/// about a low stock, and undoes an eat or a plan.
final class InventoryItemEatControllerProvider
    extends $AsyncNotifierProvider<InventoryItemEatController, void> {
  /// Eats Vorrat items for the eat flows: eats, logs a combined entry, asks
  /// about a low stock, and undoes an eat or a plan.
  InventoryItemEatControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryItemEatControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryItemEatControllerHash();

  @$internal
  @override
  InventoryItemEatController create() => InventoryItemEatController();
}

String _$inventoryItemEatControllerHash() =>
    r'c40645abeb3af43a1e5e338f450c7389ccf5fa25';

/// Eats Vorrat items for the eat flows: eats, logs a combined entry, asks
/// about a low stock, and undoes an eat or a plan.

abstract class _$InventoryItemEatController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
