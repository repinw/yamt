// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_versions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches the Fassungen of the recipe [recipeId], the oldest first.

@ProviderFor(recipeVersions)
final recipeVersionsProvider = RecipeVersionsFamily._();

/// Watches the Fassungen of the recipe [recipeId], the oldest first.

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
  /// Watches the Fassungen of the recipe [recipeId], the oldest first.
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

String _$recipeVersionsHash() => r'c54be848371e769ffae3cf3e838f3cf582768cc2';

/// Watches the Fassungen of the recipe [recipeId], the oldest first.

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

  /// Watches the Fassungen of the recipe [recipeId], the oldest first.

  RecipeVersionsProvider call(String recipeId) =>
      RecipeVersionsProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipeVersionsProvider';
}
