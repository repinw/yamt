// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_version_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recipe version service.

@ProviderFor(recipeVersionService)
final recipeVersionServiceProvider = RecipeVersionServiceProvider._();

/// Recipe version service.

final class RecipeVersionServiceProvider
    extends
        $FunctionalProvider<
          RecipeVersionService,
          RecipeVersionService,
          RecipeVersionService
        >
    with $Provider<RecipeVersionService> {
  /// Recipe version service.
  RecipeVersionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeVersionServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeVersionServiceHash();

  @$internal
  @override
  $ProviderElement<RecipeVersionService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeVersionService create(Ref ref) {
    return recipeVersionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeVersionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeVersionService>(value),
    );
  }
}

String _$recipeVersionServiceHash() =>
    r'85896c72f1492d825165cfa9afa3525fe14b28fa';

/// The versions of the recipes removed in this app run.

@ProviderFor(removedRecipeVersions)
final removedRecipeVersionsProvider = RemovedRecipeVersionsProvider._();

/// The versions of the recipes removed in this app run.

final class RemovedRecipeVersionsProvider
    extends
        $FunctionalProvider<
          RemovedRecipeVersions,
          RemovedRecipeVersions,
          RemovedRecipeVersions
        >
    with $Provider<RemovedRecipeVersions> {
  /// The versions of the recipes removed in this app run.
  RemovedRecipeVersionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'removedRecipeVersionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$removedRecipeVersionsHash();

  @$internal
  @override
  $ProviderElement<RemovedRecipeVersions> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RemovedRecipeVersions create(Ref ref) {
    return removedRecipeVersions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemovedRecipeVersions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemovedRecipeVersions>(value),
    );
  }
}

String _$removedRecipeVersionsHash() =>
    r'e10021ad034f951b31f8978ea1dcccc7c5826ead';
