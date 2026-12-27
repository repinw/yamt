// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cookbook_row_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The row of cards the Kochbuch shows, remembered on this phone.

@ProviderFor(CookbookRowController)
final cookbookRowControllerProvider = CookbookRowControllerProvider._();

/// The row of cards the Kochbuch shows, remembered on this phone.
final class CookbookRowControllerProvider
    extends $NotifierProvider<CookbookRowController, CookbookRow> {
  /// The row of cards the Kochbuch shows, remembered on this phone.
  CookbookRowControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cookbookRowControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cookbookRowControllerHash();

  @$internal
  @override
  CookbookRowController create() => CookbookRowController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CookbookRow value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CookbookRow>(value),
    );
  }
}

String _$cookbookRowControllerHash() =>
    r'9e76b5c50f9c063a6d68ce6fca65558f4e48682e';

/// The row of cards the Kochbuch shows, remembered on this phone.

abstract class _$CookbookRowController extends $Notifier<CookbookRow> {
  CookbookRow build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CookbookRow, CookbookRow>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CookbookRow, CookbookRow>,
              CookbookRow,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
