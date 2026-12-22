// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cook_recipe_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Kochbuch recipe `recipeId` as stored today, or `null` when it is gone
/// or a Vorlage. Until the recipes move to their own collection, the
/// Kochmodus reads them from the cookbook templates. It changes nothing of the
/// recipe itself; while it is read, its lines get their drawn icons.

@ProviderFor(cookRecipeTemplate)
final cookRecipeTemplateProvider = CookRecipeTemplateFamily._();

/// The Kochbuch recipe `recipeId` as stored today, or `null` when it is gone
/// or a Vorlage. Until the recipes move to their own collection, the
/// Kochmodus reads them from the cookbook templates. It changes nothing of the
/// recipe itself; while it is read, its lines get their drawn icons.

final class CookRecipeTemplateProvider
    extends
        $FunctionalProvider<
          AsyncValue<PreparedMeal?>,
          PreparedMeal?,
          FutureOr<PreparedMeal?>
        >
    with $FutureModifier<PreparedMeal?>, $FutureProvider<PreparedMeal?> {
  /// The Kochbuch recipe `recipeId` as stored today, or `null` when it is gone
  /// or a Vorlage. Until the recipes move to their own collection, the
  /// Kochmodus reads them from the cookbook templates. It changes nothing of the
  /// recipe itself; while it is read, its lines get their drawn icons.
  CookRecipeTemplateProvider._({
    required CookRecipeTemplateFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'cookRecipeTemplateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$cookRecipeTemplateHash();

  @override
  String toString() {
    return r'cookRecipeTemplateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PreparedMeal?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PreparedMeal?> create(Ref ref) {
    final argument = this.argument as String;
    return cookRecipeTemplate(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CookRecipeTemplateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$cookRecipeTemplateHash() =>
    r'fc4f72b9f7ae91e15925400c381b733ae7b8135a';

/// The Kochbuch recipe `recipeId` as stored today, or `null` when it is gone
/// or a Vorlage. Until the recipes move to their own collection, the
/// Kochmodus reads them from the cookbook templates. It changes nothing of the
/// recipe itself; while it is read, its lines get their drawn icons.

final class CookRecipeTemplateFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PreparedMeal?>, String> {
  CookRecipeTemplateFamily._()
    : super(
        retry: null,
        name: r'cookRecipeTemplateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The Kochbuch recipe `recipeId` as stored today, or `null` when it is gone
  /// or a Vorlage. Until the recipes move to their own collection, the
  /// Kochmodus reads them from the cookbook templates. It changes nothing of the
  /// recipe itself; while it is read, its lines get their drawn icons.

  CookRecipeTemplateProvider call(String recipeId) =>
      CookRecipeTemplateProvider._(argument: recipeId, from: this);

  @override
  String toString() => r'cookRecipeTemplateProvider';
}
