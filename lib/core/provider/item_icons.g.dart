// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_icons.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The one place that knows the drawn icons of foods and asks the server for
/// them (#967).
///
/// Features report the icons their items store and hand in the items without a
/// picture. Names are collected and sent in the background, each once per app
/// run, at most fifty per request. A name answered "later" and one of a failed
/// request are not asked again before the next app start. The user sees
/// nothing of a failure, and no name is logged. While [allowAsking] says no,
/// no name is collected or sent.
///
/// It also holds the own choices of [useChoices], which show before every
/// other icon; a name with a choice is not asked.

@ProviderFor(ItemIcons)
final itemIconsProvider = ItemIconsProvider._();

/// The one place that knows the drawn icons of foods and asks the server for
/// them (#967).
///
/// Features report the icons their items store and hand in the items without a
/// picture. Names are collected and sent in the background, each once per app
/// run, at most fifty per request. A name answered "later" and one of a failed
/// request are not asked again before the next app start. The user sees
/// nothing of a failure, and no name is logged. While [allowAsking] says no,
/// no name is collected or sent.
///
/// It also holds the own choices of [useChoices], which show before every
/// other icon; a name with a choice is not asked.
final class ItemIconsProvider
    extends $NotifierProvider<ItemIcons, KnownItemIcons> {
  /// The one place that knows the drawn icons of foods and asks the server for
  /// them (#967).
  ///
  /// Features report the icons their items store and hand in the items without a
  /// picture. Names are collected and sent in the background, each once per app
  /// run, at most fifty per request. A name answered "later" and one of a failed
  /// request are not asked again before the next app start. The user sees
  /// nothing of a failure, and no name is logged. While [allowAsking] says no,
  /// no name is collected or sent.
  ///
  /// It also holds the own choices of [useChoices], which show before every
  /// other icon; a name with a choice is not asked.
  ItemIconsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'itemIconsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$itemIconsHash();

  @$internal
  @override
  ItemIcons create() => ItemIcons();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KnownItemIcons value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KnownItemIcons>(value),
    );
  }
}

String _$itemIconsHash() => r'e90cfa76d1448de493c1bbd8a6a9fdd6f73914e5';

/// The one place that knows the drawn icons of foods and asks the server for
/// them (#967).
///
/// Features report the icons their items store and hand in the items without a
/// picture. Names are collected and sent in the background, each once per app
/// run, at most fifty per request. A name answered "later" and one of a failed
/// request are not asked again before the next app start. The user sees
/// nothing of a failure, and no name is logged. While [allowAsking] says no,
/// no name is collected or sent.
///
/// It also holds the own choices of [useChoices], which show before every
/// other icon; a name with a choice is not asked.

abstract class _$ItemIcons extends $Notifier<KnownItemIcons> {
  KnownItemIcons build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<KnownItemIcons, KnownItemIcons>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<KnownItemIcons, KnownItemIcons>,
              KnownItemIcons,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
