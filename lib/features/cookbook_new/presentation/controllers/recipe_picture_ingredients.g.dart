// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_picture_ingredients.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The ingredients that the picture of the saved recipe [recipeId] shows
/// without an own photo, heaviest first ([heaviestRecipeLines]).

@ProviderFor(recipePictureIngredients)
final recipePictureIngredientsProvider = RecipePictureIngredientsFamily._();

/// The ingredients that the picture of the saved recipe [recipeId] shows
/// without an own photo, heaviest first ([heaviestRecipeLines]).

final class RecipePictureIngredientsProvider
    extends
        $FunctionalProvider<
          List<RecipePictureIngredient>,
          List<RecipePictureIngredient>,
          List<RecipePictureIngredient>
        >
    with $Provider<List<RecipePictureIngredient>> {
  /// The ingredients that the picture of the saved recipe [recipeId] shows
  /// without an own photo, heaviest first ([heaviestRecipeLines]).
  RecipePictureIngredientsProvider._({
    required RecipePictureIngredientsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipePictureIngredientsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipePictureIngredientsHash();

  @override
  String toString() {
    return r'recipePictureIngredientsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<RecipePictureIngredient>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<RecipePictureIngredient> create(Ref ref) {
    final argument = this.argument as String;
    return recipePictureIngredients(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<RecipePictureIngredient> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<RecipePictureIngredient>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipePictureIngredientsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipePictureIngredientsHash() =>
    r'cec895ef1517d7306af2af4b4f006bb45c794d76';

/// The ingredients that the picture of the saved recipe [recipeId] shows
/// without an own photo, heaviest first ([heaviestRecipeLines]).

final class RecipePictureIngredientsFamily extends $Family
    with $FunctionalFamilyOverride<List<RecipePictureIngredient>, String> {
  RecipePictureIngredientsFamily._()
    : super(
        retry: null,
        name: r'recipePictureIngredientsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The ingredients that the picture of the saved recipe [recipeId] shows
  /// without an own photo, heaviest first ([heaviestRecipeLines]).

  RecipePictureIngredientsProvider call(String recipeId) =>
      RecipePictureIngredientsProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipePictureIngredientsProvider';
}
