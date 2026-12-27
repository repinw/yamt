// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the chosen Fassung and portions of the recipe [recipeId], cooks a
/// Vorlage, and plans it; a recipe is planned by `RecipePlanController`.

@ProviderFor(RecipeController)
final recipeControllerProvider = RecipeControllerFamily._();

/// Holds the chosen Fassung and portions of the recipe [recipeId], cooks a
/// Vorlage, and plans it; a recipe is planned by `RecipePlanController`.
final class RecipeControllerProvider
    extends $NotifierProvider<RecipeController, RecipeDraft> {
  /// Holds the chosen Fassung and portions of the recipe [recipeId], cooks a
  /// Vorlage, and plans it; a recipe is planned by `RecipePlanController`.
  RecipeControllerProvider._({
    required RecipeControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeControllerHash();

  @override
  String toString() {
    return r'recipeControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RecipeController create() => RecipeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeDraft value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeDraft>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeControllerHash() => r'abc7b86de33e6ac51728e6b4b00388da87789154';

/// Holds the chosen Fassung and portions of the recipe [recipeId], cooks a
/// Vorlage, and plans it; a recipe is planned by `RecipePlanController`.

final class RecipeControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          RecipeController,
          RecipeDraft,
          RecipeDraft,
          RecipeDraft,
          String
        > {
  RecipeControllerFamily._()
    : super(
        retry: null,
        name: r'recipeControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Holds the chosen Fassung and portions of the recipe [recipeId], cooks a
  /// Vorlage, and plans it; a recipe is planned by `RecipePlanController`.

  RecipeControllerProvider call(String recipeId) =>
      RecipeControllerProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipeControllerProvider';
}

/// Holds the chosen Fassung and portions of the recipe [recipeId], cooks a
/// Vorlage, and plans it; a recipe is planned by `RecipePlanController`.

abstract class _$RecipeController extends $Notifier<RecipeDraft> {
  late final _$args = ref.$arg as String;
  String get recipeId => _$args;

  RecipeDraft build(String recipeId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RecipeDraft, RecipeDraft>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RecipeDraft, RecipeDraft>,
              RecipeDraft,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// The shown recipe [recipeId] ([shownRecipeProvider]) with its ingredients
/// for the chosen portions and their Vorrat items, or `null` when the recipe is
/// gone; see [buildRecipeView]. Until the cook runs are known, it is the stored
/// recipe.

@ProviderFor(recipeView)
final recipeViewProvider = RecipeViewFamily._();

/// The shown recipe [recipeId] ([shownRecipeProvider]) with its ingredients
/// for the chosen portions and their Vorrat items, or `null` when the recipe is
/// gone; see [buildRecipeView]. Until the cook runs are known, it is the stored
/// recipe.

final class RecipeViewProvider
    extends
        $FunctionalProvider<
          AsyncValue<RecipeView?>,
          AsyncValue<RecipeView?>,
          AsyncValue<RecipeView?>
        >
    with $Provider<AsyncValue<RecipeView?>> {
  /// The shown recipe [recipeId] ([shownRecipeProvider]) with its ingredients
  /// for the chosen portions and their Vorrat items, or `null` when the recipe is
  /// gone; see [buildRecipeView]. Until the cook runs are known, it is the stored
  /// recipe.
  RecipeViewProvider._({
    required RecipeViewFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'recipeViewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeViewHash();

  @override
  String toString() {
    return r'recipeViewProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<RecipeView?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<RecipeView?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return recipeView(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<RecipeView?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<RecipeView?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeViewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeViewHash() => r'acee53c123b736e4570abc6f9649b6227d5cf0e0';

/// The shown recipe [recipeId] ([shownRecipeProvider]) with its ingredients
/// for the chosen portions and their Vorrat items, or `null` when the recipe is
/// gone; see [buildRecipeView]. Until the cook runs are known, it is the stored
/// recipe.

final class RecipeViewFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<RecipeView?>, (String, String)> {
  RecipeViewFamily._()
    : super(
        retry: null,
        name: r'recipeViewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The shown recipe [recipeId] ([shownRecipeProvider]) with its ingredients
  /// for the chosen portions and their Vorrat items, or `null` when the recipe is
  /// gone; see [buildRecipeView]. Until the cook runs are known, it is the stored
  /// recipe.

  RecipeViewProvider call(String recipeId, String localeCode) =>
      RecipeViewProvider._(argument: (recipeId, localeCode), from: this);

  @override
  String toString() => r'recipeViewProvider';
}
