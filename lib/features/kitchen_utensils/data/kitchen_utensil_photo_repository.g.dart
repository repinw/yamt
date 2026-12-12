// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_utensil_photo_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Utensil photo repository of the active household.

@ProviderFor(kitchenUtensilPhotoRepository)
final kitchenUtensilPhotoRepositoryProvider =
    KitchenUtensilPhotoRepositoryProvider._();

/// Utensil photo repository of the active household.

final class KitchenUtensilPhotoRepositoryProvider
    extends
        $FunctionalProvider<
          KitchenUtensilPhotoRepository,
          KitchenUtensilPhotoRepository,
          KitchenUtensilPhotoRepository
        >
    with $Provider<KitchenUtensilPhotoRepository> {
  /// Utensil photo repository of the active household.
  KitchenUtensilPhotoRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenUtensilPhotoRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenUtensilPhotoRepositoryHash();

  @$internal
  @override
  $ProviderElement<KitchenUtensilPhotoRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  KitchenUtensilPhotoRepository create(Ref ref) {
    return kitchenUtensilPhotoRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KitchenUtensilPhotoRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KitchenUtensilPhotoRepository>(
        value,
      ),
    );
  }
}

String _$kitchenUtensilPhotoRepositoryHash() =>
    r'bb63ef155bdc24033463a5c415529d56efb96309';
