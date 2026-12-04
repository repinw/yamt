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
    r'0fdadc2188e5db29d7ddb8be463f6d057d714f1f';

/// Recipe assignment runs.

@ProviderFor(recipeAssignmentRuns)
final recipeAssignmentRunsProvider = RecipeAssignmentRunsProvider._();

/// Recipe assignment runs.

final class RecipeAssignmentRunsProvider
    extends
        $FunctionalProvider<
          RecipeAssignmentRuns,
          RecipeAssignmentRuns,
          RecipeAssignmentRuns
        >
    with $Provider<RecipeAssignmentRuns> {
  /// Recipe assignment runs.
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
  $ProviderElement<RecipeAssignmentRuns> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeAssignmentRuns create(Ref ref) {
    return recipeAssignmentRuns(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeAssignmentRuns value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeAssignmentRuns>(value),
    );
  }
}

String _$recipeAssignmentRunsHash() =>
    r'32afe866fe2d3b0b2af7cccfefeee9c3000f3298';
