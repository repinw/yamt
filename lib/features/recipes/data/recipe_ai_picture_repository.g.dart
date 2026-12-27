// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_ai_picture_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The AI picture repository of the active household.

@ProviderFor(recipeAiPictureRepository)
final recipeAiPictureRepositoryProvider = RecipeAiPictureRepositoryProvider._();

/// The AI picture repository of the active household.

final class RecipeAiPictureRepositoryProvider
    extends
        $FunctionalProvider<
          RecipeAiPictureRepository,
          RecipeAiPictureRepository,
          RecipeAiPictureRepository
        >
    with $Provider<RecipeAiPictureRepository> {
  /// The AI picture repository of the active household.
  RecipeAiPictureRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeAiPictureRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeAiPictureRepositoryHash();

  @$internal
  @override
  $ProviderElement<RecipeAiPictureRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeAiPictureRepository create(Ref ref) {
    return recipeAiPictureRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeAiPictureRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeAiPictureRepository>(value),
    );
  }
}

String _$recipeAiPictureRepositoryHash() =>
    r'02198f5117df8fe796158511ce0feb9ca3cdf753';
