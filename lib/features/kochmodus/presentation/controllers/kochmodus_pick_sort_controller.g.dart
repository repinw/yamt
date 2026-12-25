// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kochmodus_pick_sort_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether "Alles im Vorrat" of "Welches nimmst du?" stands A–Z instead of
/// "Neu dazu". Saved on the device, apart from the Vorrat page's sorting.

@ProviderFor(KochmodusPickSortController)
final kochmodusPickSortControllerProvider =
    KochmodusPickSortControllerProvider._();

/// Whether "Alles im Vorrat" of "Welches nimmst du?" stands A–Z instead of
/// "Neu dazu". Saved on the device, apart from the Vorrat page's sorting.
final class KochmodusPickSortControllerProvider
    extends $NotifierProvider<KochmodusPickSortController, bool> {
  /// Whether "Alles im Vorrat" of "Welches nimmst du?" stands A–Z instead of
  /// "Neu dazu". Saved on the device, apart from the Vorrat page's sorting.
  KochmodusPickSortControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kochmodusPickSortControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kochmodusPickSortControllerHash();

  @$internal
  @override
  KochmodusPickSortController create() => KochmodusPickSortController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$kochmodusPickSortControllerHash() =>
    r'663d3c8e283ba6c4fd8b9b0b336b695bf335757e';

/// Whether "Alles im Vorrat" of "Welches nimmst du?" stands A–Z instead of
/// "Neu dazu". Saved on the device, apart from the Vorrat page's sorting.

abstract class _$KochmodusPickSortController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
