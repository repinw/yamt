// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_planned_nutrition.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One portion of what the recipe page shows of the recipe [recipeId]
/// ([shownRecipeProvider]). Before cooking, the values of the shown Fassung's
/// last cooking, else the AI's estimate. While cooking,
/// each line planned from the Vorrat brings its real values instead of its
/// estimate; once no line is open or waits on the shopping list, the portion
/// holds only real values and is no longer `estimated`, unless a line is
/// "nicht gewogen". `null` without an estimate while a line still needs one.

@ProviderFor(shownRecipePortion)
final shownRecipePortionProvider = ShownRecipePortionFamily._();

/// One portion of what the recipe page shows of the recipe [recipeId]
/// ([shownRecipeProvider]). Before cooking, the values of the shown Fassung's
/// last cooking, else the AI's estimate. While cooking,
/// each line planned from the Vorrat brings its real values instead of its
/// estimate; once no line is open or waits on the shopping list, the portion
/// holds only real values and is no longer `estimated`, unless a line is
/// "nicht gewogen". `null` without an estimate while a line still needs one.

final class ShownRecipePortionProvider
    extends
        $FunctionalProvider<
          ShownRecipePortion?,
          ShownRecipePortion?,
          ShownRecipePortion?
        >
    with $Provider<ShownRecipePortion?> {
  /// One portion of what the recipe page shows of the recipe [recipeId]
  /// ([shownRecipeProvider]). Before cooking, the values of the shown Fassung's
  /// last cooking, else the AI's estimate. While cooking,
  /// each line planned from the Vorrat brings its real values instead of its
  /// estimate; once no line is open or waits on the shopping list, the portion
  /// holds only real values and is no longer `estimated`, unless a line is
  /// "nicht gewogen". `null` without an estimate while a line still needs one.
  ShownRecipePortionProvider._({
    required ShownRecipePortionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'shownRecipePortionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shownRecipePortionHash();

  @override
  String toString() {
    return r'shownRecipePortionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ShownRecipePortion?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ShownRecipePortion? create(Ref ref) {
    final argument = this.argument as String;
    return shownRecipePortion(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShownRecipePortion? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShownRecipePortion?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ShownRecipePortionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shownRecipePortionHash() =>
    r'2688f0dfbacf8bba4ab81c4c060c46fe79a6c4e6';

/// One portion of what the recipe page shows of the recipe [recipeId]
/// ([shownRecipeProvider]). Before cooking, the values of the shown Fassung's
/// last cooking, else the AI's estimate. While cooking,
/// each line planned from the Vorrat brings its real values instead of its
/// estimate; once no line is open or waits on the shopping list, the portion
/// holds only real values and is no longer `estimated`, unless a line is
/// "nicht gewogen". `null` without an estimate while a line still needs one.

final class ShownRecipePortionFamily extends $Family
    with $FunctionalFamilyOverride<ShownRecipePortion?, String> {
  ShownRecipePortionFamily._()
    : super(
        retry: null,
        name: r'shownRecipePortionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One portion of what the recipe page shows of the recipe [recipeId]
  /// ([shownRecipeProvider]). Before cooking, the values of the shown Fassung's
  /// last cooking, else the AI's estimate. While cooking,
  /// each line planned from the Vorrat brings its real values instead of its
  /// estimate; once no line is open or waits on the shopping list, the portion
  /// holds only real values and is no longer `estimated`, unless a line is
  /// "nicht gewogen". `null` without an estimate while a line still needs one.

  ShownRecipePortionProvider call(String recipeId) =>
      ShownRecipePortionProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'shownRecipePortionProvider';
}
