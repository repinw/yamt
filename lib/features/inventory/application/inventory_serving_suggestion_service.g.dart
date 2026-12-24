// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_serving_suggestion_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The inventory serving suggestion service provider.

@ProviderFor(inventoryServingSuggestionService)
final inventoryServingSuggestionServiceProvider =
    InventoryServingSuggestionServiceProvider._();

/// The inventory serving suggestion service provider.

final class InventoryServingSuggestionServiceProvider
    extends
        $FunctionalProvider<
          InventoryServingSuggestionService,
          InventoryServingSuggestionService,
          InventoryServingSuggestionService
        >
    with $Provider<InventoryServingSuggestionService> {
  /// The inventory serving suggestion service provider.
  InventoryServingSuggestionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryServingSuggestionServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$inventoryServingSuggestionServiceHash();

  @$internal
  @override
  $ProviderElement<InventoryServingSuggestionService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InventoryServingSuggestionService create(Ref ref) {
    return inventoryServingSuggestionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InventoryServingSuggestionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InventoryServingSuggestionService>(
        value,
      ),
    );
  }
}

String _$inventoryServingSuggestionServiceHash() =>
    r'5276f69f1d2f39a0c93c62aa13903dccb0fd66e9';

/// What is known of [item] for its eat page. The page's opener reads it
/// before the page shows, so the page starts right from its first frame and
/// does not change afterwards (K122). A failed read counts as nothing known.

@ProviderFor(itemServingSuggestions)
final itemServingSuggestionsProvider = ItemServingSuggestionsFamily._();

/// What is known of [item] for its eat page. The page's opener reads it
/// before the page shows, so the page starts right from its first frame and
/// does not change afterwards (K122). A failed read counts as nothing known.

final class ItemServingSuggestionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<GlobalFoodServingSuggestionSet>,
          GlobalFoodServingSuggestionSet,
          FutureOr<GlobalFoodServingSuggestionSet>
        >
    with
        $FutureModifier<GlobalFoodServingSuggestionSet>,
        $FutureProvider<GlobalFoodServingSuggestionSet> {
  /// What is known of [item] for its eat page. The page's opener reads it
  /// before the page shows, so the page starts right from its first frame and
  /// does not change afterwards (K122). A failed read counts as nothing known.
  ItemServingSuggestionsProvider._({
    required ItemServingSuggestionsFamily super.from,
    required InventoryItem super.argument,
  }) : super(
         retry: null,
         name: r'itemServingSuggestionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$itemServingSuggestionsHash();

  @override
  String toString() {
    return r'itemServingSuggestionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GlobalFoodServingSuggestionSet> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GlobalFoodServingSuggestionSet> create(Ref ref) {
    final argument = this.argument as InventoryItem;
    return itemServingSuggestions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ItemServingSuggestionsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$itemServingSuggestionsHash() =>
    r'828f2df365915ccdd3fada052c8cae9bc9d7bb70';

/// What is known of [item] for its eat page. The page's opener reads it
/// before the page shows, so the page starts right from its first frame and
/// does not change afterwards (K122). A failed read counts as nothing known.

final class ItemServingSuggestionsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<GlobalFoodServingSuggestionSet>,
          InventoryItem
        > {
  ItemServingSuggestionsFamily._()
    : super(
        retry: null,
        name: r'itemServingSuggestionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What is known of [item] for its eat page. The page's opener reads it
  /// before the page shows, so the page starts right from its first frame and
  /// does not change afterwards (K122). A failed read counts as nothing known.

  ItemServingSuggestionsProvider call(InventoryItem item) =>
      ItemServingSuggestionsProvider._(argument: item, from: this);

  @override
  String toString() => r'itemServingSuggestionsProvider';
}
