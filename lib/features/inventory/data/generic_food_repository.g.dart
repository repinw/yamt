// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generic_food_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the plain-food lookup.

@ProviderFor(genericFoodRepository)
final genericFoodRepositoryProvider = GenericFoodRepositoryProvider._();

/// Provides the plain-food lookup.

final class GenericFoodRepositoryProvider
    extends
        $FunctionalProvider<
          GenericFoodRepository,
          GenericFoodRepository,
          GenericFoodRepository
        >
    with $Provider<GenericFoodRepository> {
  /// Provides the plain-food lookup.
  GenericFoodRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'genericFoodRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$genericFoodRepositoryHash();

  @$internal
  @override
  $ProviderElement<GenericFoodRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GenericFoodRepository create(Ref ref) {
    return genericFoodRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GenericFoodRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GenericFoodRepository>(value),
    );
  }
}

String _$genericFoodRepositoryHash() =>
    r'b10038ac69c9b605347339a7e1a917095f40022f';
