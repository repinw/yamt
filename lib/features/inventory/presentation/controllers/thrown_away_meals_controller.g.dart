// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'thrown_away_meals_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Ids of the Vorrat meals that this device throws away whole. Their pages
/// close without reporting them as gone, because the throw-away says what
/// happened. The delete commits in the background, so a page usually hears of
/// it only after the save has returned. A mark ends once a page has closed on
/// it: should the meal come back, for example because the server rejected the
/// delete, a later removal by someone else is reported.

@ProviderFor(ThrownAwayMealsController)
final thrownAwayMealsControllerProvider = ThrownAwayMealsControllerProvider._();

/// Ids of the Vorrat meals that this device throws away whole. Their pages
/// close without reporting them as gone, because the throw-away says what
/// happened. The delete commits in the background, so a page usually hears of
/// it only after the save has returned. A mark ends once a page has closed on
/// it: should the meal come back, for example because the server rejected the
/// delete, a later removal by someone else is reported.
final class ThrownAwayMealsControllerProvider
    extends $NotifierProvider<ThrownAwayMealsController, Set<String>> {
  /// Ids of the Vorrat meals that this device throws away whole. Their pages
  /// close without reporting them as gone, because the throw-away says what
  /// happened. The delete commits in the background, so a page usually hears of
  /// it only after the save has returned. A mark ends once a page has closed on
  /// it: should the meal come back, for example because the server rejected the
  /// delete, a later removal by someone else is reported.
  ThrownAwayMealsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'thrownAwayMealsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$thrownAwayMealsControllerHash();

  @$internal
  @override
  ThrownAwayMealsController create() => ThrownAwayMealsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$thrownAwayMealsControllerHash() =>
    r'da5b7caa7d489e39b99dbac4c894222760d9ff2f';

/// Ids of the Vorrat meals that this device throws away whole. Their pages
/// close without reporting them as gone, because the throw-away says what
/// happened. The delete commits in the background, so a page usually hears of
/// it only after the save has returned. A mark ends once a page has closed on
/// it: should the meal come back, for example because the server rejected the
/// delete, a later removal by someone else is reported.

abstract class _$ThrownAwayMealsController extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
