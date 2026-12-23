// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_shelf_cleanup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Temporary migration, added in 3.12.0: removed in 3.15.0. Deletes the shelf
/// choices the household stored, while the list page watches it. It waits
/// for the update status, since an app below the minimum version must not
/// change stored data. It never fails and shows nothing; a delete that did not
/// happen is tried again at a later opening of the list.

@ProviderFor(shoppingShelfCleanup)
final shoppingShelfCleanupProvider = ShoppingShelfCleanupProvider._();

/// Temporary migration, added in 3.12.0: removed in 3.15.0. Deletes the shelf
/// choices the household stored, while the list page watches it. It waits
/// for the update status, since an app below the minimum version must not
/// change stored data. It never fails and shows nothing; a delete that did not
/// happen is tried again at a later opening of the list.

final class ShoppingShelfCleanupProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Temporary migration, added in 3.12.0: removed in 3.15.0. Deletes the shelf
  /// choices the household stored, while the list page watches it. It waits
  /// for the update status, since an app below the minimum version must not
  /// change stored data. It never fails and shows nothing; a delete that did not
  /// happen is tried again at a later opening of the list.
  ShoppingShelfCleanupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shoppingShelfCleanupProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shoppingShelfCleanupHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return shoppingShelfCleanup(ref);
  }
}

String _$shoppingShelfCleanupHash() =>
    r'9c0bfed0c228e614795699149f398123f7eaf7b9';
