// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_shopping_suggestions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Adapts inventory facts to the shopping feature's public suggestion model.

@ProviderFor(inventoryShoppingSuggestions)
final inventoryShoppingSuggestionsProvider =
    InventoryShoppingSuggestionsProvider._();

/// Adapts inventory facts to the shopping feature's public suggestion model.

final class InventoryShoppingSuggestionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShoppingSuggestion>>,
          AsyncValue<List<ShoppingSuggestion>>,
          AsyncValue<List<ShoppingSuggestion>>
        >
    with $Provider<AsyncValue<List<ShoppingSuggestion>>> {
  /// Adapts inventory facts to the shopping feature's public suggestion model.
  InventoryShoppingSuggestionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryShoppingSuggestionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryShoppingSuggestionsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ShoppingSuggestion>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ShoppingSuggestion>> create(Ref ref) {
    return inventoryShoppingSuggestions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ShoppingSuggestion>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<ShoppingSuggestion>>>(value),
    );
  }
}

String _$inventoryShoppingSuggestionsHash() =>
    r'78717f85d26e975377428e172cdd889c68b7d57f';

/// The current image of each Vorrat item by its id, for the tiles of the
/// shopping list. Used-up items count. The last images stay while the stock
/// reloads or fails; the suggestions show that failure.

@ProviderFor(inventoryShoppingImages)
final inventoryShoppingImagesProvider = InventoryShoppingImagesProvider._();

/// The current image of each Vorrat item by its id, for the tiles of the
/// shopping list. Used-up items count. The last images stay while the stock
/// reloads or fails; the suggestions show that failure.

final class InventoryShoppingImagesProvider
    extends
        $FunctionalProvider<
          Map<String, String>,
          Map<String, String>,
          Map<String, String>
        >
    with $Provider<Map<String, String>> {
  /// The current image of each Vorrat item by its id, for the tiles of the
  /// shopping list. Used-up items count. The last images stay while the stock
  /// reloads or fails; the suggestions show that failure.
  InventoryShoppingImagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryShoppingImagesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryShoppingImagesHash();

  @$internal
  @override
  $ProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, String> create(Ref ref) {
    return inventoryShoppingImages(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }
}

String _$inventoryShoppingImagesHash() =>
    r'2dd737d41876350c2bde73cde3856a0049f045e1';

/// The stock suggestions with what the plans need in front
/// ([shoppingSuggestionsWithPlan]). It loads until both have loaded once, so
/// that nothing missing reads as nothing running out. A failure of the plans
/// fails the whole list, so one retry loads both again.

@ProviderFor(inventoryShoppingSuggestionsWithPlan)
final inventoryShoppingSuggestionsWithPlanProvider =
    InventoryShoppingSuggestionsWithPlanProvider._();

/// The stock suggestions with what the plans need in front
/// ([shoppingSuggestionsWithPlan]). It loads until both have loaded once, so
/// that nothing missing reads as nothing running out. A failure of the plans
/// fails the whole list, so one retry loads both again.

final class InventoryShoppingSuggestionsWithPlanProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShoppingSuggestion>>,
          AsyncValue<List<ShoppingSuggestion>>,
          AsyncValue<List<ShoppingSuggestion>>
        >
    with $Provider<AsyncValue<List<ShoppingSuggestion>>> {
  /// The stock suggestions with what the plans need in front
  /// ([shoppingSuggestionsWithPlan]). It loads until both have loaded once, so
  /// that nothing missing reads as nothing running out. A failure of the plans
  /// fails the whole list, so one retry loads both again.
  InventoryShoppingSuggestionsWithPlanProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryShoppingSuggestionsWithPlanProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$inventoryShoppingSuggestionsWithPlanHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ShoppingSuggestion>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ShoppingSuggestion>> create(Ref ref) {
    return inventoryShoppingSuggestionsWithPlan(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ShoppingSuggestion>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<ShoppingSuggestion>>>(value),
    );
  }
}

String _$inventoryShoppingSuggestionsWithPlanHash() =>
    r'701beb8e5185d98081ea1bd402be27c09a93b596';

/// What to buy for the open plans the Vorrat cannot cover, grouped by day
/// and meal, without the foods already on the shopping list.
// ponytail: plans of found foods are left out like in the demand; add them
// when the demand counts them. Short cooked meal plans need cooking, not
// shopping, so they stay out; recipe plans list their missing ingredients.

@ProviderFor(inventoryShoppingPlanNeedGroups)
final inventoryShoppingPlanNeedGroupsProvider =
    InventoryShoppingPlanNeedGroupsProvider._();

/// What to buy for the open plans the Vorrat cannot cover, grouped by day
/// and meal, without the foods already on the shopping list.
// ponytail: plans of found foods are left out like in the demand; add them
// when the demand counts them. Short cooked meal plans need cooking, not
// shopping, so they stay out; recipe plans list their missing ingredients.

final class InventoryShoppingPlanNeedGroupsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShoppingPlanNeedGroup>>,
          List<ShoppingPlanNeedGroup>,
          FutureOr<List<ShoppingPlanNeedGroup>>
        >
    with
        $FutureModifier<List<ShoppingPlanNeedGroup>>,
        $FutureProvider<List<ShoppingPlanNeedGroup>> {
  /// What to buy for the open plans the Vorrat cannot cover, grouped by day
  /// and meal, without the foods already on the shopping list.
  // ponytail: plans of found foods are left out like in the demand; add them
  // when the demand counts them. Short cooked meal plans need cooking, not
  // shopping, so they stay out; recipe plans list their missing ingredients.
  InventoryShoppingPlanNeedGroupsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryShoppingPlanNeedGroupsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryShoppingPlanNeedGroupsHash();

  @$internal
  @override
  $FutureProviderElement<List<ShoppingPlanNeedGroup>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ShoppingPlanNeedGroup>> create(Ref ref) {
    return inventoryShoppingPlanNeedGroups(ref);
  }
}

String _$inventoryShoppingPlanNeedGroupsHash() =>
    r'01c0de8aa51684e338f6a424ef3d1785f0a71111';
