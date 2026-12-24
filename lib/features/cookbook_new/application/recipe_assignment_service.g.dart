// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_assignment_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recipe assignment service.

@ProviderFor(recipeAssignmentService)
final recipeAssignmentServiceProvider = RecipeAssignmentServiceProvider._();

/// Recipe assignment service.

final class RecipeAssignmentServiceProvider
    extends
        $FunctionalProvider<
          RecipeAssignmentService,
          RecipeAssignmentService,
          RecipeAssignmentService
        >
    with $Provider<RecipeAssignmentService> {
  /// Recipe assignment service.
  RecipeAssignmentServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeAssignmentServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeAssignmentServiceHash();

  @$internal
  @override
  $ProviderElement<RecipeAssignmentService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeAssignmentService create(Ref ref) {
    return recipeAssignmentService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeAssignmentService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeAssignmentService>(value),
    );
  }
}

String _$recipeAssignmentServiceHash() =>
    r'80e6ee47d8ebe2c038a3f1aeff6f92442c08a6a6';

/// The recipe assignment runs of this app run, by version, recipe,
/// ingredient lines, and steps; a changed line or step is a new key.

@ProviderFor(recipeAssignmentRuns)
final recipeAssignmentRunsProvider = RecipeAssignmentRunsProvider._();

/// The recipe assignment runs of this app run, by version, recipe,
/// ingredient lines, and steps; a changed line or step is a new key.

final class RecipeAssignmentRunsProvider
    extends $FunctionalProvider<RecipeAiRuns, RecipeAiRuns, RecipeAiRuns>
    with $Provider<RecipeAiRuns> {
  /// The recipe assignment runs of this app run, by version, recipe,
  /// ingredient lines, and steps; a changed line or step is a new key.
  RecipeAssignmentRunsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeAssignmentRunsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeAssignmentRunsHash();

  @$internal
  @override
  $ProviderElement<RecipeAiRuns> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RecipeAiRuns create(Ref ref) {
    return recipeAssignmentRuns(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeAiRuns value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeAiRuns>(value),
    );
  }
}

String _$recipeAssignmentRunsHash() =>
    r'f3e7d52e3e9206c74546538789712bc2132ead9c';
