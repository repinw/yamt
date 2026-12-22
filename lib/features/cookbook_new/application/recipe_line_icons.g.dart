// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_line_icons.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the ingredient lines of the saved recipe or Vorlage [recipeId] the
/// drawn icon of their food (#967) while a page that shows it watches this,
/// and stores it on the recipe. Only the food of a line goes to the server,
/// without any number ([cookLineAskedFood]).
/// Storing is no change of the cook: nothing else of the recipe changes.

@ProviderFor(recipeLineIcons)
final recipeLineIconsProvider = RecipeLineIconsFamily._();

/// Gives the ingredient lines of the saved recipe or Vorlage [recipeId] the
/// drawn icon of their food (#967) while a page that shows it watches this,
/// and stores it on the recipe. Only the food of a line goes to the server,
/// without any number ([cookLineAskedFood]).
/// Storing is no change of the cook: nothing else of the recipe changes.

final class RecipeLineIconsProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Gives the ingredient lines of the saved recipe or Vorlage [recipeId] the
  /// drawn icon of their food (#967) while a page that shows it watches this,
  /// and stores it on the recipe. Only the food of a line goes to the server,
  /// without any number ([cookLineAskedFood]).
  /// Storing is no change of the cook: nothing else of the recipe changes.
  RecipeLineIconsProvider._({
    required RecipeLineIconsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeLineIconsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeLineIconsHash();

  @override
  String toString() {
    return r'recipeLineIconsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    final argument = this.argument as String;
    return recipeLineIcons(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeLineIconsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeLineIconsHash() => r'0dd8398bff810ded13816b3be6e2621e8b671485';

/// Gives the ingredient lines of the saved recipe or Vorlage [recipeId] the
/// drawn icon of their food (#967) while a page that shows it watches this,
/// and stores it on the recipe. Only the food of a line goes to the server,
/// without any number ([cookLineAskedFood]).
/// Storing is no change of the cook: nothing else of the recipe changes.

final class RecipeLineIconsFamily extends $Family
    with $FunctionalFamilyOverride<void, String> {
  RecipeLineIconsFamily._()
    : super(
        retry: null,
        name: r'recipeLineIconsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives the ingredient lines of the saved recipe or Vorlage [recipeId] the
  /// drawn icon of their food (#967) while a page that shows it watches this,
  /// and stores it on the recipe. Only the food of a line goes to the server,
  /// without any number ([cookLineAskedFood]).
  /// Storing is no change of the cook: nothing else of the recipe changes.

  RecipeLineIconsProvider call(String recipeId) =>
      RecipeLineIconsProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'recipeLineIconsProvider';
}
