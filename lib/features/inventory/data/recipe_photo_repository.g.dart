// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_photo_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The recipe photo repository of the active household.

@ProviderFor(recipePhotoRepository)
final recipePhotoRepositoryProvider = RecipePhotoRepositoryProvider._();

/// The recipe photo repository of the active household.

final class RecipePhotoRepositoryProvider
    extends
        $FunctionalProvider<
          RecipePhotoRepository,
          RecipePhotoRepository,
          RecipePhotoRepository
        >
    with $Provider<RecipePhotoRepository> {
  /// The recipe photo repository of the active household.
  RecipePhotoRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipePhotoRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipePhotoRepositoryHash();

  @$internal
  @override
  $ProviderElement<RecipePhotoRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipePhotoRepository create(Ref ref) {
    return recipePhotoRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipePhotoRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipePhotoRepository>(value),
    );
  }
}

String _$recipePhotoRepositoryHash() =>
    r'ea426542a5bc11b0bb611c63fab1e86be111488c';
