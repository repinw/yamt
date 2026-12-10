// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_items.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The one live list of the Vorrat items of the household. Every reader of
/// the list, in the Vorrat and in other features, reads this provider; one
/// retry is one `ref.invalidate(inventoryItemsProvider)`.
///
/// It watches the active household with its access recovery, starts the old
/// rows migration with the first list, and shows the stock that a finalized
/// eat left before the stream catches up. `InventoryItemsController` writes;
/// it lays what it wrote over the list with [publish].

@ProviderFor(InventoryItems)
final inventoryItemsProvider = InventoryItemsProvider._();

/// The one live list of the Vorrat items of the household. Every reader of
/// the list, in the Vorrat and in other features, reads this provider; one
/// retry is one `ref.invalidate(inventoryItemsProvider)`.
///
/// It watches the active household with its access recovery, starts the old
/// rows migration with the first list, and shows the stock that a finalized
/// eat left before the stream catches up. `InventoryItemsController` writes;
/// it lays what it wrote over the list with [publish].
final class InventoryItemsProvider
    extends $AsyncNotifierProvider<InventoryItems, List<InventoryItem>> {
  /// The one live list of the Vorrat items of the household. Every reader of
  /// the list, in the Vorrat and in other features, reads this provider; one
  /// retry is one `ref.invalidate(inventoryItemsProvider)`.
  ///
  /// It watches the active household with its access recovery, starts the old
  /// rows migration with the first list, and shows the stock that a finalized
  /// eat left before the stream catches up. `InventoryItemsController` writes;
  /// it lays what it wrote over the list with [publish].
  InventoryItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryItemsHash();

  @$internal
  @override
  InventoryItems create() => InventoryItems();
}

String _$inventoryItemsHash() => r'bd342aba3ceb628248b8d154d32621d238c455b4';

/// The one live list of the Vorrat items of the household. Every reader of
/// the list, in the Vorrat and in other features, reads this provider; one
/// retry is one `ref.invalidate(inventoryItemsProvider)`.
///
/// It watches the active household with its access recovery, starts the old
/// rows migration with the first list, and shows the stock that a finalized
/// eat left before the stream catches up. `InventoryItemsController` writes;
/// it lays what it wrote over the list with [publish].

abstract class _$InventoryItems extends $AsyncNotifier<List<InventoryItem>> {
  FutureOr<List<InventoryItem>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<InventoryItem>>, List<InventoryItem>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<InventoryItem>>, List<InventoryItem>>,
              AsyncValue<List<InventoryItem>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
