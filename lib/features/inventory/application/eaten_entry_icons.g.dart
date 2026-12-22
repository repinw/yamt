// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'eaten_entry_icons.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The diary entries eaten from the Vorrat that have no drawn icon yet, such
/// as of a food that went straight from the search into the diary: the food
/// name by entry id (#967).

@ProviderFor(EatenEntryIcons)
final eatenEntryIconsProvider = EatenEntryIconsProvider._();

/// The diary entries eaten from the Vorrat that have no drawn icon yet, such
/// as of a food that went straight from the search into the diary: the food
/// name by entry id (#967).
final class EatenEntryIconsProvider
    extends $NotifierProvider<EatenEntryIcons, Map<String, String>> {
  /// The diary entries eaten from the Vorrat that have no drawn icon yet, such
  /// as of a food that went straight from the search into the diary: the food
  /// name by entry id (#967).
  EatenEntryIconsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eatenEntryIconsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eatenEntryIconsHash();

  @$internal
  @override
  EatenEntryIcons create() => EatenEntryIcons();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }
}

String _$eatenEntryIconsHash() => r'a203159e533287b2a5cbc40424245e9183891499';

/// The diary entries eaten from the Vorrat that have no drawn icon yet, such
/// as of a food that went straight from the search into the diary: the food
/// name by entry id (#967).

abstract class _$EatenEntryIcons extends $Notifier<Map<String, String>> {
  Map<String, String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<String, String>, Map<String, String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, String>, Map<String, String>>,
              Map<String, String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Stores the icon of each of [EatenEntryIcons] once it is known. It asks
/// for no name: the Vorrat item asks.

@ProviderFor(eatenEntryIconSweep)
final eatenEntryIconSweepProvider = EatenEntryIconSweepProvider._();

/// Stores the icon of each of [EatenEntryIcons] once it is known. It asks
/// for no name: the Vorrat item asks.

final class EatenEntryIconSweepProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Stores the icon of each of [EatenEntryIcons] once it is known. It asks
  /// for no name: the Vorrat item asks.
  EatenEntryIconSweepProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eatenEntryIconSweepProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eatenEntryIconSweepHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return eatenEntryIconSweep(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$eatenEntryIconSweepHash() =>
    r'd30cf50b606b0c1aeade0f678fd00e978d57be77';
