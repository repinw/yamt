// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shown_recipe.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the recipe page shows of the recipe [recipeId], or `null` when the
/// recipe is gone. A running cooking shows what it started with; else the
/// chosen Fassung shows, without a choice the Fassung of the last cooking.
/// The Original shows without either, and once the Fassung is gone.

@ProviderFor(shownRecipe)
final shownRecipeProvider = ShownRecipeFamily._();

/// What the recipe page shows of the recipe [recipeId], or `null` when the
/// recipe is gone. A running cooking shows what it started with; else the
/// chosen Fassung shows, without a choice the Fassung of the last cooking.
/// The Original shows without either, and once the Fassung is gone.

final class ShownRecipeProvider
    extends
        $FunctionalProvider<
          AsyncValue<ShownRecipe?>,
          AsyncValue<ShownRecipe?>,
          AsyncValue<ShownRecipe?>
        >
    with $Provider<AsyncValue<ShownRecipe?>> {
  /// What the recipe page shows of the recipe [recipeId], or `null` when the
  /// recipe is gone. A running cooking shows what it started with; else the
  /// chosen Fassung shows, without a choice the Fassung of the last cooking.
  /// The Original shows without either, and once the Fassung is gone.
  ShownRecipeProvider._({
    required ShownRecipeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'shownRecipeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shownRecipeHash();

  @override
  String toString() {
    return r'shownRecipeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<ShownRecipe?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<ShownRecipe?> create(Ref ref) {
    final argument = this.argument as String;
    return shownRecipe(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<ShownRecipe?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<ShownRecipe?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ShownRecipeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shownRecipeHash() => r'5cef26b4151539ffeb7ec6209ceb25e77b4d47e5';

/// What the recipe page shows of the recipe [recipeId], or `null` when the
/// recipe is gone. A running cooking shows what it started with; else the
/// chosen Fassung shows, without a choice the Fassung of the last cooking.
/// The Original shows without either, and once the Fassung is gone.

final class ShownRecipeFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<ShownRecipe?>, String> {
  ShownRecipeFamily._()
    : super(
        retry: null,
        name: r'shownRecipeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the recipe page shows of the recipe [recipeId], or `null` when the
  /// recipe is gone. A running cooking shows what it started with; else the
  /// chosen Fassung shows, without a choice the Fassung of the last cooking.
  /// The Original shows without either, and once the Fassung is gone.

  ShownRecipeProvider call(String recipeId) =>
      ShownRecipeProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'shownRecipeProvider';
}
