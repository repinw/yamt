// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_item_icons_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the Vorrat items without a picture their drawn icon (#967) while the
/// Vorrat page or the item writer watches it, and stores it on the item.
/// Storing it is no change of the user: no history event, no undo step, no
/// message. [mayAskInventoryItemIcon] says whose name goes to the server.

@ProviderFor(InventoryItemIconsController)
final inventoryItemIconsControllerProvider =
    InventoryItemIconsControllerProvider._();

/// Gives the Vorrat items without a picture their drawn icon (#967) while the
/// Vorrat page or the item writer watches it, and stores it on the item.
/// Storing it is no change of the user: no history event, no undo step, no
/// message. [mayAskInventoryItemIcon] says whose name goes to the server.
final class InventoryItemIconsControllerProvider
    extends $NotifierProvider<InventoryItemIconsController, void> {
  /// Gives the Vorrat items without a picture their drawn icon (#967) while the
  /// Vorrat page or the item writer watches it, and stores it on the item.
  /// Storing it is no change of the user: no history event, no undo step, no
  /// message. [mayAskInventoryItemIcon] says whose name goes to the server.
  InventoryItemIconsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryItemIconsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryItemIconsControllerHash();

  @$internal
  @override
  InventoryItemIconsController create() => InventoryItemIconsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$inventoryItemIconsControllerHash() =>
    r'4c55fa02480d0c183b140f0aff5ebdd18d128978';

/// Gives the Vorrat items without a picture their drawn icon (#967) while the
/// Vorrat page or the item writer watches it, and stores it on the item.
/// Storing it is no change of the user: no history event, no undo step, no
/// message. [mayAskInventoryItemIcon] says whose name goes to the server.

abstract class _$InventoryItemIconsController extends $Notifier<void> {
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
