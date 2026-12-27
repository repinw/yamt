// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cookbook_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the Kochbuch overview and rebuilds it when cook runs, templates, or
/// meals change.

@ProviderFor(CookbookController)
final cookbookControllerProvider = CookbookControllerProvider._();

/// Holds the Kochbuch overview and rebuilds it when cook runs, templates, or
/// meals change.
final class CookbookControllerProvider
    extends $AsyncNotifierProvider<CookbookController, CookbookOverview> {
  /// Holds the Kochbuch overview and rebuilds it when cook runs, templates, or
  /// meals change.
  CookbookControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cookbookControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cookbookControllerHash();

  @$internal
  @override
  CookbookController create() => CookbookController();
}

String _$cookbookControllerHash() =>
    r'e85074a1bfbbd8e82d60f1980ebb69a49c258428';

/// Holds the Kochbuch overview and rebuilds it when cook runs, templates, or
/// meals change.

abstract class _$CookbookController extends $AsyncNotifier<CookbookOverview> {
  FutureOr<CookbookOverview> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<CookbookOverview>, CookbookOverview>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<CookbookOverview>, CookbookOverview>,
              AsyncValue<CookbookOverview>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
