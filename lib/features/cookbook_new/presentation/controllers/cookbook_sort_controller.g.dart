// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cookbook_sort_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The order of the recipes in the Kochbuch, remembered on this phone.

@ProviderFor(CookbookSortController)
final cookbookSortControllerProvider = CookbookSortControllerProvider._();

/// The order of the recipes in the Kochbuch, remembered on this phone.
final class CookbookSortControllerProvider
    extends $NotifierProvider<CookbookSortController, CookbookSortOrder> {
  /// The order of the recipes in the Kochbuch, remembered on this phone.
  CookbookSortControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cookbookSortControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cookbookSortControllerHash();

  @$internal
  @override
  CookbookSortController create() => CookbookSortController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CookbookSortOrder value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CookbookSortOrder>(value),
    );
  }
}

String _$cookbookSortControllerHash() =>
    r'd659d04d62cd68e1db853d5692269536305e8795';

/// The order of the recipes in the Kochbuch, remembered on this phone.

abstract class _$CookbookSortController extends $Notifier<CookbookSortOrder> {
  CookbookSortOrder build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CookbookSortOrder, CookbookSortOrder>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CookbookSortOrder, CookbookSortOrder>,
              CookbookSortOrder,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
