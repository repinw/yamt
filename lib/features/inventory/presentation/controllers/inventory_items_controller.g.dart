// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_items_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The screens' door to Vorrat item changes: it keeps [InventoryItemChanges]
/// alive, forwards to it, and keeps the undo state of a delete. The list
/// itself is [InventoryItems].

@ProviderFor(InventoryItemsController)
final inventoryItemsControllerProvider = InventoryItemsControllerProvider._();

/// The screens' door to Vorrat item changes: it keeps [InventoryItemChanges]
/// alive, forwards to it, and keeps the undo state of a delete. The list
/// itself is [InventoryItems].
final class InventoryItemsControllerProvider
    extends $NotifierProvider<InventoryItemsController, void> {
  /// The screens' door to Vorrat item changes: it keeps [InventoryItemChanges]
  /// alive, forwards to it, and keeps the undo state of a delete. The list
  /// itself is [InventoryItems].
  InventoryItemsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryItemsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryItemsControllerHash();

  @$internal
  @override
  InventoryItemsController create() => InventoryItemsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$inventoryItemsControllerHash() =>
    r'9eee249b8b66e8246be18009fc164580d2e0db47';

/// The screens' door to Vorrat item changes: it keeps [InventoryItemChanges]
/// alive, forwards to it, and keeps the undo state of a delete. The list
/// itself is [InventoryItems].

abstract class _$InventoryItemsController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
