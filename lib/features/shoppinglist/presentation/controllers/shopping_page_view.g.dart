// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_page_view.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The entries of the view picked, with ticks that are not saved yet. Loads
/// and fails with the list.

@ProviderFor(shoppingViewEntries)
final shoppingViewEntriesProvider = ShoppingViewEntriesProvider._();

/// The entries of the view picked, with ticks that are not saved yet. Loads
/// and fails with the list.

final class ShoppingViewEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShoppingListItem>>,
          AsyncValue<List<ShoppingListItem>>,
          AsyncValue<List<ShoppingListItem>>
        >
    with $Provider<AsyncValue<List<ShoppingListItem>>> {
  /// The entries of the view picked, with ticks that are not saved yet. Loads
  /// and fails with the list.
  ShoppingViewEntriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingViewEntriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingViewEntriesHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ShoppingListItem>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ShoppingListItem>> create(Ref ref) {
    return shoppingViewEntries(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ShoppingListItem>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<ShoppingListItem>>>(
        value,
      ),
    );
  }
}

String _$shoppingViewEntriesHash() =>
    r'3d35fc35d35390d11caa1918f4382df724d867a2';

/// The open entries of the view in the order of adding, as the rows "Im
/// Laden" show them: one ticked a moment ago still stands among them.

@ProviderFor(shoppingViewRows)
final shoppingViewRowsProvider = ShoppingViewRowsProvider._();

/// The open entries of the view in the order of adding, as the rows "Im
/// Laden" show them: one ticked a moment ago still stands among them.

final class ShoppingViewRowsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShoppingListItem>>,
          AsyncValue<List<ShoppingListItem>>,
          AsyncValue<List<ShoppingListItem>>
        >
    with $Provider<AsyncValue<List<ShoppingListItem>>> {
  /// The open entries of the view in the order of adding, as the rows "Im
  /// Laden" show them: one ticked a moment ago still stands among them.
  ShoppingViewRowsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingViewRowsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingViewRowsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<ShoppingListItem>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<ShoppingListItem>> create(Ref ref) {
    return shoppingViewRows(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<ShoppingListItem>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<ShoppingListItem>>>(
        value,
      ),
    );
  }
}

String _$shoppingViewRowsHash() => r'14058ab5aedcf0eea18cfbebc2540da91a4a171c';

/// The recipe picked on the chips of the list page; null for all entries. A
/// recipe without a row left is picked no more, so that it does not come
/// back picked when an entry of it does.

@ProviderFor(ShoppingRecipePickController)
final shoppingRecipePickControllerProvider =
    ShoppingRecipePickControllerProvider._();

/// The recipe picked on the chips of the list page; null for all entries. A
/// recipe without a row left is picked no more, so that it does not come
/// back picked when an entry of it does.
final class ShoppingRecipePickControllerProvider
    extends $NotifierProvider<ShoppingRecipePickController, String?> {
  /// The recipe picked on the chips of the list page; null for all entries. A
  /// recipe without a row left is picked no more, so that it does not come
  /// back picked when an entry of it does.
  ShoppingRecipePickControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingRecipePickControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingRecipePickControllerHash();

  @$internal
  @override
  ShoppingRecipePickController create() => ShoppingRecipePickController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$shoppingRecipePickControllerHash() =>
    r'9b7dc2821fa83bc9eb571c1490f5ce66c809b23e';

/// The recipe picked on the chips of the list page; null for all entries. A
/// recipe without a row left is picked no more, so that it does not come
/// back picked when an entry of it does.

abstract class _$ShoppingRecipePickController extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The list page as the user sees it. Loads and fails with the list.

@ProviderFor(shoppingPageView)
final shoppingPageViewProvider = ShoppingPageViewProvider._();

/// The list page as the user sees it. Loads and fails with the list.

final class ShoppingPageViewProvider
    extends
        $FunctionalProvider<
          AsyncValue<ShoppingPageView>,
          AsyncValue<ShoppingPageView>,
          AsyncValue<ShoppingPageView>
        >
    with $Provider<AsyncValue<ShoppingPageView>> {
  /// The list page as the user sees it. Loads and fails with the list.
  ShoppingPageViewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingPageViewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingPageViewHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<ShoppingPageView>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<ShoppingPageView> create(Ref ref) {
    return shoppingPageView(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<ShoppingPageView> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<ShoppingPageView>>(value),
    );
  }
}

String _$shoppingPageViewHash() => r'7057ab627ec417b84ea909626988d67826644408';

/// What the tray offers for the typed [text], from the list an addition goes
/// to, the [suggestions] and the catalog in [languageCode].

@ProviderFor(shoppingTrayOffers)
final shoppingTrayOffersProvider = ShoppingTrayOffersFamily._();

/// What the tray offers for the typed [text], from the list an addition goes
/// to, the [suggestions] and the catalog in [languageCode].

final class ShoppingTrayOffersProvider
    extends
        $FunctionalProvider<
          ShoppingTypedOffers,
          ShoppingTypedOffers,
          ShoppingTypedOffers
        >
    with $Provider<ShoppingTypedOffers> {
  /// What the tray offers for the typed [text], from the list an addition goes
  /// to, the [suggestions] and the catalog in [languageCode].
  ShoppingTrayOffersProvider._({
    required ShoppingTrayOffersFamily super.from,
    required (String, {String languageCode, ShoppingSuggestionList suggestions})
    super.argument,
  }) : super(
         retry: null,
         name: r'shoppingTrayOffersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shoppingTrayOffersHash();

  @override
  String toString() {
    return r'shoppingTrayOffersProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<ShoppingTypedOffers> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ShoppingTypedOffers create(Ref ref) {
    final argument =
        this.argument
            as (
              String, {
              String languageCode,
              ShoppingSuggestionList suggestions,
            });
    return shoppingTrayOffers(
      ref,
      argument.$1,
      languageCode: argument.languageCode,
      suggestions: argument.suggestions,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShoppingTypedOffers value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShoppingTypedOffers>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ShoppingTrayOffersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shoppingTrayOffersHash() =>
    r'5d9ade9b74e43e54fd664de5a7c147471a1ea802';

/// What the tray offers for the typed [text], from the list an addition goes
/// to, the [suggestions] and the catalog in [languageCode].

final class ShoppingTrayOffersFamily extends $Family
    with
        $FunctionalFamilyOverride<
          ShoppingTypedOffers,
          (String, {String languageCode, ShoppingSuggestionList suggestions})
        > {
  ShoppingTrayOffersFamily._()
    : super(
        retry: null,
        name: r'shoppingTrayOffersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the tray offers for the typed [text], from the list an addition goes
  /// to, the [suggestions] and the catalog in [languageCode].

  ShoppingTrayOffersProvider call(
    String text, {
    required String languageCode,
    required ShoppingSuggestionList suggestions,
  }) => ShoppingTrayOffersProvider._(
    argument: (text, languageCode: languageCode, suggestions: suggestions),
    from: this,
  );

  @override
  String toString() => r'shoppingTrayOffersProvider';
}
