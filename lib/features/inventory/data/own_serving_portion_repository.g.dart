// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'own_serving_portion_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The own serving portion repository provider.

@ProviderFor(ownServingPortionRepository)
final ownServingPortionRepositoryProvider =
    OwnServingPortionRepositoryProvider._();

/// The own serving portion repository provider.

final class OwnServingPortionRepositoryProvider
    extends
        $FunctionalProvider<
          OwnServingPortionRepository,
          OwnServingPortionRepository,
          OwnServingPortionRepository
        >
    with $Provider<OwnServingPortionRepository> {
  /// The own serving portion repository provider.
  OwnServingPortionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ownServingPortionRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ownServingPortionRepositoryHash();

  @$internal
  @override
  $ProviderElement<OwnServingPortionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OwnServingPortionRepository create(Ref ref) {
    return ownServingPortionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OwnServingPortionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OwnServingPortionRepository>(value),
    );
  }
}

String _$ownServingPortionRepositoryHash() =>
    r'970fe2413f5a7bf1617cd5cd270d5f95bd68f0de';
