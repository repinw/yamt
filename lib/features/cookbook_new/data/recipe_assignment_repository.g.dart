// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_assignment_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recipe assignment template client.

@ProviderFor(recipeAssignmentTemplateClient)
final recipeAssignmentTemplateClientProvider =
    RecipeAssignmentTemplateClientProvider._();

/// Recipe assignment template client.

final class RecipeAssignmentTemplateClientProvider
    extends
        $FunctionalProvider<
          RecipeAssignmentTemplateClient,
          RecipeAssignmentTemplateClient,
          RecipeAssignmentTemplateClient
        >
    with $Provider<RecipeAssignmentTemplateClient> {
  /// Recipe assignment template client.
  RecipeAssignmentTemplateClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeAssignmentTemplateClientProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeAssignmentTemplateClientHash();

  @$internal
  @override
  $ProviderElement<RecipeAssignmentTemplateClient> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeAssignmentTemplateClient create(Ref ref) {
    return recipeAssignmentTemplateClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeAssignmentTemplateClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeAssignmentTemplateClient>(
        value,
      ),
    );
  }
}

String _$recipeAssignmentTemplateClientHash() =>
    r'a986f88020456e2185f64892ab9bb74dc64607b5';

/// Recipe assignment repository.

@ProviderFor(recipeAssignmentRepository)
final recipeAssignmentRepositoryProvider =
    RecipeAssignmentRepositoryProvider._();

/// Recipe assignment repository.

final class RecipeAssignmentRepositoryProvider
    extends
        $FunctionalProvider<
          RecipeAssignmentRepository,
          RecipeAssignmentRepository,
          RecipeAssignmentRepository
        >
    with $Provider<RecipeAssignmentRepository> {
  /// Recipe assignment repository.
  RecipeAssignmentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeAssignmentRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeAssignmentRepositoryHash();

  @$internal
  @override
  $ProviderElement<RecipeAssignmentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecipeAssignmentRepository create(Ref ref) {
    return recipeAssignmentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeAssignmentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeAssignmentRepository>(value),
    );
  }
}

String _$recipeAssignmentRepositoryHash() =>
    r'29b44199ebdc2994a070d60f855b9e628088f17f';
