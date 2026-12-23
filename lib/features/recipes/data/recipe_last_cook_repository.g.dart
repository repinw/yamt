// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_last_cook_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The last cooking repository of the active household.

@ProviderFor(recipeLastCookRepository)
final recipeLastCookRepositoryProvider = RecipeLastCookRepositoryProvider._();

/// The last cooking repository of the active household.

final class RecipeLastCookRepositoryProvider
    extends
        $FunctionalProvider<
          RecipeLastCookRepository,
          RecipeLastCookRepository,
          RecipeLastCookRepository
        >
    with $Provider<RecipeLastCookRepository> {
  /// The last cooking repository of the active household.
  RecipeLastCookRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeLastCookRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeLastCookRepositoryHash();

  @$internal
  @override
  $ProviderElement<RecipeLastCookRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeLastCookRepository create(Ref ref) {
    return recipeLastCookRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeLastCookRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeLastCookRepository>(value),
    );
  }
}

String _$recipeLastCookRepositoryHash() =>
    r'e23c70badd561203b2ce584ccbb45f8c650164ef';
