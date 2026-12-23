// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_own_additions_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Counts the additions on this phone that brought an entry onto the list,
/// so that the list page can show it. What someone else adds, and a switch
/// of the view, do not count.

@ProviderFor(ShoppingOwnAdditionsController)
final shoppingOwnAdditionsControllerProvider =
    ShoppingOwnAdditionsControllerProvider._();

/// Counts the additions on this phone that brought an entry onto the list,
/// so that the list page can show it. What someone else adds, and a switch
/// of the view, do not count.
final class ShoppingOwnAdditionsControllerProvider
    extends $NotifierProvider<ShoppingOwnAdditionsController, int> {
  /// Counts the additions on this phone that brought an entry onto the list,
  /// so that the list page can show it. What someone else adds, and a switch
  /// of the view, do not count.
  ShoppingOwnAdditionsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingOwnAdditionsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingOwnAdditionsControllerHash();

  @$internal
  @override
  ShoppingOwnAdditionsController create() => ShoppingOwnAdditionsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$shoppingOwnAdditionsControllerHash() =>
    r'77bae7900aecd9b75d18426ce09b560500022129';

/// Counts the additions on this phone that brought an entry onto the list,
/// so that the list page can show it. What someone else adds, and a switch
/// of the view, do not count.

abstract class _$ShoppingOwnAdditionsController extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
