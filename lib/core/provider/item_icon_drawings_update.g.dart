// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_icon_drawings_update.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Brings new drawings of the icons from the server (#967): when an answer
/// names another state of them, once per app start when an item shows an icon
/// that no drawing on this device covers, and when "Icon ändern" opens while
/// this start does not know the newest state yet. Failures are silent for the
/// user.

@ProviderFor(ItemIconDrawingsUpdate)
final itemIconDrawingsUpdateProvider = ItemIconDrawingsUpdateProvider._();

/// Brings new drawings of the icons from the server (#967): when an answer
/// names another state of them, once per app start when an item shows an icon
/// that no drawing on this device covers, and when "Icon ändern" opens while
/// this start does not know the newest state yet. Failures are silent for the
/// user.
final class ItemIconDrawingsUpdateProvider
    extends $NotifierProvider<ItemIconDrawingsUpdate, void> {
  /// Brings new drawings of the icons from the server (#967): when an answer
  /// names another state of them, once per app start when an item shows an icon
  /// that no drawing on this device covers, and when "Icon ändern" opens while
  /// this start does not know the newest state yet. Failures are silent for the
  /// user.
  ItemIconDrawingsUpdateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'itemIconDrawingsUpdateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$itemIconDrawingsUpdateHash();

  @$internal
  @override
  ItemIconDrawingsUpdate create() => ItemIconDrawingsUpdate();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$itemIconDrawingsUpdateHash() =>
    r'904396c339e1cd6068c0348a68333e0a7bfd2b71';

/// Brings new drawings of the icons from the server (#967): when an answer
/// names another state of them, once per app start when an item shows an icon
/// that no drawing on this device covers, and when "Icon ändern" opens while
/// this start does not know the newest state yet. Failures are silent for the
/// user.

abstract class _$ItemIconDrawingsUpdate extends $Notifier<void> {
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
