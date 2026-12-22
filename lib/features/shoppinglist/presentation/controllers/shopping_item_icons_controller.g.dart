// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_item_icons_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the entries on the list that have no image their drawn icon (#967)
/// while the list page watches it, and stores it on the entry. Storing it is
/// no change of the user: it writes only that entry's icon and shows no
/// message. The name of a private entry never goes to the server, nor that of
/// an entry from a Vorrat item, which takes its item's icon.

@ProviderFor(ShoppingItemIconsController)
final shoppingItemIconsControllerProvider =
    ShoppingItemIconsControllerProvider._();

/// Gives the entries on the list that have no image their drawn icon (#967)
/// while the list page watches it, and stores it on the entry. Storing it is
/// no change of the user: it writes only that entry's icon and shows no
/// message. The name of a private entry never goes to the server, nor that of
/// an entry from a Vorrat item, which takes its item's icon.
final class ShoppingItemIconsControllerProvider
    extends $NotifierProvider<ShoppingItemIconsController, void> {
  /// Gives the entries on the list that have no image their drawn icon (#967)
  /// while the list page watches it, and stores it on the entry. Storing it is
  /// no change of the user: it writes only that entry's icon and shows no
  /// message. The name of a private entry never goes to the server, nor that of
  /// an entry from a Vorrat item, which takes its item's icon.
  ShoppingItemIconsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingItemIconsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingItemIconsControllerHash();

  @$internal
  @override
  ShoppingItemIconsController create() => ShoppingItemIconsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$shoppingItemIconsControllerHash() =>
    r'aeb2eef71119923fd311574db265fe71ab6d765e';

/// Gives the entries on the list that have no image their drawn icon (#967)
/// while the list page watches it, and stores it on the entry. Storing it is
/// no change of the user: it writes only that entry's icon and shows no
/// message. The name of a private entry never goes to the server, nor that of
/// an entry from a Vorrat item, which takes its item's icon.

abstract class _$ShoppingItemIconsController extends $Notifier<void> {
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
