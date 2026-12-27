// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cookbook_sorted_recipes.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The recipes of the Kochbuch in the order it shows them, the one place that
/// order comes from; `null` while the recipes or their last cookings load.
/// Without readable last cookings every recipe counts as never cooked.

@ProviderFor(cookbookSortedRecipes)
final cookbookSortedRecipesProvider = CookbookSortedRecipesProvider._();

/// The recipes of the Kochbuch in the order it shows them, the one place that
/// order comes from; `null` while the recipes or their last cookings load.
/// Without readable last cookings every recipe counts as never cooked.

final class CookbookSortedRecipesProvider
    extends
        $FunctionalProvider<
          List<CookbookRecipe>?,
          List<CookbookRecipe>?,
          List<CookbookRecipe>?
        >
    with $Provider<List<CookbookRecipe>?> {
  /// The recipes of the Kochbuch in the order it shows them, the one place that
  /// order comes from; `null` while the recipes or their last cookings load.
  /// Without readable last cookings every recipe counts as never cooked.
  CookbookSortedRecipesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cookbookSortedRecipesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cookbookSortedRecipesHash();

  @$internal
  @override
  $ProviderElement<List<CookbookRecipe>?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<CookbookRecipe>? create(Ref ref) {
    return cookbookSortedRecipes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<CookbookRecipe>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<CookbookRecipe>?>(value),
    );
  }
}

String _$cookbookSortedRecipesHash() =>
    r'402fe16d37b923e5eebcfc39f361b0a8d766b523';

/// The recipes of the two rows of cards above the list: the ones cooked last
/// and the favourites; `null` while the recipes load.

@ProviderFor(cookbookCardRecipes)
final cookbookCardRecipesProvider = CookbookCardRecipesProvider._();

/// The recipes of the two rows of cards above the list: the ones cooked last
/// and the favourites; `null` while the recipes load.

final class CookbookCardRecipesProvider
    extends
        $FunctionalProvider<
          ({List<CookbookRecipe> favourites, List<CookbookRecipe> recent})?,
          ({List<CookbookRecipe> favourites, List<CookbookRecipe> recent})?,
          ({List<CookbookRecipe> favourites, List<CookbookRecipe> recent})?
        >
    with
        $Provider<
          ({List<CookbookRecipe> favourites, List<CookbookRecipe> recent})?
        > {
  /// The recipes of the two rows of cards above the list: the ones cooked last
  /// and the favourites; `null` while the recipes load.
  CookbookCardRecipesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cookbookCardRecipesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cookbookCardRecipesHash();

  @$internal
  @override
  $ProviderElement<
    ({List<CookbookRecipe> favourites, List<CookbookRecipe> recent})?
  >
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  ({List<CookbookRecipe> favourites, List<CookbookRecipe> recent})? create(
    Ref ref,
  ) {
    return cookbookCardRecipes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    ({List<CookbookRecipe> favourites, List<CookbookRecipe> recent})? value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<
            ({List<CookbookRecipe> favourites, List<CookbookRecipe> recent})?
          >(value),
    );
  }
}

String _$cookbookCardRecipesHash() =>
    r'9aaaaa522d914383714dee796c8f0896c8535bba';
