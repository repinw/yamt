// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_estimate_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recipe estimate service.

@ProviderFor(recipeEstimateService)
final recipeEstimateServiceProvider = RecipeEstimateServiceProvider._();

/// Recipe estimate service.

final class RecipeEstimateServiceProvider
    extends
        $FunctionalProvider<
          RecipeEstimateService,
          RecipeEstimateService,
          RecipeEstimateService
        >
    with $Provider<RecipeEstimateService> {
  /// Recipe estimate service.
  RecipeEstimateServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeEstimateServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeEstimateServiceHash();

  @$internal
  @override
  $ProviderElement<RecipeEstimateService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeEstimateService create(Ref ref) {
    return recipeEstimateService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeEstimateService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeEstimateService>(value),
    );
  }
}

String _$recipeEstimateServiceHash() =>
    r'af2f326f4f9796acff8f1a24d8fdaed99991095d';

/// The recipe estimate runs of this app run, by version, recipe, portions,
/// and lines; a changed line or portion count is a new key.

@ProviderFor(recipeEstimateRuns)
final recipeEstimateRunsProvider = RecipeEstimateRunsProvider._();

/// The recipe estimate runs of this app run, by version, recipe, portions,
/// and lines; a changed line or portion count is a new key.

final class RecipeEstimateRunsProvider
    extends $FunctionalProvider<RecipeAiRuns, RecipeAiRuns, RecipeAiRuns>
    with $Provider<RecipeAiRuns> {
  /// The recipe estimate runs of this app run, by version, recipe, portions,
  /// and lines; a changed line or portion count is a new key.
  RecipeEstimateRunsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeEstimateRunsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeEstimateRunsHash();

  @$internal
  @override
  $ProviderElement<RecipeAiRuns> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RecipeAiRuns create(Ref ref) {
    return recipeEstimateRuns(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeAiRuns value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeAiRuns>(value),
    );
  }
}

String _$recipeEstimateRunsHash() =>
    r'02b47e8b769f86c2f2c939060d789667191e21f1';
