// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_last_cook_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Records the last cooking of a recipe.

@ProviderFor(recipeLastCookService)
final recipeLastCookServiceProvider = RecipeLastCookServiceProvider._();

/// Records the last cooking of a recipe.

final class RecipeLastCookServiceProvider
    extends
        $FunctionalProvider<
          RecipeLastCookService,
          RecipeLastCookService,
          RecipeLastCookService
        >
    with $Provider<RecipeLastCookService> {
  /// Records the last cooking of a recipe.
  RecipeLastCookServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeLastCookServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeLastCookServiceHash();

  @$internal
  @override
  $ProviderElement<RecipeLastCookService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeLastCookService create(Ref ref) {
    return recipeLastCookService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeLastCookService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeLastCookService>(value),
    );
  }
}

String _$recipeLastCookServiceHash() =>
    r'c1a16ac42363be4ee62a21caa2fe94535220c09a';
