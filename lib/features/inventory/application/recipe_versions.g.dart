// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_versions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Fassungen of the recipe [recipeId], the oldest first, as
/// [allRecipeVersionsProvider] holds them. A retry reloads that provider.

@ProviderFor(recipeVersions)
final recipeVersionsProvider = RecipeVersionsFamily._();

/// The Fassungen of the recipe [recipeId], the oldest first, as
/// [allRecipeVersionsProvider] holds them. A retry reloads that provider.

final class RecipeVersionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecipeVersion>>,
          List<RecipeVersion>,
          Stream<List<RecipeVersion>>
        >
    with
        $FutureModifier<List<RecipeVersion>>,
        $StreamProvider<List<RecipeVersion>> {
  /// The Fassungen of the recipe [recipeId], the oldest first, as
  /// [allRecipeVersionsProvider] holds them. A retry reloads that provider.
  RecipeVersionsProvider._({
    required RecipeVersionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeVersionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeVersionsHash();

  @override
  String toString() {
    return r'recipeVersionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<RecipeVersion>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecipeVersion>> create(Ref ref) {
    final argument = this.argument as String;
    return recipeVersions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeVersionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeVersionsHash() => r'56e7303cd74cb5a117f2d018a5139788569d541a';

/// The Fassungen of the recipe [recipeId], the oldest first, as
/// [allRecipeVersionsProvider] holds them. A retry reloads that provider.

final class RecipeVersionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<RecipeVersion>>, String> {
  RecipeVersionsFamily._()
    : super(
        retry: null,
        name: r'recipeVersionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The Fassungen of the recipe [recipeId], the oldest first, as
  /// [allRecipeVersionsProvider] holds them. A retry reloads that provider.

  RecipeVersionsProvider call(String recipeId) =>
      RecipeVersionsProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipeVersionsProvider';
}

/// Watches the Fassungen of all recipes, the one listener on their documents.

@ProviderFor(allRecipeVersions)
final allRecipeVersionsProvider = AllRecipeVersionsProvider._();

/// Watches the Fassungen of all recipes, the one listener on their documents.

final class AllRecipeVersionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecipeVersion>>,
          List<RecipeVersion>,
          Stream<List<RecipeVersion>>
        >
    with
        $FutureModifier<List<RecipeVersion>>,
        $StreamProvider<List<RecipeVersion>> {
  /// Watches the Fassungen of all recipes, the one listener on their documents.
  AllRecipeVersionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allRecipeVersionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allRecipeVersionsHash();

  @$internal
  @override
  $StreamProviderElement<List<RecipeVersion>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecipeVersion>> create(Ref ref) {
    return allRecipeVersions(ref);
  }
}

String _$allRecipeVersionsHash() => r'710b3c517aa5293ec0aa57de31d85df8ab9fc320';
