// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_item_changes.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The item changes of `InventoryItemsController`. Each change runs on a
/// queue, so it starts from the list the one before wrote, and lays what it
/// wrote over [InventoryItems]. Meals, the cooking mode and receipts still
/// write items beside this queue.
///
/// It holds the queue, so its owner keeps it alive with a listener. It reads
/// its dependencies per change instead of watching them: a rebuild would
/// make a new notifier with an empty queue.

@ProviderFor(InventoryItemChanges)
final inventoryItemChangesProvider = InventoryItemChangesProvider._();

/// The item changes of `InventoryItemsController`. Each change runs on a
/// queue, so it starts from the list the one before wrote, and lays what it
/// wrote over [InventoryItems]. Meals, the cooking mode and receipts still
/// write items beside this queue.
///
/// It holds the queue, so its owner keeps it alive with a listener. It reads
/// its dependencies per change instead of watching them: a rebuild would
/// make a new notifier with an empty queue.
final class InventoryItemChangesProvider
    extends $NotifierProvider<InventoryItemChanges, void> {
  /// The item changes of `InventoryItemsController`. Each change runs on a
  /// queue, so it starts from the list the one before wrote, and lays what it
  /// wrote over [InventoryItems]. Meals, the cooking mode and receipts still
  /// write items beside this queue.
  ///
  /// It holds the queue, so its owner keeps it alive with a listener. It reads
  /// its dependencies per change instead of watching them: a rebuild would
  /// make a new notifier with an empty queue.
  InventoryItemChangesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryItemChangesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryItemChangesHash();

  @$internal
  @override
  InventoryItemChanges create() => InventoryItemChanges();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$inventoryItemChangesHash() =>
    r'88a158dc5c725348af65d17a2cb07baf41b36e9a';

/// The item changes of `InventoryItemsController`. Each change runs on a
/// queue, so it starts from the list the one before wrote, and lays what it
/// wrote over [InventoryItems]. Meals, the cooking mode and receipts still
/// write items beside this queue.
///
/// It holds the queue, so its owner keeps it alive with a listener. It reads
/// its dependencies per change instead of watching them: a rebuild would
/// make a new notifier with an empty queue.

abstract class _$InventoryItemChanges extends $Notifier<void> {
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
