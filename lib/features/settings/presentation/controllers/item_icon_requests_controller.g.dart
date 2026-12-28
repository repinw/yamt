// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_icon_requests_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the names of items without a picture may go to the icon server, as
/// the account holds it; null while that is not known or cannot be read.
///
/// The settings row and the app root, which lets names be sent only while
/// this is true, both read this state.

@ProviderFor(ItemIconRequestsController)
final itemIconRequestsControllerProvider =
    ItemIconRequestsControllerProvider._();

/// Whether the names of items without a picture may go to the icon server, as
/// the account holds it; null while that is not known or cannot be read.
///
/// The settings row and the app root, which lets names be sent only while
/// this is true, both read this state.
final class ItemIconRequestsControllerProvider
    extends $NotifierProvider<ItemIconRequestsController, bool?> {
  /// Whether the names of items without a picture may go to the icon server, as
  /// the account holds it; null while that is not known or cannot be read.
  ///
  /// The settings row and the app root, which lets names be sent only while
  /// this is true, both read this state.
  ItemIconRequestsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'itemIconRequestsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$itemIconRequestsControllerHash();

  @$internal
  @override
  ItemIconRequestsController create() => ItemIconRequestsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool?>(value),
    );
  }
}

String _$itemIconRequestsControllerHash() =>
    r'e6deb59b21e0610541d0c16a05963f9ddf976eba';

/// Whether the names of items without a picture may go to the icon server, as
/// the account holds it; null while that is not known or cannot be read.
///
/// The settings row and the app root, which lets names be sent only while
/// this is true, both read this state.

abstract class _$ItemIconRequestsController extends $Notifier<bool?> {
  bool? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool?, bool?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool?, bool?>,
              bool?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
